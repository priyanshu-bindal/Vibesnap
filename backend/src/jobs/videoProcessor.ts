import { Worker, Queue } from 'bullmq';
import path from 'path';
import fs from 'fs';
import { redis } from '../redis';
import prisma from '../prisma';
import logger from '../logger';

// Queue for video processing
export const videoQueue = new Queue('videoProcessing', { connection: redis as any });

interface VideoJobData {
  mediaId: string;
  inputPath: string;
}

// 1x1 transparent WebP base64 for dummy thumbnail
const DUMMY_WEBP = Buffer.from('UklGRjIAAABXRUJQVlA4ICYAAACyAgCdASoBAAEALmk0mk0iIiIiIgBoSygABc6zbAAA/v56QAAAAA==', 'base64');

// Worker to process videos (MOCKED)
export const videoWorker = new Worker<VideoJobData>('videoProcessing', async (job) => {
  const { mediaId, inputPath } = job.data;
  
  logger.info(`Starting video processing for media ${mediaId} (MOCKED - 10s delay)`);
  
  const outputDir = path.join(__dirname, '../../public/uploads');
  if (!fs.existsSync(outputDir)) {
    fs.mkdirSync(outputDir, { recursive: true });
  }

  // Base names for variants
  const baseName = path.basename(inputPath, path.extname(inputPath));
  
  const variants = {
    thumb: path.join(outputDir, `${baseName}_thumb.webp`),
    '480p': path.join(outputDir, `${baseName}_480p.mp4`),
    '720p': path.join(outputDir, `${baseName}_720p.mp4`),
    '1080p': path.join(outputDir, `${baseName}_1080p.mp4`),
  };

  try {
    // 1. Mock the delay
    await new Promise(resolve => setTimeout(resolve, 10000));

    // 2. Create dummy files so the client doesn't get 404s
    fs.writeFileSync(variants.thumb, DUMMY_WEBP);
    fs.copyFileSync(inputPath, variants['480p']);
    fs.copyFileSync(inputPath, variants['720p']);
    fs.copyFileSync(inputPath, variants['1080p']);
    
    // Update DB with processed variants
    const variantUrls = {
      thumb: `http://10.0.2.2:3000/uploads/${baseName}_thumb.webp`,
      '480p': `http://10.0.2.2:3000/uploads/${baseName}_480p.mp4`,
      '720p': `http://10.0.2.2:3000/uploads/${baseName}_720p.mp4`,
      '1080p': `http://10.0.2.2:3000/uploads/${baseName}_1080p.mp4`,
    };

    await prisma.mediaFile.update({
      where: { id: mediaId },
      data: {
        status: 'ready',
        variants: variantUrls,
        processedAt: new Date(),
        // mock dimensions
        width: 1080,
        height: 1920
      }
    });

    logger.info(`Completed video processing for media ${mediaId} (MOCKED)`);
  } catch (error) {
    logger.error(`Failed to process video ${mediaId}`, error);
    await prisma.mediaFile.update({
      where: { id: mediaId },
      data: { status: 'failed' }
    });
    throw error;
  }
}, { connection: redis as any });

videoWorker.on('failed', (job, err) => {
  logger.error(`Job ${job?.id} failed with error ${err.message}`);
});
