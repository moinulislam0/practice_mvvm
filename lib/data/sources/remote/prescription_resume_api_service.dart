import 'package:practice/core/network/api_clients.dart';
import 'package:practice/core/network/api_endpoints.dart';
import 'package:practice/data/models/prescription_resume_model.dart';

class PrescriptionResumeApiService {
  ApiClient apiClient;
  PrescriptionResumeModel? getModel;
  PrescriptionResumeApiService({required this.apiClient, this.getModel});
  Future<PrescriptionResumeModel> preScriptionResume() async {
    try {
      final response = await apiClient.getRequest(
    
        endpoints: ApiEndpoints.prescriptionResume,
      );
      if (response != null && response['success'] == true) {
        getModel = PrescriptionResumeModel.fromJson(response);
        return getModel!;
      }
      throw Exception(response?['message'] ?? "failed");
    } catch (e) {
      rethrow;
    }
  }
}
