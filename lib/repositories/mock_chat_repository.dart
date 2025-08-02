// import 'dart:async';
// import 'dart:math';

// import 'package:muhjaaa/models/chat_preview_model.dart';
// import 'package:muhjaaa/models/message_model.dart';
// import 'package:muhjaaa/repositories/chat_repository.dart';
// import 'package:muhjaaa/repositories/failure.dart';
// import 'package:muhjaaa/utils/either.dart';

// class MockChatRepository implements ChatRepository {
//   final List<Message> _mockMessages = [
//     const Message(
//       senderUsername: 'doctor_ahmad',
//       message: 'مرحباً بك يا مهجة، كيف يمكنني مساعدتك اليوم؟',
//       timestamp: '2025-07-02T15:00:00Z',
//     ),
//     const Message(
//       senderUsername: 'mustafa',
//       message: 'مرحبا دكتور، لدي سؤال بخصوص نوم طفلي، فهو لا ينام بشكل جيد',
//       timestamp: '2025-07-02T15:01:00Z',
//     ),
//   ];

//   @override
//   Future<Either<Failure, int>> startChatSession(int doctorId) async {
//     // In a mock, we can just return a random session ID.
//     await Future.delayed(const Duration(milliseconds: 200));
//     final sessionId = Random().nextInt(100) + 1;
//     print(
//       "MockChatRepository: Started session $sessionId for doctor $doctorId",
//     );
//     return Right(sessionId);
//   }

//   @override
//   Future<Either<Failure, Stream<Message>>> getMessages({
//     required int sessionId,
//   }) async {
//     // Simulate fetching initial messages and then streaming new ones.
//     final controller = StreamController<Message>();

//     // Add historical messages
//     for (final msg in _mockMessages) {
//       controller.add(msg);
//     }

//     // Simulate a new message from the doctor after a delay
//     Future.delayed(const Duration(seconds: 5), () {
//       if (!controller.isClosed) {
//         controller.add(
//           const Message(
//             senderUsername: 'doctor_ahmad',
//             message: 'بالتأكيد، أخبريني المزيد عن نمط نومه الحالي.',
//             timestamp: '2025-07-02T15:05:00Z',
//           ),
//         );
//       }
//     });

//     return Right(controller.stream);
//   }

//   @override
//   void sendMessage({required String text}) {
//     print("MockChatRepository: Pretending to send message: $text");
//     // In a real scenario, the WebSocket would broadcast this back.
//     // Our mock stream controller will simulate this.
//   }

//   @override
//   void dispose() {
//     print("MockChatRepository: Disposing resources.");
//   }
// }
