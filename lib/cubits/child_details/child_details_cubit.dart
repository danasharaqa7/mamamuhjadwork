import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/child_details/child_details_state.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/repositories/child_repository.dart';

class ChildDetailsCubit extends Cubit<ChildDetailsState> {
  final ChildRepository _childRepository;
  final int childId;

  ChildDetailsCubit({
    required this.childId,
    required ChildRepository childRepository,
  }) : _childRepository = childRepository,
       super(const ChildDetailsState());

  Future<void> fetchChildDetails() async {
    emit(state.copyWith(status: ChildDetailsStatus.loading));
    final result = await _childRepository.getChildDetails(childId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ChildDetailsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (child) => emit(
        state.copyWith(status: ChildDetailsStatus.success, childInfo: child),
      ),
    );
  }

  // ✅ --- تم تعديل هذه الدالة للتعامل مع التحديث --- ✅
  Future<void> saveChildDetails(BabyInfoModel updatedInfo) async {
    // 1. اعرض حالة التحديث في الواجهة
    emit(state.copyWith(status: ChildDetailsStatus.updating));

    // 2. أرسل البيانات المحدثة إلى الـ API
    final result = await _childRepository.updateChild(updatedInfo);

    // 3. تعامل مع النتيجة
    result.fold(
      (failure) {
        // في حالة الفشل، ارجع للحالة السابقة مع عرض رسالة خطأ
        emit(
          state.copyWith(
            status: ChildDetailsStatus.failure,
            errorMessage: failure.message,
          ),
        );
        // أعد الحالة إلى success لكي لا يبقى مؤشر التحميل ظاهراً
        emit(state.copyWith(status: ChildDetailsStatus.success));
      },
      (successfullyUpdatedChild) {
        // في حالة النجاح، أرسل الحالة الجديدة مع البيانات المحدثة
        emit(
          state.copyWith(
            status: ChildDetailsStatus.updateSuccess,
            childInfo: successfullyUpdatedChild,
          ),
        );
      },
    );
  }
}
