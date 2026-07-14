import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:practice/core/network/api_clients.dart';
import 'package:practice/core/network/error_handle.dart';
import 'package:practice/data/repositories/favourite_id_api_service.dart';
import 'package:practice/data/sources/remote/favourite_id_api_service.dart';
import 'package:riverpod/legacy.dart';

class FavouriteIdState {
  final bool isloading;
  final String? errormessage;
  FavouriteIdState({required this.isloading, this.errormessage});
  FavouriteIdState copyWith({bool? isloading, String? errormessage}) {
    return FavouriteIdState(
      isloading: isloading ?? this.isloading,
      errormessage: errormessage ?? this.errormessage,
    );
  }
}

class FavouriteIdProvider extends StateNotifier<FavouriteIdState> {
  FavouriteIdApiRepository resource;
  FavouriteIdProvider({required this.resource})
    : super(FavouriteIdState(isloading: false));
  Future<bool> favouriteid({required String id}) async {
    state = state.copyWith(isloading: true, errormessage: null);
    try {
      
      final response = await resource.favourite(id: id);
      state = state.copyWith(isloading: false, errormessage: null);
      return response;
    } catch (e) {
      state = state.copyWith(
        isloading: false,
        errormessage: ErrorHandle.formatErrorMessage(e),
      );
      rethrow;
    }
  }
}

final favouriteIdProvider =
    StateNotifierProvider<FavouriteIdProvider, FavouriteIdState>((ref) {
      return FavouriteIdProvider(
        resource: FavouriteIdApiRepository(
          source: FavouriteIdApiService(apiClient: ApiClient()),
        ),
      );
    });
