import 'package:practice/data/models/prescription_resume_model.dart';
import 'package:practice/data/sources/remote/prescription_resume_api_service.dart';

class PresubscriptionApiRepository {
  PrescriptionResumeApiService source;
  PrescriptionResumeModel? getmodel;
  PresubscriptionApiRepository({required this.source, this.getmodel});
  Future<PrescriptionResumeModel> getSubscription() async {
    return await source.preScriptionResume();
  }
}
