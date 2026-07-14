import 'package:practice/core/network/api_clients.dart';
import 'package:practice/core/network/api_endpoints.dart';

class FavouriteIdApiService {
  ApiClient apiClient;
  FavouriteIdApiService({required this.apiClient});
  Future<bool> favouriteId({required String id})async{
   try{
    final response = await apiClient.postRequest(
    
      endpoints: ApiEndpoints.favouriteId(id),);
    if(response !=null && response['success'] == true){
      return true;
      }
      throw Exception(response!['message ']?? "faided");
   }
    catch(e){
        throw Exception(e.toString());
    }
  }
}