"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const zod_1 = require("zod");
const prisma_1 = __importDefault(require("../prisma"));
const interestCategories = [
    'Photography', 'Travel', 'Food', 'Music', 'Fashion',
    'Sports', 'Art', 'Technology', 'Gaming', 'Fitness'
];
const interestRoutes = async (fastify, opts) => {
    // GET /v1/users/interests
    fastify.get('/interests', async (request, reply) => {
        return { categories: interestCategories };
    });
    // POST /v1/users/interests
    fastify.post('/interests', async (request, reply) => {
        const userId = request.user?.userId;
        if (!userId)
            return reply.code(401).send({ error: 'Unauthorized' });
        const schema = zod_1.z.object({
            interests: zod_1.z.array(zod_1.z.string()).min(3, "Select at least 3 interests"),
        });
        const parsed = schema.parse(request.body);
        // Filter to valid categories only to prevent junk data
        const validInterests = parsed.interests.filter(i => interestCategories.includes(i));
        if (validInterests.length < 3) {
            return reply.code(400).send({ error: 'Select at least 3 valid interests' });
        }
        const updatedUser = await prisma_1.default.user.update({
            where: { id: userId },
            data: { interests: validInterests },
            select: { id: true, interests: true }
        });
        return { success: true, interests: updatedUser.interests };
    });
};
exports.default = interestRoutes;
