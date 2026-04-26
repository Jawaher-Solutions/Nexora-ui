import 'package:dio/dio.dart';

/// Manual API client — wraps Dio with typed methods for every backend endpoint.
/// No code generation needed. All endpoints match nexora-backend routes exactly.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  // ── Auth (/api/v1/auth) ───────────────────────────────────────────────────

  Future<Response<dynamic>> register(Map<String, dynamic> body) =>
      _dio.post('/auth/register', data: body);

  Future<Response<dynamic>> login(Map<String, dynamic> body) =>
      _dio.post('/auth/login', data: body);

  Future<Response<dynamic>> refresh(String refreshToken) =>
      _dio.post('/auth/refresh', data: {'refreshToken': refreshToken});

  Future<Response<dynamic>> logout(String refreshToken) =>
      _dio.post('/auth/logout', data: {'refreshToken': refreshToken});

  Future<Response<dynamic>> getMe() => _dio.get('/auth/me');

  // ── Videos (/api/v1/videos) ───────────────────────────────────────────────

  Future<Response<dynamic>> requestUpload(Map<String, dynamic> body) =>
      _dio.post('/videos/upload/request', data: body);

  Future<Response<dynamic>> confirmUpload(String videoId) =>
      _dio.post('/videos/upload/confirm', data: {'videoId': videoId});

  Future<Response<dynamic>> getFeed({
    required int page,
    required int limit,
    String? type,
  }) =>
      _dio.get(
        '/videos/feed',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (type != null) 'type': type,
        },
      );

  Future<Response<dynamic>> getMyVideos({
    required int page,
    required int limit,
  }) =>
      _dio.get(
        '/videos/my-videos',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

  Future<Response<dynamic>> getVideoById(String videoId) =>
      _dio.get('/videos/$videoId');

  Future<Response<dynamic>> deleteVideo(String videoId) =>
      _dio.delete('/videos/$videoId');

  Future<Response<dynamic>> likeVideo(String videoId) =>
      _dio.post('/videos/$videoId/like');

  Future<Response<dynamic>> unlikeVideo(String videoId) =>
      _dio.delete('/videos/$videoId/like');

  Future<Response<dynamic>> dislikeVideo(String videoId) =>
      _dio.post('/videos/$videoId/dislike');

  Future<Response<dynamic>> undislikeVideo(String videoId) =>
      _dio.delete('/videos/$videoId/dislike');

  Future<Response<dynamic>> flagVideo(String videoId, String reason) =>
      _dio.post('/videos/$videoId/flag', data: {'reason': reason});

  Future<Response<dynamic>> shareVideo(String videoId) =>
      _dio.post('/videos/$videoId/share');

  // ── Social (/api/v1/social) ───────────────────────────────────────────────

  Future<Response<dynamic>> follow(String targetUserId) =>
      _dio.post('/social/follow', data: {'targetUserId': targetUserId});

  Future<Response<dynamic>> unfollow(String targetUserId) =>
      _dio.post('/social/unfollow', data: {'targetUserId': targetUserId});

  Future<Response<dynamic>> getComments(String videoId, {int page = 1, int limit = 20}) =>
      _dio.get('/social/comments/$videoId', queryParameters: {'page': page, 'limit': limit});

  Future<Response<dynamic>> postComment(String videoId, String content) =>
      _dio.post('/social/comments', data: {'videoId': videoId, 'content': content});

  Future<Response<dynamic>> postReply(String commentId, String content) =>
      _dio.post('/social/comments/$commentId/replies', data: {'content': content});

  Future<Response<dynamic>> getNotifications({int page = 1, int limit = 20}) =>
      _dio.get('/social/notifications', queryParameters: {'page': page, 'limit': limit});

  // ── Messages (/api/v1/messages) ───────────────────────────────────────────

  Future<Response<dynamic>> getConversations() =>
      _dio.get('/messages/conversations');

  Future<Response<dynamic>> getConversation(String userId) =>
      _dio.get('/messages/conversations/$userId');

  Future<Response<dynamic>> sendMessage(Map<String, dynamic> body) =>
      _dio.post('/messages/send', data: body);

  // ── E2EE (/api/v1/e2ee) ──────────────────────────────────────────────────

  Future<Response<dynamic>> uploadIdentityKey(Map<String, dynamic> body) =>
      _dio.post('/e2ee/identity-key', data: body);

  Future<Response<dynamic>> uploadSignedPreKey(Map<String, dynamic> body) =>
      _dio.post('/e2ee/signed-pre-key', data: body);

  Future<Response<dynamic>> rotateSignedPreKey(Map<String, dynamic> body) =>
      _dio.put('/e2ee/signed-pre-key/rotate', data: body);

  Future<Response<dynamic>> uploadPreKeys(Map<String, dynamic> body) =>
      _dio.post('/e2ee/pre-keys', data: body);

  Future<Response<dynamic>> getPreKeyBundle(String userId) =>
      _dio.get('/e2ee/pre-key-bundle/$userId');

  Future<Response<dynamic>> recordKeySession(Map<String, dynamic> body) =>
      _dio.post('/e2ee/sessions', data: body);

  Future<Response<dynamic>> getKeyStatus() =>
      _dio.get('/e2ee/status');
}
