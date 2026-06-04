import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
  console.log('Seeding database...');
  
  const passwordHash = await bcrypt.hash('password123', 10);

  // Create 5 Users
  const users = [];
  for (let i = 1; i <= 5; i++) {
    const user = await prisma.user.create({
      data: {
        username: `testuser${i}`,
        email: `test${i}@vibesnap.app`,
        passwordHash,
        displayName: `Test User ${i}`,
        bio: `This is the bio for Test User ${i}`,
      },
    });
    users.push(user);
    console.log(`Created user: ${user.username}`);
  }

  // Create 10 Posts
  for (let i = 1; i <= 10; i++) {
    const randomUser = users[Math.floor(Math.random() * users.length)];
    const post = await prisma.post.create({
      data: {
        userId: randomUser.id,
        caption: `This is test post number ${i}! #vibes`,
      },
    });
    console.log(`Created post ${i} by ${randomUser.username}`);
  }

  console.log('Seeding finished.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
