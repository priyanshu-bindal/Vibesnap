import { FastifyInstance, FastifyPluginAsync } from 'fastify';
import { z } from 'zod';
import prisma from '../prisma';

const interestCategories = [
  'Photography', 'Travel', 'Food', 'Music', 'Fashion', 
  'Sports', 'Art', 'Technology', 'Gaming', 'Fitness'
];

const interestRoutes: FastifyPluginAsync = async (fastify, opts) => {
  // GET /v1/users/interests
  fastify.get('/interests', async (request, reply) => {
    return { categories: interestCategories };
  });

  // POST /v1/users/interests
  fastify.post('/interests', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const schema = z.object({
      interests: z.array(z.string()).min(3, "Select at least 3 interests"),
    });

    const parsed = schema.parse(request.body);
    
    // Filter to valid categories only to prevent junk data
    const validInterests = parsed.interests.filter(i => interestCategories.includes(i));
    
    if (validInterests.length < 3) {
      return reply.code(400).send({ error: 'Select at least 3 valid interests' });
    }

    const updatedUser = await prisma.user.update({
      where: { id: userId },
      data: { interests: validInterests },
      select: { id: true, interests: true }
    });

    return { success: true, interests: updatedUser.interests };
  });
};

export default interestRoutes;
