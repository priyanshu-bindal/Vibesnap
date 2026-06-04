import { Worker, Queue } from 'bullmq';
import sharp from 'sharp';
import path from 'path';
import fs from 'fs';
import { redis } from '../redis';
import prisma from '../prisma';
import logger from '../logger';

// Queue for image processing
export const imageQueue = new Queue('imageProcessing', { connection: redis as any });

interface ImageJobData {
  mediaId: string;
  inputPath: string;
}

// Worker to process images
export const imageWorker = new Worker<ImageJobData>('imageProcessing', async (job) => {
  const { mediaId, inputPath } = job.data;
  
  logger.info(`Starting image processing for media ${mediaId}`);
  
  const outputDir = path.join(__dirname, '../../public/uploads');
  if (!fs.existsSync(outputDir)) {
    fs.mkdirSync(outputDir, { recursive: true });
  }

  // Base names for variants
  const baseName = path.basename(inputPath, path.extname(inputPath));
  
  const variants = {
    thumb: path.join(outputDir, `${baseName}_thumb.webp`),
    small: path.join(outputDir, `${baseName}_small.webp`),
    medium: path.join(outputDir, `${baseName}_medium.webp`),
    story: path.join(outputDir, `${baseName}_story.webp`)
  };

  try {
    const pipeline = sharp(inputPath);
    const metadata = await pipeline.metadata();

    // 1. Thumb (150x150 crop)
    await pipeline.clone().resize(150, 150, { fit: 'cover' }).webp({ quality: 80 }).toFile(variants.thumb);
    
    // 2. Small (480w)
    await pipeline.clone().resize({ width: 480 }).webp({ quality: 80 }).toFile(variants.small);
    
    // 3. Medium (1080w)
    await pipeline.clone().resize({ width: 1080 }).webp({ quality: 85 }).toFile(variants.medium);
    
    // 4. Story (1080x1920)
    await pipeline.clone().resize(1080, 1920, { fit: 'cover' }).webp({ quality: 85 }).toFile(variants.story);
    
    // Update DB with processed variants
    const variantUrls = {
      thumb: `http://10.0.2.2:3000/uploads/${baseName}_thumb.webp`,
      small: `http://10.0.2.2:3000/uploads/${baseName}_small.webp`,
      medium: `http://10.0.2.2:3000/uploads/${baseName}_medium.webp`,
      story: `http://10.0.2.2:3000/uploads/${baseName}_story.webp`
    };

    await prisma.mediaFile.update({
      where: { id: mediaId },
      data: {
        status: 'ready',
        variants: variantUrls,
        processedAt: new Date(),
        width: metadata.width,
        height: metadata.height
      }
    });

    logger.info(`Completed image processing for media ${mediaId}`);
  } catch (error) {
    logger.error(`Failed to process image ${mediaId}`, error);
    await prisma.mediaFile.update({
      where: { id: mediaId },
      data: { status: 'failed' }
    });
    throw error;
  }
}, { connection: redis as any });

imageWorker.on('failed', (job, err) => {
  logger.error(`Job ${job?.id} failed with error ${err.message}`);
});
