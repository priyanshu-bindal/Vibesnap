import { FastifyInstance, FastifyPluginAsync } from 'fastify';
import { z } from 'zod';
import prisma from '../prisma';

const searchRoutes: FastifyPluginAsync = async (fastify, opts) => {
  // GET /v1/search
  fastify.get('/', async (request, reply) => {
    const querySchema = z.object({
      q: z.string().min(1),
      type: z.enum(['users', 'tags', 'places', 'all']).default('all'),
      limit: z.coerce.number().min(1).max(50).default(20),
    });

    const { q, type, limit } = querySchema.parse(request.query);
    const results: any = {};

    if (type === 'users' || type === 'all') {
      const users = await prisma.user.findMany({
        where: {
          OR: [
            { username: { contains: q, mode: 'insensitive' } },
            { displayName: { contains: q, mode: 'insensitive' } }
          ]
        },
        select: { id: true, username: true, displayName: true, avatarMediaId: true, profilePicture: true },
        take: limit
      });
      results.users = users;
    }

    if (type === 'tags' || type === 'all') {
      const tags = await prisma.hashtag.findMany({
        where: {
          name: { contains: q.replace('#', ''), mode: 'insensitive' }
        },
        take: limit,
        orderBy: { postCount: 'desc' }
      });
      results.tags = tags;
    }

    if (type === 'places' || type === 'all') {
      // Mock places search since we don't have a distinct Places table, 
      // we can search posts locationName
      const postsWithLocation = await prisma.post.findMany({
        where: {
          locationName: { contains: q, mode: 'insensitive' },
          deletedAt: null
        },
        select: { locationName: true },
        distinct: ['locationName'],
        take: limit
      });
      results.places = postsWithLocation.map(p => ({ name: p.locationName }));
    }

    return { data: results };
  });
};

export default searchRoutes;
