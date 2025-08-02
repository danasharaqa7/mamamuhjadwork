import 'package:muhjaaa/models/experience_post_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class ExperienceRepository {
  Future<Either<Failure, List<ExperiencePostModel>>> getApprovedPosts();
  // ✅ ADD THIS LINE
  Future<Either<Failure, List<ExperiencePostModel>>> getMyPosts();
  Future<Either<Failure, void>> submitPost({
    required String title,
    required String content,
  });
}
