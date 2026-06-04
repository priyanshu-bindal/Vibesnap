import { FastifyInstance, FastifyPluginAsync } from 'fastify';
import { z } from 'zod';
import prisma from '../prisma';

const storyRoutes: FastifyPluginAsync = async (fastify, opts) => {
  // POST /v1/stories
  fastify.post('/', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const schema = z.object({
      mediaId: z.string().uuid(),
      mediaType: z.enum(['image', 'video']),
      durationSeconds: z.number().int().min(1).max(15).default(5),
      textOverlay: z.any().optional(), // Using any since it's JSON
      stickerData: z.any().optional(),
      privacy: z.enum(['public', 'followers', 'close_friends']).default('followers'),
    });

    const parsed = schema.parse(request.body);

    const expiresAt = new Date();
    expiresAt.setHours(expiresAt.getHours() + 24); // 24 hour expiry

    const story = await prisma.story.create({
      data: {
        userId,
        mediaId: parsed.mediaId,
        mediaType: parsed.mediaType,
        durationSeconds: parsed.durationSeconds,
        textOverlay: parsed.textOverlay ? parsed.textOverlay : undefined,
        stickerData: parsed.stickerData ? parsed.stickerData : undefined,
        privacy: parsed.privacy,
        expiresAt,
      },
      include: {
        mediaFile: true,
      }
    });

    return story;
  });

  // GET /v1/stories/feed
  fastify.get('/feed', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    // Fetch follows
    const follows = await prisma.follow.findMany({
      where: { followerId: userId },
      select: { followingId: true }
    });
    const followingIds = follows.map(f => f.followingId);

    // Also include own stories
    const userIdsToFetch = [userId, ...followingIds];

    const now = new Date();

    const stories = await prisma.story.findMany({
      where: {
        userId: { in: userIdsToFetch },
        deletedAt: null,
        expiresAt: { gt: now } // Only fetch unexpired stories
      },
      orderBy: { createdAt: 'asc' }, // Older first so they play in chronological order
      include: {
        mediaFile: true,
        user: { select: { id: true, username: true, displayName: true, avatarMediaId: true, profilePicture: true } },
      }
    });

    // We also want to know if the current user has viewed these stories
    const storyIds = stories.map(s => s.id);
    const views = await prisma.storyView.findMany({
      where: { userId, storyId: { in: storyIds } }
    });
    const viewedSet = new Set(views.map(v => v.storyId));

    const finalStories = stories.map(s => ({
      ...s,
      isViewedByMe: viewedSet.has(s.id)
    }));

    // Group stories by user
    const groupedByUser = finalStories.reduce((acc, story) => {
      const uId = story.userId;
      if (!acc[uId]) {
        acc[uId] = {
          user: story.user,
          stories: [],
          allViewed: true // assume true until we find an unviewed one
        };
      }
      acc[uId].stories.push(story);
      if (!story.isViewedByMe) acc[uId].allViewed = false;
      return acc;
    }, {} as any);

    // Convert object to array
    const groupedArray = Object.values(groupedByUser);

    // Sort: 1. Current user first, 2. Unviewed groups, 3. Viewed groups
    groupedArray.sort((a: any, b: any) => {
      if (a.user.id === userId) return -1;
      if (b.user.id === userId) return 1;
      
      if (!a.allViewed && b.allViewed) return -1;
      if (a.allViewed && !b.allViewed) return 1;

      // Secondary sort: most recent story
      const aLatest = a.stories[a.stories.length - 1].createdAt.getTime();
      const bLatest = b.stories[b.stories.length - 1].createdAt.getTime();
      return bLatest - aLatest;
    });

    return { data: groupedArray };
  });

  // POST /v1/stories/:id/view
  fastify.post('/:id/view', async (request, reply) => {
    const userId = (request as any).user?.userId;
    const storyId = (request.params as { id: string }).id;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    try {
      const story = await prisma.story.findUnique({ where: { id: storyId } });
      if (!story) return reply.code(404).send({ error: 'Story not found' });

      // If user is viewing their own story, don't increment view count (or do, up to product specs)
      // Here we allow it, but we use UPSERT to avoid duplicates
      
      await prisma.$transaction(async (tx) => {
        // Find existing view
        const existing = await tx.storyView.findUnique({
          where: { userId_storyId: { userId, storyId } }
        });

        if (!existing) {
          await tx.storyView.create({ data: { userId, storyId } });
          await tx.story.update({
            where: { id: storyId },
            data: { viewCount: { increment: 1 } }
          });
        }
      });
      return { success: true };
    } catch (e) {
      return reply.code(500).send({ error: 'Internal error' });
    }
  });
};

export default storyRoutes;
