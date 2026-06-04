abstract class ProfileRepository {
  Future<void> followUser(String userId);
  Future<void> unfollowUser(String userId);
}
