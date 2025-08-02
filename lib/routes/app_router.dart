// lib/routes/app_router.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/add_baby/add_baby_cubit.dart';
import 'package:muhjaaa/cubits/ai_chat/ai_chat_cubit.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/cubits/chat_list/chat_list_cubit.dart';
import 'package:muhjaaa/cubits/child_details/child_details_cubit.dart';
import 'package:muhjaaa/cubits/content_library/content_library_state.dart';
import 'package:muhjaaa/cubits/conversation/conversation_cubit.dart';
import 'package:muhjaaa/cubits/my_doctors/my_doctors_cubit.dart';
import 'package:muhjaaa/cubits/profile/profile_cubit.dart';
import 'package:muhjaaa/models/ai_chat_session_model.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/models/my_appointment_model.dart';
import 'package:muhjaaa/repositories/ai_repository.dart';
import 'package:muhjaaa/repositories/auth_repository.dart';
import 'package:muhjaaa/repositories/chat_repository.dart';
import 'package:muhjaaa/repositories/child_repository.dart';
import 'package:muhjaaa/repositories/doctor_repository.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/screens/account_settings/account_settings_screen.dart';
import 'package:muhjaaa/screens/add_baby_screen.dart';
import 'package:muhjaaa/screens/ai_chat/ai_chat_screen.dart';
import 'package:muhjaaa/screens/ai_chat/ai_session_list_screen.dart';
import 'package:muhjaaa/screens/appointment_detail/appointment_detail_screen.dart';
import 'package:muhjaaa/screens/article_detail/article_detail_screen.dart';
import 'package:muhjaaa/screens/cart/cart_screen.dart';
import 'package:muhjaaa/screens/chat_list/chat_list_screen.dart';
import 'package:muhjaaa/screens/child_details/child_details_screen.dart';
import 'package:muhjaaa/screens/content_library/content_library_screen.dart';
import 'package:muhjaaa/screens/content_library/widgets/video_player_screen.dart';
import 'package:muhjaaa/screens/conversation/conversation_screen.dart';
import 'package:muhjaaa/screens/doctor_profile/doctor_profile_screen.dart';
import 'package:muhjaaa/screens/info_card_detail/info_card_detail_screen.dart';
import 'package:muhjaaa/screens/login_screen.dart';
import 'package:muhjaaa/screens/main/main_screen.dart';
import 'package:muhjaaa/screens/mothers_experiences/mothers_experiences_screen.dart';
import 'package:muhjaaa/screens/my_appointments/my_appointments_screen.dart';
import 'package:muhjaaa/screens/my_doctors/my_doctors_screen.dart';
import 'package:muhjaaa/screens/my_experiences/my_experiences_screen.dart';
import 'package:muhjaaa/screens/onboarding_welcome_screen.dart';
import 'package:muhjaaa/screens/product_detail/product_detail_screen.dart';
import 'package:muhjaaa/screens/profile/profile_screen.dart';
import 'package:muhjaaa/screens/signup_screen.dart';
import 'package:muhjaaa/screens/subscription_screen.dart';
import 'package:muhjaaa/screens/checkout/delivery_payment_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.welcomeLogo:
        return MaterialPageRoute(
          builder: (_) => const OnboardingWelcomeScreen(),
        );

      case AppRoutes.onboarding:
        return MaterialPageRoute(
          builder: (_) => const OnboardingWelcomeScreen(),
        );

      // ✅ ALL ROUTES ARE NOW CLEAN AND SIMPLE
      case AppRoutes.main:
        return MaterialPageRoute(builder: (_) => const MainScreen());

      case AppRoutes.appointments:
        return MaterialPageRoute(builder: (_) => const MyAppointmentsScreen());

      case AppRoutes.chatList:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => ChatListCubit(
              context.read<ChatRepository>(),
              context.read<DoctorRepository>(),
            )..loadChatListData(),
            child: const ChatListScreen(),
          ),
        );

      case AppRoutes.appointmentDetail:
        if (settings.arguments is MyAppointment) {
          final appointment = settings.arguments as MyAppointment;
          return MaterialPageRoute(
            builder: (_) => AppointmentDetailScreen(appointment: appointment),
          );
        }
        return _errorRoute();

      case AppRoutes.videoPlayer:
        if (settings.arguments is VideoContent) {
          final video = settings.arguments as VideoContent;
          return MaterialPageRoute(
            builder: (_) => VideoPlayerScreen(video: video),
          );
        }
        return _errorRoute();

      case AppRoutes.contentLibrary:
        // This can remain as is, since it's a parameter, not a provider.
        final contentType =
            settings.arguments as ContentType? ?? ContentType.cards;
        return MaterialPageRoute(
          builder: (_) => ContentLibraryScreen(initialContentType: contentType),
        );

      case AppRoutes.mothersExperiences:
        return MaterialPageRoute(
          builder: (_) => const MothersExperiencesScreen(),
        );

      case AppRoutes.myExperiences:
        return MaterialPageRoute(
          builder: (_) => const MyExperiencesScreen(),
        );

      case AppRoutes.myDoctors:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) =>
                MyDoctorsCubit(context.read<DoctorRepository>())
                  ..fetchFollowedDoctors(),
            child: const MyDoctorsScreen(),
          ),
        );

      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case AppRoutes.accountSettings:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => ProfileCubit(
              authRepository: context.read<AuthRepository>(),
              authCubit: context.read<AuthCubit>(),
            )..fetchUserProfile(),
            child: const AccountSettingsScreen(),
          ),
        );

      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case AppRoutes.signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());

      case AppRoutes.addBaby:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => AddBabyCubit(context.read<ChildRepository>()),
            child: const AddBabyScreen(),
          ),
        );

      case AppRoutes.subscription:
        return MaterialPageRoute(builder: (_) => const SubscriptionScreen());

      case AppRoutes.checkout:
        return MaterialPageRoute(builder: (_) => const DeliveryPaymentScreen());

      case AppRoutes.childDetails:
        if (settings.arguments is int) {
          final childId = settings.arguments as int;
          return MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (_) => ChildDetailsCubit(
                childId: childId,
                childRepository: context.read<ChildRepository>(),
              )..fetchChildDetails(),
              child: const ChildDetailsScreen(),
            ),
          );
        }
        return _errorRoute();

      case AppRoutes.aiSessionList:
        return MaterialPageRoute(
          builder: (context) => const AiSessionListScreen(),
        );

      case AppRoutes.aiChat:
        final session = settings.arguments as AiChatSession?;
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) {
              final cubit = AiChatCubit(
                aiRepository: context.read<AiRepository>(),
                authCubit: context.read<AuthCubit>(),
              );
              if (session != null) {
                cubit.initializeSession(session);
              }
              return cubit;
            },
            child: AiChatScreen(session: session),
          ),
        );
      case AppRoutes.infoCardDetail:
        if (settings.arguments is String) {
          final cardId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => InfoCardDetailScreen(cardId: cardId),
          );
        }
        return _errorRoute();

      case AppRoutes.articleDetail:
        if (settings.arguments is String) {
          final articleId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => ArticleDetailScreen(articleId: articleId),
          );
        }
        return _errorRoute();

      case AppRoutes.doctorProfile:
        if (settings.arguments is String) {
          final doctorId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => DoctorProfileScreen(doctorId: doctorId),
          );
        }
        return _errorRoute();

      case AppRoutes.productDetail:
        if (settings.arguments is String) {
          final productId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: productId),
          );
        }
        return _errorRoute();

      case AppRoutes.cart:
        return MaterialPageRoute(builder: (_) => const CartScreen());

      case AppRoutes.conversation:
        if (settings.arguments is Map<String, dynamic>) {
          final args = settings.arguments as Map<String, dynamic>;

          final int? sessionId = args['sessionId'];
          final int? doctorId = args['doctorId'];
          final String contactName = args['contactName'];
          final String contactImageUrl = args['contactImageUrl'];

          return MaterialPageRoute(
            builder: (context) {
              return BlocProvider(
                create: (context) => ConversationCubit(
                  repository: context.read<ChatRepository>(),
                  authCubit: context.read<AuthCubit>(),
                  sessionId: sessionId,
                  doctorId: doctorId,
                )..initiateChat(),
                child: ConversationScreen(
                  contactName: contactName,
                  contactImageUrl: contactImageUrl,
                ),
              );
            },
          );
        }
        return _errorRoute();

      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) {
        return Scaffold(
          appBar: AppBar(title: const Text('خطأ')),
          body: const Center(child: Text('الصفحة غير موجودة!')),
        );
      },
    );
  }
}
