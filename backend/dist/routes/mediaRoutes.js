"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const fs_1 = __importDefault(require("fs"));
const path_1 = __importDefault(require("path"));
const util_1 = __importDefault(require("util"));
const stream_1 = require("stream");
const prisma_1 = __importDefault(require("../prisma"));
const imageProcessor_1 = require("../jobs/imageProcessor");
const pump = util_1.default.promisify(stream_1.pipeline);
const mediaRoutes = async (fastify, opts) => {
    // POST /v1/media/upload
    fastify.post('/upload', async (request, reply) => {
        const userId = request.user?.userId;
        if (!userId)
            return reply.code(401).send({ error: 'Unauthorized' });
        const data = await request.file();
        if (!data)
            return reply.code(400).send({ error: 'No file uploaded' });
        const ext = path_1.default.extname(data.filename) || '.jpg';
        const s3Key = `u/${userId}/${Date.now()}${ext}`;
        const uploadPath = path_1.default.join(__dirname, '../../public/uploads', s3Key.replace(/\//g, '_'));
        // Save file locally (mocking S3)
        await pump(data.file, fs_1.default.createWriteStream(uploadPath));
        // Get file size
        const stats = fs_1.default.statSync(uploadPath);
        // Create media record in DB
        const media = await prisma_1.default.mediaFile.create({
            data: {
                userId,
                type: 'image',
                status: 'pending',
                s3Key: s3Key,
                originalFilename: data.filename,
                mimeType: data.mimetype,
                fileSizeBytes: stats.size,
            }
        });
        // Trigger image processing job
        await imageProcessor_1.imageQueue.add('processImage', {
            mediaId: media.id,
            inputPath: uploadPath
        });
        return { mediaId: media.id, status: media.status };
    });
};
exports.default = mediaRoutes;
