import 'package:domain/usecase/depth_map_process_usecase.dart';
import 'package:presentation/screen/depth_map_screen.dart';

class DepthMapViewModel {
  final ProcessDepthMapUseCase _useCase;

  DepthMapViewModel(this._useCase);

  Future<DepthMap> processDepthMap(DepthMap depthMap) async {
    return await _useCase.processDepthMap(depthMap);
  }
}