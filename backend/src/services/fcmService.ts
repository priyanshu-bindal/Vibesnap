import logger from '../logger';

/**
 * MOCK FCM Service
 * Real implementation to be added in Sprint 7.
 */
class FCMService {
  /**
   * Sends a push notification to a user.
   */
  async sendNotification(userId: string, title: string, body: string, data?: any) {
    logger.info(`[MOCK FCM] Push notification sent to ${userId}: ${title} - ${body}`, data);
  }

  async sendLikeNotification(postOwnerId: string, likerUsername: string, postId: string) {
    await this.sendNotification(
      postOwnerId,
      'New Like',
      `${likerUsername} liked your post.`,
      { type: 'like', postId }
    );
  }

  async sendCommentNotification(postOwnerId: string, commenterUsername: string, postId: string) {
    await this.sendNotification(
      postOwnerId,
      'New Comment',
      `${commenterUsername} commented on your post.`,
      { type: 'comment', postId }
    );
  }

  async sendFollowNotification(targetUserId: string, followerUsername: string) {
    await this.sendNotification(
      targetUserId,
      'New Follower',
      `${followerUsername} started following you.`,
      { type: 'follow' }
    );
  }
}

export const fcmService = new FCMService();
