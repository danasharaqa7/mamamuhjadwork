import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/repositories/child_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

class MockChildRepository implements ChildRepository {
  @override
  Future<Either<Failure, void>> createChild(BabyInfoModel childInfo) async {
    return const Right(null);
  }

  @override
  Future<Either<Failure, BabyInfoModel>> getChildDetails(int childId) async {
    return const Right(BabyInfoModel(id: 1, name: 'Test Baby'));
  }

  @override
  Future<Either<Failure, List<BabyInfoModel>>> getChildren() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, void>> deleteChild(int childId) {
    // TODO: implement deleteChild
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, BabyInfoModel>> updateChild(BabyInfoModel childInfo) {
    // TODO: implement updateChild
    throw UnimplementedError();
  }
}
