import { FastifyInstance, FastifyPluginAsync } from 'fastify';
import { z } from 'zod';
import prisma from '../prisma';
import { redis } from '../redis';

const postRoutes: FastifyPluginAsync = async (fastify, opts) => {
  // POST /v1/posts
  fastify.post('/', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const schema = z.object({
      caption: z.string().max(2200).optional(),
      locationName: z.string().max(100).optional(),
      mediaIds: z.array(z.string().uuid()).min(1),
    });

    const parsed = schema.parse(request.body);

    const post = await prisma.post.create({
      data: {
        userId,
        caption: parsed.caption,
        locationName: parsed.locationName,
        media: {
          create: parsed.mediaIds.map((mediaId, index) => ({
            mediaId,
            position: index,
            width: 1080, // We could fetch this from media file metadata
            height: 1080
          }))
        }
      },
      include: {
        media: { include: { mediaFile: true } },
        user: { select: { id: true, username: true, displayName: true, avatarMediaId: true } }
      }
    });

    // Invalidate caches
    if (redis) {
      await redis.del(`explore:trending:v1`);
      // We would also fan out to feed_items here in a real scenario
    }

    return post;
  });

  // GET /v1/posts/:id
  fastify.get('/:id', async (request, reply) => {
    const { id } = request.params as { id: string };
    
    // Check cache
    if (redis) {
      const cached = await redis.get(`post:${id}`);
      if (cached) return JSON.parse(cached);
    }

    const post = await prisma.post.findUnique({
      where: { id, deletedAt: null },
      include: {
        media: { orderBy: { position: 'asc' }, include: { mediaFile: true } },
        user: { select: { id: true, username: true, displayName: true, avatarMediaId: true } }
      }
    });

    if (!post) return reply.code(404).send({ error: 'Post not found' });
    
    if (redis) {
      await redis.set(`post:${id}`, JSON.stringify(post), 'EX', 3600);
    }

    return post;
  });

  // POST /v1/posts/:id/like
  fastify.post('/:id/like', async (request, reply) => {
    const userId = (request as any).user?.userId;
    const postId = (request.params as { id: string }).id;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    try {
      await prisma.$transaction(async (tx) => {
        await tx.postLike.create({
          data: { userId, postId }
        });
        await tx.post.update({
          where: { id: postId },
          data: { likeCount: { increment: 1 } }
        });
      });
      if (redis) await redis.del(`post:${postId}`);
      return { success: true };
    } catch (e: any) {
      if (e.code === 'P2002') return reply.code(409).send({ error: 'Already liked' });
      return reply.code(500).send({ error: 'Internal error' });
    }
  });

  // DELETE /v1/posts/:id/like
  fastify.delete('/:id/like', async (request, reply) => {
    const userId = (request as any).user?.userId;
    const postId = (request.params as { id: string }).id;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    try {
      await prisma.$transaction(async (tx) => {
        await tx.postLike.delete({
          where: { userId_postId: { userId, postId } }
        });
        await tx.post.update({
          where: { id: postId },
          data: { likeCount: { decrement: 1 } }
        });
      });
      if (redis) await redis.del(`post:${postId}`);
      return { success: true };
    } catch (e: any) {
      if (e.code === 'P2025') return reply.code(404).send({ error: 'Not liked' });
      return reply.code(500).send({ error: 'Internal error' });
    }
  });
  
  // POST /v1/posts/:id/save
  fastify.post('/:id/save', async (request, reply) => {
    const userId = (request as any).user?.userId;
    const postId = (request.params as { id: string }).id;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    try {
      await prisma.$transaction(async (tx) => {
        await tx.postSave.create({
          data: { userId, postId }
        });
        await tx.post.update({
          where: { id: postId },
          data: { saveCount: { increment: 1 } }
        });
      });
      if (redis) await redis.del(`post:${postId}`);
      return { success: true };
    } catch (e: any) {
      if (e.code === 'P2002') return reply.code(409).send({ error: 'Already saved' });
      return reply.code(500).send({ error: 'Internal error' });
    }
  });

  // DELETE /v1/posts/:id/save
  fastify.delete('/:id/save', async (request, reply) => {
    const userId = (request as any).user?.userId;
    const postId = (request.params as { id: string }).id;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    try {
      await prisma.$transaction(async (tx) => {
        await tx.postSave.delete({
          where: { userId_postId: { userId, postId } }
        });
        await tx.post.update({
          where: { id: postId },
          data: { saveCount: { decrement: 1 } }
        });
      });
      if (redis) await redis.del(`post:${postId}`);
      return { success: true };
    } catch (e: any) {
      if (e.code === 'P2025') return reply.code(404).send({ error: 'Not saved' });
      return reply.code(500).send({ error: 'Internal error' });
    }
  });

  // DELETE /v1/posts/:id
  fastify.delete('/:id', async (request, reply) => {
    const userId = (request as any).user?.userId;
    const postId = (request.params as { id: string }).id;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const post = await prisma.post.findUnique({ where: { id: postId } });
    if (!post) return reply.code(404).send({ error: 'Post not found' });
    if (post.userId !== userId) return reply.code(403).send({ error: 'Forbidden' });

    await prisma.post.update({
      where: { id: postId },
      data: { deletedAt: new Date() }
    });

    if (redis) await redis.del(`post:${postId}`);
    return { success: true };
  });
};

export default postRoutes;
