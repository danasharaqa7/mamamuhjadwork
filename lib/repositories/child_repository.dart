import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class ChildRepository {
  Future<Either<Failure, List<BabyInfoModel>>> getChildren();
  Future<Either<Failure, BabyInfoModel>> getChildDetails(int childId);
  Future<Either<Failure, void>> createChild(BabyInfoModel childInfo);
  Future<Either<Failure, void>> deleteChild(int childId);
  // --- ADD THIS LINE ---
  Future<Either<Failure, BabyInfoModel>> updateChild(BabyInfoModel childInfo);
}
