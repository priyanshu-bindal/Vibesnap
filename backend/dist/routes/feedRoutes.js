"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const prisma_1 = __importDefault(require("../prisma"));
const zod_1 = require("zod");
const redis_1 = require("../redis");
const feedRoutes = async (fastify, opts) => {
    // GET /v1/feed
    fastify.get('/', async (request, reply) => {
        const userId = request.user?.userId;
        if (!userId)
            return reply.code(401).send({ error: 'Unauthorized' });
        const schema = zod_1.z.object({
            cursor: zod_1.z.string().optional(),
            limit: zod_1.z.coerce.number().min(1).max(50).default(20),
        });
        const query = schema.parse(request.query);
        const cacheKey = `feed:${userId}:cursor:${query.cursor || 'start'}`;
        if (redis_1.redis) {
            const cached = await redis_1.redis.get(cacheKey);
            if (cached)
                return JSON.parse(cached);
        }
        const posts = await prisma_1.default.post.findMany({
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
        if (redis_1.redis) {
            await redis_1.redis.set(cacheKey, JSON.stringify(response), 'EX', 300); // 5 min TTL
        }
        return response;
    });
};
exports.default = feedRoutes;
