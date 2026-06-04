import { FastifyInstance, FastifyPluginAsync } from 'fastify';
import { z } from 'zod';
import prisma from '../prisma';
import { redis } from '../redis';

const exploreRoutes: FastifyPluginAsync = async (fastify, opts) => {
  // GET /v1/explore/feed
  fastify.get('/feed', async (request, reply) => {
    const querySchema = z.object({
      cursor: z.string().optional(),
      limit: z.coerce.number().min(1).max(30).default(15),
    });

    const { limit } = querySchema.parse(request.query);
    // Ignore cursor in MVP explore cache, just fetch top N and randomize slightly
    // For a real app, cursor pagination on a materialized view or complex query

    const cacheKey = `explore:trending:v1`;
    
    if (redis) {
      const cached = await redis.get(cacheKey);
      if (cached) {
        return { data: JSON.parse(cached) };
      }
    }

    // Fetch top posts by engagement
    const posts = await prisma.post.findMany({
      where: { deletedAt: null },
      orderBy: [
        { likeCount: 'desc' },
        { commentCount: 'desc' },
        { createdAt: 'desc' }
      ],
      take: limit,
      include: {
        media: { orderBy: { position: 'asc' }, include: { mediaFile: true } },
        user: { select: { id: true, username: true, displayName: true, avatarMediaId: true, profilePicture: true } }
      }
    });

    // Fetch top reels by engagement
    const reels = await prisma.reel.findMany({
      where: { deletedAt: null },
      orderBy: [
        { viewCount: 'desc' },
        { likeCount: 'desc' },
        { createdAt: 'desc' }
      ],
      take: limit,
      include: {
        videoMedia: true,
        coverMedia: true,
        user: { select: { id: true, username: true, displayName: true, avatarMediaId: true, profilePicture: true } }
      }
    });

    // Interleave posts and reels
    const mixed = [];
    let p = 0, r = 0;
    while (p < posts.length || r < reels.length) {
      if (p < posts.length) mixed.push({ type: 'post', item: posts[p++] });
      if (r < reels.length) mixed.push({ type: 'reel', item: reels[r++] });
    }

    if (redis) {
      // Cache for 15 minutes
      await redis.set(cacheKey, JSON.stringify(mixed), 'EX', 15 * 60);
    }

    return { data: mixed };
  });
};

export default exploreRoutes;
