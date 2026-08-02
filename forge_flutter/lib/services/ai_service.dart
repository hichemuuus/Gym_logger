import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_client.dart';
import '../data/models/models.dart';
import '../data/providers/providers.dart';

/// AI service — calls the Next.js AI endpoints (which use the z-ai-web-dev-sdk
/// server-side). We never embed the SDK key in the mobile app.
class AiService {
  final Dio _dio;
  AiService(this._dio);

  /// Recognize foods from a meal photo (base64 data URL or HTTP URL).
  Future<FoodRecognitionResult> recognizeFood({String? imageBase64, String? imageUrl}) async {
    final body = <String, dynamic>{};
    if (imageBase64 != null) body['imageBase64'] = imageBase64;
    if (imageUrl != null) body['imageUrl'] = imageUrl;
    if (body.isEmpty) throw ArgumentError('imageBase64 or imageUrl required');

    final j = await fetchJson<Map<String, dynamic>>(_dio, path: '/api/ai/food', method: 'POST', body: body);
    return FoodRecognitionResult.fromJson(j['result']);
  }

  /// Analyze a physique photo.
  Future<PhysiqueAnalysis> analyzePhysique({String? imageBase64, String? imageUrl, String? pose}) async {
    final body = <String, dynamic>{};
    if (imageBase64 != null) body['imageBase64'] = imageBase64;
    if (imageUrl != null) body['imageUrl'] = imageUrl;
    if (pose != null) body['pose'] = pose;
    if (body['imageBase64'] == null && body['imageUrl'] == null) {
      throw ArgumentError('imageBase64 or imageUrl required');
    }

    final j = await fetchJson<Map<String, dynamic>>(_dio, path: '/api/ai/physique', method: 'POST', body: body);
    return PhysiqueAnalysis.fromJson(j['result']);
  }

  /// Send a message to the AI coach.
  Future<CoachReply> sendCoachMessage({
    required String threadId,
    required String message,
    Map<String, dynamic>? context,
  }) async {
    final body = <String, dynamic>{
      'threadId': threadId,
      'message': message,
    };
    if (context != null) body['context'] = context;

    final j = await fetchJson<Map<String, dynamic>>(_dio, path: '/api/ai/coach', method: 'POST', body: body);
    return CoachReply(reply: j['reply'] ?? '', insights: j['insights'] as Map<String, dynamic>?);
  }
}

final aiServiceProvider = Provider<AiService>((ref) => AiService(ref.watch(dioProvider)));

/// Send a coach message and refresh the thread on success.
final sendCoachMessageProvider = FutureProvider.family<CoachReply, ({String threadId, String message, Map<String, dynamic>? context})>(
  (ref, args) async {
    final svc = ref.watch(aiServiceProvider);
    final reply = await svc.sendCoachMessage(threadId: args.threadId, message: args.message, context: args.context);
    ref.invalidate(coachThreadProvider);
    return reply;
  },
);
