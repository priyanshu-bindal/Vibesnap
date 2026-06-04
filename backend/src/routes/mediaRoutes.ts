import { FastifyInstance, FastifyPluginAsync } from 'fastify';
import fs from 'fs';
import path from 'path';
import util from 'util';
import { pipeline } from 'stream';
import prisma from '../prisma';
import { imageQueue } from '../jobs/imageProcessor';
import { videoQueue } from '../jobs/videoProcessor';

const pump = util.promisify(pipeline);

const mediaRoutes: FastifyPluginAsync = async (fastify, opts) => {
  // POST /v1/media/upload
  fastify.post('/upload', async (request, reply) => {
    const userId = (request as any).user?.userId;
    if (!userId) return reply.code(401).send({ error: 'Unauthorized' });

    const data = await request.file();
    if (!data) return reply.code(400).send({ error: 'No file uploaded' });

    const ext = path.extname(data.filename) || '.jpg';
    const s3Key = `u/${userId}/${Date.now()}${ext}`;
    const uploadPath = path.join(__dirname, '../../public/uploads', s3Key.replace(/\//g, '_'));
    
    // Save file locally (mocking S3)
    await pump(data.file, fs.createWriteStream(uploadPath));

    // Get file size
    const stats = fs.statSync(uploadPath);

    const isVideo = data.mimetype.startsWith('video/');
    const mediaType = isVideo ? 'video' : 'image';

    // Create media record in DB
    const media = await prisma.mediaFile.create({
      data: {
        userId,
        type: mediaType,
        status: 'pending',
        s3Key: s3Key,
        originalFilename: data.filename,
        mimeType: data.mimetype,
        fileSizeBytes: stats.size,
      }
    });

    if (isVideo) {
      // Trigger video processing job
      await videoQueue.add('processVideo', {
        mediaId: media.id,
        inputPath: uploadPath
      });
    } else {
      // Trigger image processing job
      await imageQueue.add('processImage', {
        mediaId: media.id,
        inputPath: uploadPath
      });
    }

    return { mediaId: media.id, status: media.status };
  });
};

export default mediaRoutes;
