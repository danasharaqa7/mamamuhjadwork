// lib/cubits/chat_list/chat_list_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/chat_list/chat_list_state.dart';
import 'package:muhjaaa/models/chat_preview_model.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';
import 'package:muhjaaa/repositories/chat_repository.dart';
import 'package:muhjaaa/repositories/doctor_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

class ChatListCubit extends Cubit<ChatListState> {
  final ChatRepository _chatRepository;
  final DoctorRepository _doctorRepository;

  ChatListCubit(this._chatRepository, this._doctorRepository)
      : super(ChatListInitial());

  Future<void> loadChatListData() async {
    emit(ChatListLoading());
    try {
      final results = await Future.wait([
        _chatRepository.getChatSessions(),
        _chatRepository.getOnlineDoctorIds(),
      ]);

      if (isClosed) return;

      final chatPreviewsResult =
          results[0] as Either<Failure, List<ChatPreview>>;
      final onlineIdsResult = results[1] as Either<Failure, List<int>>;

      List<ChatPreview> initialChatPreviews = [];
      chatPreviewsResult.fold(
        (failure) => throw failure,
        (sessions) => initialChatPreviews = sessions,
      );

      List<int> onlineDoctorIds = [];
      onlineIdsResult.fold(
        (failure) => throw failure,
        (ids) => onlineDoctorIds = ids,
      );

      final Set<int> doctorIdsForPreviews =
          initialChatPreviews.map((p) => p.doctorId).toSet();
      final Set<int> allUniqueIds = {
        ...doctorIdsForPreviews,
        ...onlineDoctorIds
      };

      if (allUniqueIds.isEmpty) {
        emit(const ChatListLoaded(activeDoctors: [], chatPreviews: []));
        return;
      }

      final profileFutures = allUniqueIds
          .map((id) => _doctorRepository.getDoctorProfile(id.toString()));
      final profileResults = await Future.wait(profileFutures);
      if (isClosed) return;

      // ✅ --- THIS IS THE CRITICAL FIX ---
      // We build a map of profiles, but we now handle failures for each item.
      final Map<int, DoctorProfile> doctorProfileMap = {};
      for (final result in profileResults) {
        // We use .fold() to handle both the success and failure cases.
        result.fold(
          (_) {}, // On failure (like a 404), we do nothing and continue.
          (profile) {
            // On success, we add the profile to our map.
            final id = int.tryParse(profile.id);
            if (id != null) {
              doctorProfileMap[id] = profile;
            }
          },
        );
      }

      final List<ChatPreview> enrichedChatPreviews =
          initialChatPreviews.map((preview) {
        final DoctorProfile? doctorProfile = doctorProfileMap[preview.doctorId];
        if (doctorProfile != null) {
          return preview.copyWith(
            doctorImageUrl: doctorProfile.imageUrl,
            doctorSpecialty: doctorProfile.specialty,
          );
        }
        return preview;
      }).toList();

      final List<DoctorProfile> activeDoctors = onlineDoctorIds
          .map((id) => doctorProfileMap[id])
          .where((profile) => profile != null)
          .cast<DoctorProfile>()
          .toList();

      emit(
        ChatListLoaded(
          activeDoctors: activeDoctors,
          chatPreviews: enrichedChatPreviews,
        ),
      );
    } catch (e) {
      if (!isClosed) {
        emit(ChatListFailure(e is Failure ? e.message : e.toString()));
      }
    }
  }
}
