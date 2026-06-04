import { FastifyInstance } from 'fastify';
import { z } from 'zod';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import prisma from '../prisma';

const JWT_SECRET = process.env.JWT_SECRET || 'supersecret';

const registerSchema = z.object({
  username: z.string().min(3).max(30),
  email: z.string().email(),
  password: z.string().min(6),
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(6),
});

export default async function authRoutes(fastify: FastifyInstance) {
  fastify.post('/register', async (request, reply) => {
    try {
      const { username, email, password } = registerSchema.parse(request.body);

      const existingUser = await prisma.user.findFirst({
        where: { OR: [{ email }, { username }] },
      });

      if (existingUser) {
        return reply.status(400).send({ message: 'User already exists' });
      }

      const passwordHash = await bcrypt.hash(password, 10);

      const user = await prisma.user.create({
        data: { username, email, passwordHash, displayName: username },
      });

      const accessToken = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '1h' });
      const refreshToken = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '30d' });

      // Save refresh token
      await prisma.refreshToken.create({
        data: {
          userId: user.id,
          tokenHash: await bcrypt.hash(refreshToken, 10),
          expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
        },
      });

      return {
        user: { id: user.id, username: user.username, email: user.email, displayName: user.displayName },
        access_token: accessToken,
        refresh_token: refreshToken,
      };
    } catch (error) {
      if (error instanceof z.ZodError) {
        return reply.status(400).send({ message: 'Invalid data', errors: error.issues });
      }
      fastify.log.error(error);
      return reply.status(500).send({ message: 'Internal server error' });
    }
  });

  fastify.post('/login', async (request, reply) => {
    try {
      const { email, password } = loginSchema.parse(request.body);

      const user = await prisma.user.findUnique({ where: { email } });
      if (!user || !user.passwordHash) {
        return reply.status(401).send({ message: 'Invalid credentials' });
      }

      const isValid = await bcrypt.compare(password, user.passwordHash);
      if (!isValid) {
        return reply.status(401).send({ message: 'Invalid credentials' });
      }

      const accessToken = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '1h' });
      const refreshToken = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '30d' });

      await prisma.refreshToken.create({
        data: {
          userId: user.id,
          tokenHash: await bcrypt.hash(refreshToken, 10),
          expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
        },
      });

      return {
        user: { id: user.id, username: user.username, email: user.email, displayName: user.displayName },
        access_token: accessToken,
        refresh_token: refreshToken,
      };
    } catch (error) {
      fastify.log.error(error);
      return reply.status(500).send({ message: 'Internal server error' });
    }
  });

  fastify.post('/refresh', async (request, reply) => {
    // Basic implementation for Sprint 1
    const { refresh_token } = request.body as any;
    if (!refresh_token) {
      return reply.status(400).send({ message: 'Refresh token missing' });
    }

    try {
      const decoded = jwt.verify(refresh_token, JWT_SECRET) as any;
      const accessToken = jwt.sign({ userId: decoded.userId }, JWT_SECRET, { expiresIn: '1h' });
      return { access_token: accessToken, refresh_token }; // Returning old refresh for now
    } catch (e) {
      return reply.status(401).send({ message: 'Invalid refresh token' });
    }
  });

  fastify.post('/logout', async (request, reply) => {
    // Basic implementation for Sprint 1
    return { message: 'Logged out successfully' };
  });
}
