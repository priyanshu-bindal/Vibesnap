"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const fastify_1 = __importDefault(require("fastify"));
const cors_1 = __importDefault(require("@fastify/cors"));
const authRoutes_1 = __importDefault(require("./routes/authRoutes"));
const userRoutes_1 = __importDefault(require("./routes/userRoutes"));
const interestRoutes_1 = __importDefault(require("./routes/interestRoutes"));
const feedRoutes_1 = __importDefault(require("./routes/feedRoutes"));
const postRoutes_1 = __importDefault(require("./routes/postRoutes"));
const mediaRoutes_1 = __importDefault(require("./routes/mediaRoutes"));
const commentRoutes_1 = __importDefault(require("./routes/commentRoutes"));
const dotenv_1 = __importDefault(require("dotenv"));
const rate_limit_1 = __importDefault(require("@fastify/rate-limit"));
const multipart_1 = __importDefault(require("@fastify/multipart"));
const static_1 = __importDefault(require("@fastify/static"));
const path_1 = __importDefault(require("path"));
const zod_1 = require("zod");
const logger_1 = __importDefault(require("./logger"));
dotenv_1.default.config();
const server = (0, fastify_1.default)({
    logger: false, // disable fastify default logger to use winston in hooks
    trustProxy: true
});
server.register(cors_1.default, {
    origin: '*',
});
server.register(rate_limit_1.default, {
    max: 100,
    timeWindow: '15 minutes'
});
server.register(multipart_1.default, {
    limits: { fileSize: 50 * 1024 * 1024 }
});
server.register(static_1.default, {
    root: path_1.default.join(__dirname, '../../public'),
    prefix: '/'
});
server.setErrorHandler(function (error, request, reply) {
    const err = error;
    if (err instanceof zod_1.ZodError) {
        reply.status(400).send({
            error: 'Validation failed',
            details: err.issues
        });
    }
    else if (err.statusCode === 429) {
        reply.status(429).send({ error: 'Rate limit exceeded' });
    }
    else {
        logger_1.default.error('Unhandled error', { error: err, url: request.url });
        reply.send(err);
    }
});
server.addHook('onRequest', (request, reply, done) => {
    logger_1.default.info('Incoming request', { method: request.method, url: request.url, ip: request.ip });
    done();
});
server.addHook('onResponse', (request, reply, done) => {
    logger_1.default.info('Request completed', { method: request.method, url: request.url, statusCode: reply.statusCode, responseTime: reply.elapsedTime });
    done();
});
server.register(authRoutes_1.default, { prefix: '/v1/auth' });
server.register(userRoutes_1.default, { prefix: '/v1/users' });
server.register(interestRoutes_1.default, { prefix: '/v1/users' });
server.register(feedRoutes_1.default, { prefix: '/v1/feed' });
server.register(postRoutes_1.default, { prefix: '/v1/posts' });
server.register(mediaRoutes_1.default, { prefix: '/v1/media' });
server.register(commentRoutes_1.default, { prefix: '/v1' });
server.get('/health', async (request, reply) => {
    return { status: 'ok' };
});
const start = async () => {
    try {
        await server.listen({ port: 3000, host: '0.0.0.0' });
        logger_1.default.info('Server running on http://localhost:3000');
    }
    catch (err) {
        logger_1.default.error('Startup error', err);
        process.exit(1);
    }
};
start();
