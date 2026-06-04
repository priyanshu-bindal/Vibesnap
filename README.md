# VibeSnap

A production-grade Instagram-inspired social media app built with Flutter (Frontend) and Node.js/Fastify (Backend).

## Getting Started

### Backend
1. Navigate to `/backend`.
2. Ensure you have Docker installed and running.
3. Run `docker-compose up -d` to start PostgreSQL and Redis.
4. Run `npm install` to install dependencies.
5. Create a `.env` file in the `/backend` folder with `DATABASE_URL=postgresql://vibesnap:password@localhost:5432/vibesnap?schema=public` and `JWT_SECRET=yoursecret`.
6. Run `npx prisma migrate dev --name init` to apply the database schema.
7. Run `npm run seed` to populate the database with test users and posts.
8. Run `npm run dev` to start the backend server on `http://localhost:3000`.

### Frontend
1. Ensure the Flutter SDK is installed.
2. From the project root, run `flutter pub get` to install dependencies.
3. Create a `.env` file in the root with `API_BASE_URL=http://localhost:3000/v1`.
4. Run the app with `flutter run` on your preferred device/emulator.

## Architecture
- **Frontend**: Clean Architecture (Presentation, Domain, Data, Core) using `flutter_bloc` for state management and `get_it` for dependency injection.
- **Backend**: Three-Tier Architecture using Fastify, Prisma ORM, and Zod validation.

## Sprint 1 Features
- Clean Architecture Project Structure
- Light/Dark Theme System with persistence
- Advanced Network Layer with Auth/Refresh interceptors
- Complete Authentication flow (Data, Domain, BLoC, Presentation)
- Full Database Schema defined via Prisma
