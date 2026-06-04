import { FastifyInstance, FastifyPluginAsync } from 'fastify';
import { z } from 'zod';
import prisma from '../prisma';
import { redis } from '../redis';
import { fcmService } from '../services/fcmService';

const reelRoutes: FastifyPluginAsync = async (fastify, opts) => {
  // POST /v1/reels
  fastify.post('/', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const schema = z.object({
      caption: z.string().max(2200).optional(),
      videoMediaId: z.string().uuid(),
      coverMediaId: z.string().uuid().optional(),
      durationSeconds: z.number().int().min(1).max(60),
    });

    const parsed = schema.parse(request.body);

    const reel = await prisma.reel.create({
      data: {
        userId,
        caption: parsed.caption,
        videoMediaId: parsed.videoMediaId,
        coverMediaId: parsed.coverMediaId,
        durationSeconds: parsed.durationSeconds,
      },
      include: {
        videoMedia: true,
        coverMedia: true,
        user: { select: { id: true, username: true, displayName: true, avatarMediaId: true } }
      }
    });

    if (redis) {
      await redis.del(`explore:trending:v1`);
    }

    return reel;
  });

  // GET /v1/reels/feed
  fastify.get('/feed', async (request, reply) => {
    const userId = (request as any).user?.userId; // Optional for feed context

    const querySchema = z.object({
      cursor: z.string().optional(),
      limit: z.coerce.number().min(1).max(20).default(10),
    });

    const { cursor, limit } = querySchema.parse(request.query);

    const reels = await prisma.reel.findMany({
      take: limit + 1,
      ...(cursor ? { cursor: { id: cursor } } : {}),
      where: { deletedAt: null },
      orderBy: { createdAt: 'desc' }, // simple chronological for now
      include: {
        videoMedia: true,
        coverMedia: true,
        user: { select: { id: true, username: true, displayName: true, avatarMediaId: true, profilePicture: true } },
      }
    });

    let nextCursor: string | undefined = undefined;
    if (reels.length > limit) {
      const nextItem = reels.pop();
      nextCursor = nextItem!.id;
    }

    // Map `isLikedByMe` if userId is present
    let finalReels = reels;
    if (userId) {
      const reelIds = reels.map(r => r.id);
      const likes = await prisma.reelLike.findMany({
        where: { userId, reelId: { in: reelIds } }
      });
      const likedSet = new Set(likes.map(l => l.reelId));
      finalReels = reels.map(r => ({
        ...r,
        isLikedByMe: likedSet.has(r.id)
      })) as any;
    }

    return {
      data: finalReels,
      nextCursor
    };
  });

  // POST /v1/reels/:id/like
  fastify.post('/:id/like', async (request, reply) => {
    const userId = (request as any).user?.userId;
    const reelId = (request.params as { id: string }).id;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    try {
      const reel = await prisma.reel.findUnique({ where: { id: reelId }, select: { userId: true } });
      if (!reel) return reply.code(404).send({ error: 'Reel not found' });

      await prisma.$transaction(async (tx) => {
        await tx.reelLike.create({
          data: { userId, reelId }
        });
        await tx.reel.update({
          where: { id: reelId },
          data: { likeCount: { increment: 1 } }
        });
      });

      if (reel.userId !== userId) {
        const liker = await prisma.user.findUnique({ where: { id: userId } });
        if (liker) {
          fcmService.sendLikeNotification(reel.userId, liker.username, reelId); // Just a mock generic push
        }
      }

      return { success: true };
    } catch (e: any) {
      if (e.code === 'P2002') return reply.code(409).send({ error: 'Already liked' });
      return reply.code(500).send({ error: 'Internal error' });
    }
  });

  // DELETE /v1/reels/:id/like
  fastify.delete('/:id/like', async (request, reply) => {
    const userId = (request as any).user?.userId;
    const reelId = (request.params as { id: string }).id;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    try {
      await prisma.$transaction(async (tx) => {
        await tx.reelLike.delete({
          where: { userId_reelId: { userId, reelId } }
        });
        await tx.reel.update({
          where: { id: reelId },
          data: { likeCount: { decrement: 1 } }
        });
      });
      return { success: true };
    } catch (e: any) {
      if (e.code === 'P2025') return reply.code(404).send({ error: 'Not liked' });
      return reply.code(500).send({ error: 'Internal error' });
    }
  });
};

export default reelRoutes;
