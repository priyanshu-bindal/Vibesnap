"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.imageWorker = exports.imageQueue = void 0;
const bullmq_1 = require("bullmq");
const sharp_1 = __importDefault(require("sharp"));
const path_1 = __importDefault(require("path"));
const fs_1 = __importDefault(require("fs"));
const redis_1 = require("../redis");
const prisma_1 = __importDefault(require("../prisma"));
const logger_1 = __importDefault(require("../logger"));
// Queue for image processing
exports.imageQueue = new bullmq_1.Queue('imageProcessing', { connection: redis_1.redis });
// Worker to process images
exports.imageWorker = new bullmq_1.Worker('imageProcessing', async (job) => {
    const { mediaId, inputPath } = job.data;
    logger_1.default.info(`Starting image processing for media ${mediaId}`);
    const outputDir = path_1.default.join(__dirname, '../../public/uploads');
    if (!fs_1.default.existsSync(outputDir)) {
        fs_1.default.mkdirSync(outputDir, { recursive: true });
    }
    // Base names for variants
    const baseName = path_1.default.basename(inputPath, path_1.default.extname(inputPath));
    const variants = {
        thumb: path_1.default.join(outputDir, `${baseName}_thumb.webp`),
        small: path_1.default.join(outputDir, `${baseName}_small.webp`),
        medium: path_1.default.join(outputDir, `${baseName}_medium.webp`),
        story: path_1.default.join(outputDir, `${baseName}_story.webp`)
    };
    try {
        const pipeline = (0, sharp_1.default)(inputPath);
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
        await prisma_1.default.mediaFile.update({
            where: { id: mediaId },
            data: {
                status: 'ready',
                variants: variantUrls,
                processedAt: new Date(),
                width: metadata.width,
                height: metadata.height
            }
        });
        logger_1.default.info(`Completed image processing for media ${mediaId}`);
    }
    catch (error) {
        logger_1.default.error(`Failed to process image ${mediaId}`, error);
        await prisma_1.default.mediaFile.update({
            where: { id: mediaId },
            data: { status: 'failed' }
        });
        throw error;
    }
}, { connection: redis_1.redis });
exports.imageWorker.on('failed', (job, err) => {
    logger_1.default.error(`Job ${job?.id} failed with error ${err.message}`);
});
