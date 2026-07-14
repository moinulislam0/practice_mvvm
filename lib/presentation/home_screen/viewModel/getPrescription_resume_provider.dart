import 'package:flutter_riverpod/legacy.dart';
import 'package:practice/core/network/api_clients.dart';
import 'package:practice/data/models/prescription_resume_model.dart';
import 'package:practice/data/repositories/preSubscription_api_repository.dart';
import 'package:practice/data/sources/remote/prescription_resume_api_service.dart';

class GetPrescriptionState {
  final bool isloading;
  final String? erromessage;
  PrescriptionResumeModel? getModel;
  GetPrescriptionState({
    required this.isloading,
    this.erromessage,
    this.getModel,
  });
  GetPrescriptionState copyWith({
    bool? isloading,
    String? errormessage,
    PrescriptionResumeModel? getModel,
  }) {
    return GetPrescriptionState(
      isloading: isloading ?? this.isloading,
      erromessage: errormessage ?? this.erromessage,
      getModel: getModel ?? this.getModel,
    );
  }
}

class GetprescriptionResumeProvider
    extends StateNotifier<GetPrescriptionState> {
  PresubscriptionApiRepository source;
  GetprescriptionResumeProvider({required this.source})
    : super(GetPrescriptionState(isloading: false));
  Future<void> getPreScription() async {
    state = state.copyWith(isloading: true, errormessage: null);
    try {
      final response = await source.getSubscription();
      state = state.copyWith(isloading: false, errormessage: null,getModel: response);
    } catch (e) {
      state = state.copyWith(isloading: false, errormessage: e.toString());
    }
  }
}

final getPrescriptionResumeProvider =
    StateNotifierProvider<GetprescriptionResumeProvider, GetPrescriptionState>((
      ref,
    ) {
      return GetprescriptionResumeProvider(
        source: PresubscriptionApiRepository(
          source: PrescriptionResumeApiService(apiClient: ApiClient()),
        ),
      );
    });
