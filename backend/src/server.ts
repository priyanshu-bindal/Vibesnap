import fastify from 'fastify';
import cors from '@fastify/cors';
import authRoutes from './routes/authRoutes';
import userRoutes from './routes/userRoutes';
import interestRoutes from './routes/interestRoutes';
import feedRoutes from './routes/feedRoutes';
import postRoutes from './routes/postRoutes';
import mediaRoutes from './routes/mediaRoutes';
import commentRoutes from './routes/commentRoutes';
import reelRoutes from './routes/reelRoutes';
import storyRoutes from './routes/storyRoutes';
import exploreRoutes from './routes/exploreRoutes';
import searchRoutes from './routes/searchRoutes';
import dotenv from 'dotenv';
import fastifyRateLimit from '@fastify/rate-limit';
import fastifyMultipart from '@fastify/multipart';
import fastifyStatic from '@fastify/static';
import path from 'path';
import { ZodError } from 'zod';
import logger from './logger';

dotenv.config();

const server = fastify({ 
  logger: false, // disable fastify default logger to use winston in hooks
  trustProxy: true
});

server.register(cors, {
  origin: '*',
});

server.register(fastifyRateLimit, {
  max: 100,
  timeWindow: '15 minutes'
});

server.register(fastifyMultipart, {
  limits: { fileSize: 50 * 1024 * 1024 }
});

server.register(fastifyStatic, {
  root: path.join(__dirname, '../../public'),
  prefix: '/'
});

server.setErrorHandler(function (error, request, reply) {
  const err = error as any;
  if (err instanceof ZodError) {
    reply.status(400).send({
      error: 'Validation failed',
      details: err.issues
    });
  } else if (err.statusCode === 429) {
    reply.status(429).send({ error: 'Rate limit exceeded' });
  } else {
    logger.error('Unhandled error', { error: err, url: request.url });
    reply.send(err);
  }
});

server.addHook('onRequest', (request, reply, done) => {
  logger.info('Incoming request', { method: request.method, url: request.url, ip: request.ip });
  done();
});

server.addHook('onResponse', (request, reply, done) => {
  logger.info('Request completed', { method: request.method, url: request.url, statusCode: reply.statusCode, responseTime: reply.elapsedTime });
  done();
});

server.register(authRoutes, { prefix: '/v1/auth' });
server.register(userRoutes, { prefix: '/v1/users' });
server.register(interestRoutes, { prefix: '/v1/users' });
server.register(feedRoutes, { prefix: '/v1/feed' });
server.register(postRoutes, { prefix: '/v1/posts' });
server.register(reelRoutes, { prefix: '/v1/reels' });
server.register(storyRoutes, { prefix: '/v1/stories' });
server.register(exploreRoutes, { prefix: '/v1/explore' });
server.register(searchRoutes, { prefix: '/v1/search' });
server.register(mediaRoutes, { prefix: '/v1/media' });
server.register(commentRoutes, { prefix: '/v1' });

server.get('/health', async (request, reply) => {
  return { status: 'ok' };
});

const start = async () => {
  try {
    await server.listen({ port: 3000, host: '0.0.0.0' });
    logger.info('Server running on http://localhost:3000');
  } catch (err) {
    logger.error('Startup error', err);
    process.exit(1);
  }
};

start();
