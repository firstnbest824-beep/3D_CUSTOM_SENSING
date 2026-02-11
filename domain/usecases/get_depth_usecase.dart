import 'package:domain/repositories/depth_repository.dart';
import 'package:domain/entities/failure.dart';

class DepthEstimationUseCase {
  final DepthRepository _repository;

  DepthEstimationUseCase(this._repository);

  Future<Either<DepthMap, Failure>> call(File image) async {
    try {
      final response = await _repository.estimateDepth(image);
      // DepthMap을 반환하는 로직
      return Right(response.depthMap);
    } on DioError catch (e) {
      // 네트워크 오류 처리
      return Left(Failure(message: 'Network error: ${e.message}'));
    } catch (e) {
      // 기타 오류 처리
      return Left(Failure(message: 'Unexpected error: $e'));
    }
  }
}