import 'package:test/test.dart';
import 'package:your_app/features/camera/data/datasources/camera_datasource.dart';

void main() {
  group('CameraDataSource', () {
    test('captureHighResolutionImage', () async {
      final dataSource = CameraDataSource();
      final byteStream = await dataSource.captureHighResolutionImage();
      
      expect(byteStream, isNotNull);
      expect(byteStream.length, isPositive);
    });

    test('invalid camera instance', () async {
      // Simulate camera initialization failure
      expect(() async => await CameraDataSource()._getCamera(),
         throwsA(isA<CameraException>()));
    });
  });
}