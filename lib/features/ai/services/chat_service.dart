import 'health_assistant_service.dart';

class ChatService {
  Future<HealthAssistantResponse> getDailyAnalytics() {
    return HealthAssistantService.instance.fetchDailyInsights();
  }

  Future<HealthAssistantResponse> sendMessage(
    String query, {
    String? imageDataUri,
    String? imageMimeType,
  }) {
    return HealthAssistantService.instance.callHealthAssistant(
      query: query,
      imageDataUri: imageDataUri,
      imageMimeType: imageMimeType,
    );
  }
}