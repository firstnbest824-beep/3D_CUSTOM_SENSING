import 'package:your_app/entities/PhotoEntity.dart';

abstract class PhotoRepository {
  Future<PhotoEntity> fetchPhoto();
}