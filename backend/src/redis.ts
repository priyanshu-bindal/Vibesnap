import Redis from 'ioredis';

const redisUrl = process.env.REDIS_URL;

// If REDIS_URL is not provided, we can either throw an error or mock it.
// For development without Redis, we can just export a dummy or optional client.
export const redis = redisUrl ? new Redis(redisUrl) : null;

if (!redis) {
  console.warn('REDIS_URL is not set. Caching will be disabled.');
} else {
  redis.on('error', (err) => {
    console.error('Redis Client Error', err);
  });
  redis.on('connect', () => {
    console.log('Redis Client Connected');
  });
}
