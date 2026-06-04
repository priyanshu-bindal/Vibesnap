"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.redis = void 0;
const ioredis_1 = __importDefault(require("ioredis"));
const redisUrl = process.env.REDIS_URL;
// If REDIS_URL is not provided, we can either throw an error or mock it.
// For development without Redis, we can just export a dummy or optional client.
exports.redis = redisUrl ? new ioredis_1.default(redisUrl) : null;
if (!exports.redis) {
    console.warn('REDIS_URL is not set. Caching will be disabled.');
}
else {
    exports.redis.on('error', (err) => {
        console.error('Redis Client Error', err);
    });
    exports.redis.on('connect', () => {
        console.log('Redis Client Connected');
    });
}
