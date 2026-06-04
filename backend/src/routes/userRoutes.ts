import { FastifyInstance, FastifyPluginAsync } from 'fastify';
import prisma from '../prisma';
import { redis } from '../redis';

const userRoutes: FastifyPluginAsync = async (fastify, opts) => {
  // GET /users/me
  fastify.get('/me', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const user = await prisma.user.findUnique({
      where: { id: userId },
    });
    return user;
  });

  // PATCH /users/me
  fastify.patch('/me', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const data = request.body as any; // Basic type cast
    const updated = await prisma.user.update({
      where: { id: userId },
      data,
    });
    
    if (redis) await redis.del(`user:${userId}:profile`);
    return updated;
  });

  // GET /users/suggestions
  fastify.get('/suggestions', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const users = await prisma.$queryRaw`
      SELECT id, username, display_name as "displayName", avatar_media_id as "avatarMediaId", bio, follower_count as "followerCount", following_count as "followingCount"
      FROM "users"
      WHERE id != ${userId}::uuid
      AND id NOT IN (
        SELECT followed_id FROM "user_followers" WHERE follower_id = ${userId}::uuid
      )
      ORDER BY RANDOM()
      LIMIT 10
    `;
    
    return users;
  });

  // GET /users/:username
  fastify.get('/:username', async (request, reply) => {
    const { username } = request.params as { username: string };
    
    const user = await prisma.user.findUnique({
      where: { username },
      select: {
        id: true,
        username: true,
        displayName: true,
        avatarMediaId: true,
        bio: true,
        websiteUrl: true,
        followerCount: true,
        followingCount: true,
        postCount: true,
        createdAt: true,
      },
    });

    if (!user) return reply.code(404).send({ error: 'User not found' });
    
    if (redis) {
      await redis.set(`user:${user.id}:profile`, JSON.stringify(user), 'EX', 1800);
    }
    
    return user;
  });

  // POST /users/:id/follow
  fastify.post('/:id/follow', async (request, reply) => {
    const followerId = (request as any).user?.userId;
    const followedId = (request.params as any).id;
    
    if (!followerId) return reply.code(401).send({ error: 'Unauthorized' });
    if (followerId === followedId) return reply.code(400).send({ error: 'Cannot follow yourself' });

    try {
      await prisma.$transaction(async (tx: any) => {
        await tx.userFollower.create({
          data: { follower_id: followerId, followed_id: followedId },
        });
        await tx.user.update({
          where: { id: followedId },
          data: { follower_count: { increment: 1 } },
        });
        await tx.user.update({
          where: { id: followerId },
          data: { following_count: { increment: 1 } },
        });
      });
      
      if (redis) {
        await redis.del(`user:${followedId}:profile`);
        await redis.del(`user:${followerId}:profile`);
      }
      
      return { success: true };
    } catch (e: any) {
      if (e.code === 'P2002') return reply.code(409).send({ error: 'Already following' });
      return reply.code(500).send({ error: 'Internal server error' });
    }
  });

  // DELETE /users/:id/follow
  fastify.delete('/:id/follow', async (request, reply) => {
    const followerId = (request as any).user?.userId;
    const followedId = (request.params as any).id;
    
    if (!followerId) return reply.code(401).send({ error: 'Unauthorized' });

    try {
      await prisma.$transaction(async (tx: any) => {
        await tx.userFollower.delete({
          where: {
            follower_id_followed_id: { follower_id: followerId, followed_id: followedId },
          },
        });
        await tx.user.update({
          where: { id: followedId },
          data: { follower_count: { decrement: 1 } },
        });
        await tx.user.update({
          where: { id: followerId },
          data: { following_count: { decrement: 1 } },
        });
      });
      
      if (redis) {
        await redis.del(`user:${followedId}:profile`);
        await redis.del(`user:${followerId}:profile`);
      }
      
      return { success: true };
    } catch (e: any) {
      if (e.code === 'P2025') return reply.code(404).send({ error: 'Not following' });
      return reply.code(500).send({ error: 'Internal server error' });
    }
  });
};

export default userRoutes;
