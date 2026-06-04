import { FastifyInstance, FastifyPluginAsync } from 'fastify';
import prisma from '../prisma';
import { z } from 'zod';
import { redis } from '../redis';

const feedRoutes: FastifyPluginAsync = async (fastify, opts) => {
  // GET /v1/feed
  fastify.get('/', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const schema = z.object({
      cursor: z.string().optional(),
      limit: z.coerce.number().min(1).max(50).default(20),
    });

    const query = schema.parse(request.query);

    const cacheKey = `feed:${userId}:cursor:${query.cursor || 'start'}`;
    if (redis) {
      const cached = await redis.get(cacheKey);
      if (cached) return JSON.parse(cached);
    }

    const posts = await prisma.post.findMany({
      take: query.limit,
      skip: query.cursor ? 1 : 0,
      ...(query.cursor && { cursor: { id: query.cursor } }),
      where: { deletedAt: null },
      orderBy: { createdAt: 'desc' },
      include: {
        user: { select: { id: true, username: true, displayName: true, avatarMediaId: true } },
        media: { orderBy: { position: 'asc' }, include: { mediaFile: true } },
        likes: { where: { userId }, select: { userId: true } },
        saves: { where: { userId }, select: { userId: true } }
      }
    });

    const nextCursor = posts.length === query.limit ? posts[posts.length - 1].id : null;
    const response = { data: posts, pagination: { nextCursor } };
    
    if (redis) {
      await redis.set(cacheKey, JSON.stringify(response), 'EX', 300); // 5 min TTL
    }

    return response;
  });
};

export default feedRoutes;
