import 'package:get_it/get_it.dart';
  
class DioClientImpl {
  static Future<void> init() async {
    final dio = Dio();
    final dioClient = DioClient(dio);
    await GetIt.I.registerSingleton<DioClient>(dioClient);
  }
}