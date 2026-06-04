"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const zod_1 = require("zod");
const prisma_1 = __importDefault(require("../prisma"));
const commentRoutes = async (fastify, opts) => {
    // GET /v1/posts/:id/comments
    fastify.get('/posts/:id/comments', async (request, reply) => {
        const postId = request.params.id;
        const schema = zod_1.z.object({
            cursor: zod_1.z.string().optional(),
            limit: zod_1.z.coerce.number().min(1).max(50).default(20),
        });
        const query = schema.parse(request.query);
        const comments = await prisma_1.default.comment.findMany({
            where: { postId, parentCommentId: null, deletedAt: null },
            take: query.limit,
            skip: query.cursor ? 1 : 0,
            ...(query.cursor && { cursor: { id: query.cursor } }),
            orderBy: { createdAt: 'desc' },
            include: {
                user: { select: { id: true, username: true, avatarMediaId: true } },
                replies: {
                    take: 3, // only load top 3 replies for preview
                    orderBy: { createdAt: 'asc' },
                    include: {
                        user: { select: { id: true, username: true, avatarMediaId: true } }
                    }
                }
            }
        });
        const nextCursor = comments.length === query.limit ? comments[comments.length - 1].id : null;
        return { data: comments, pagination: { nextCursor } };
    });
    // POST /v1/posts/:id/comments
    fastify.post('/posts/:id/comments', async (request, reply) => {
        const userId = request.user?.userId;
        const postId = request.params.id;
        if (!userId)
            return reply.code(401).send({ error: 'Unauthorized' });
        const schema = zod_1.z.object({
            body: zod_1.z.string().min(1).max(1000),
            parentCommentId: zod_1.z.string().uuid().optional()
        });
        const parsed = schema.parse(request.body);
        const comment = await prisma_1.default.$transaction(async (tx) => {
            const c = await tx.comment.create({
                data: {
                    userId,
                    postId,
                    body: parsed.body,
                    parentCommentId: parsed.parentCommentId
                },
                include: {
                    user: { select: { id: true, username: true, avatarMediaId: true } }
                }
            });
            await tx.post.update({
                where: { id: postId },
                data: { commentCount: { increment: 1 } }
            });
            return c;
        });
        return comment;
    });
    // DELETE /v1/comments/:id
    fastify.delete('/comments/:id', async (request, reply) => {
        const userId = request.user?.userId;
        const commentId = request.params.id;
        if (!userId)
            return reply.code(401).send({ error: 'Unauthorized' });
        const comment = await prisma_1.default.comment.findUnique({ where: { id: commentId } });
        if (!comment)
            return reply.code(404).send({ error: 'Comment not found' });
        if (comment.userId !== userId)
            return reply.code(403).send({ error: 'Forbidden' });
        await prisma_1.default.$transaction(async (tx) => {
            await tx.comment.update({
                where: { id: commentId },
                data: { deletedAt: new Date() }
            });
            await tx.post.update({
                where: { id: comment.postId },
                data: { commentCount: { decrement: 1 } }
            });
        });
        return { success: true };
    });
};
exports.default = commentRoutes;
