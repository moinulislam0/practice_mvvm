import 'package:practice/data/sources/remote/favourite_id_api_service.dart';

class FavouriteIdApiRepository {
  FavouriteIdApiService source;
  FavouriteIdApiRepository({required this.source});
  Future<bool> favourite( {required String id})async{
   return await source.favouriteId(id: id);
  }
}
