"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.default = authRoutes;
const zod_1 = require("zod");
const bcrypt_1 = __importDefault(require("bcrypt"));
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
const prisma_1 = __importDefault(require("../prisma"));
const JWT_SECRET = process.env.JWT_SECRET || 'supersecret';
const registerSchema = zod_1.z.object({
    username: zod_1.z.string().min(3).max(30),
    email: zod_1.z.string().email(),
    password: zod_1.z.string().min(6),
});
const loginSchema = zod_1.z.object({
    email: zod_1.z.string().email(),
    password: zod_1.z.string().min(6),
});
async function authRoutes(fastify) {
    fastify.post('/register', async (request, reply) => {
        try {
            const { username, email, password } = registerSchema.parse(request.body);
            const existingUser = await prisma_1.default.user.findFirst({
                where: { OR: [{ email }, { username }] },
            });
            if (existingUser) {
                return reply.status(400).send({ message: 'User already exists' });
            }
            const passwordHash = await bcrypt_1.default.hash(password, 10);
            const user = await prisma_1.default.user.create({
                data: { username, email, passwordHash, displayName: username },
            });
            const accessToken = jsonwebtoken_1.default.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '1h' });
            const refreshToken = jsonwebtoken_1.default.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '30d' });
            // Save refresh token
            await prisma_1.default.refreshToken.create({
                data: {
                    userId: user.id,
                    tokenHash: await bcrypt_1.default.hash(refreshToken, 10),
                    expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
                },
            });
            return {
                user: { id: user.id, username: user.username, email: user.email, displayName: user.displayName },
                access_token: accessToken,
                refresh_token: refreshToken,
            };
        }
        catch (error) {
            if (error instanceof zod_1.z.ZodError) {
                return reply.status(400).send({ message: 'Invalid data', errors: error.issues });
            }
            fastify.log.error(error);
            return reply.status(500).send({ message: 'Internal server error' });
        }
    });
    fastify.post('/login', async (request, reply) => {
        try {
            const { email, password } = loginSchema.parse(request.body);
            const user = await prisma_1.default.user.findUnique({ where: { email } });
            if (!user || !user.passwordHash) {
                return reply.status(401).send({ message: 'Invalid credentials' });
            }
            const isValid = await bcrypt_1.default.compare(password, user.passwordHash);
            if (!isValid) {
                return reply.status(401).send({ message: 'Invalid credentials' });
            }
            const accessToken = jsonwebtoken_1.default.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '1h' });
            const refreshToken = jsonwebtoken_1.default.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '30d' });
            await prisma_1.default.refreshToken.create({
                data: {
                    userId: user.id,
                    tokenHash: await bcrypt_1.default.hash(refreshToken, 10),
                    expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
                },
            });
            return {
                user: { id: user.id, username: user.username, email: user.email, displayName: user.displayName },
                access_token: accessToken,
                refresh_token: refreshToken,
            };
        }
        catch (error) {
            fastify.log.error(error);
            return reply.status(500).send({ message: 'Internal server error' });
        }
    });
    fastify.post('/refresh', async (request, reply) => {
        // Basic implementation for Sprint 1
        const { refresh_token } = request.body;
        if (!refresh_token) {
            return reply.status(400).send({ message: 'Refresh token missing' });
        }
        try {
            const decoded = jsonwebtoken_1.default.verify(refresh_token, JWT_SECRET);
            const accessToken = jsonwebtoken_1.default.sign({ userId: decoded.userId }, JWT_SECRET, { expiresIn: '1h' });
            return { access_token: accessToken, refresh_token }; // Returning old refresh for now
        }
        catch (e) {
            return reply.status(401).send({ message: 'Invalid refresh token' });
        }
    });
    fastify.post('/logout', async (request, reply) => {
        // Basic implementation for Sprint 1
        return { message: 'Logged out successfully' };
    });
}
