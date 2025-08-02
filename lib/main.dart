// lib/main.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/cubits/cart/cart_cubit.dart';
import 'package:muhjaaa/cubits/children/children_cubit.dart';
import 'package:muhjaaa/cubits/connectivity/connectivity_cubit.dart';
import 'package:muhjaaa/cubits/content_library/content_library_cubit.dart';
import 'package:muhjaaa/cubits/doctors/doctors_cubit.dart';
import 'package:muhjaaa/cubits/experience/experience_cubit.dart';
import 'package:muhjaaa/cubits/my_appointments/my_appointments_cubit.dart';
import 'package:muhjaaa/cubits/store/store_cubit.dart';
import 'package:muhjaaa/data/repositories/ai_repository_impl.dart';
import 'package:muhjaaa/data/repositories/appointment_repository_impl.dart';
import 'package:muhjaaa/data/repositories/auth_repository_impl.dart';
import 'package:muhjaaa/data/repositories/chat_repository_impl.dart';
import 'package:muhjaaa/data/repositories/child_repository_impl.dart';
import 'package:muhjaaa/data/repositories/content_repository_impl.dart';
import 'package:muhjaaa/data/repositories/doctor_repository_impl.dart';
import 'package:muhjaaa/data/repositories/experience_repository_impl.dart';
import 'package:muhjaaa/data/repositories/home_repository_impl.dart'; // Make sure this is imported
import 'package:muhjaaa/models/user_model.dart';
import 'package:muhjaaa/repositories/ai_repository.dart';
import 'package:muhjaaa/repositories/appointment_repository.dart';
import 'package:muhjaaa/repositories/auth_repository.dart';
import 'package:muhjaaa/repositories/chat_repository.dart';
import 'package:muhjaaa/repositories/child_repository.dart';
import 'package:muhjaaa/repositories/content_repository.dart';
import 'package:muhjaaa/repositories/doctor_repository.dart';
import 'package:muhjaaa/repositories/experience_repository.dart';
import 'package:muhjaaa/repositories/home_repository.dart';
import 'package:muhjaaa/repositories/mock_store_repository.dart';
import 'package:muhjaaa/repositories/store_repository.dart';
import 'package:muhjaaa/routes/app_router.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/services/api_service.dart';
import 'package:muhjaaa/services/connectivity_service.dart';
import 'package:muhjaaa/services/local_storage_service.dart';
import 'package:muhjaaa/services/notification_service.dart';
import 'package:muhjaaa/utils/app_theme.dart';
import 'package:muhjaaa/widgets/connectivity_banner.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

const String oneSignalAppId = "b16a821c-b1ac-4bcb-b3e5-5f9105c795ba";

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar', null);

  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    if (kDebugMode) {
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    }
    OneSignal.initialize(oneSignalAppId);
  }

  const secureStorage = FlutterSecureStorage();
  final localStorageService = LocalStorageService(secureStorage);
  final apiService = ApiService(localStorageService);
  final contentRepository = ContentRepositoryImpl(apiService: apiService);

  final authRepository = AuthRepositoryImpl(
    apiService: apiService,
    localStorageService: localStorageService,
  );
  final experienceRepository = ExperienceRepositoryImpl(apiService: apiService);
  final connectivityService = ConnectivityService();

  runApp(
    MyApp(
      authRepository: authRepository,
      chatRepository: ChatRepositoryImpl(
        apiService: apiService,
        localStorageService: localStorageService,
      ),
      doctorRepository: DoctorRepositoryImpl(apiService: apiService),
      // ✅ FIX: `contentRepository` was already initialized above, so we pass the instance.
      contentRepository: contentRepository,
      appointmentRepository: AppointmentRepositoryImpl(apiService),
      storeRepository: MockStoreRepository(),
      childRepository: ChildRepositoryImpl(apiService: apiService),
      experienceRepository: experienceRepository,
      notificationService: MobileNotificationService(),
      // ✅ FIX: Use the new HomeRepositoryImpl and pass the real contentRepository to it.
      // The duplicate `MockHomeRepository` is removed.
      homeRepository: HomeRepositoryImpl(contentRepository: contentRepository),
      aiRepository: AiRepositoryImpl(apiService: apiService),
      connectivityService: connectivityService,
    ),
  );
}

// No changes needed below this line
class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final ChatRepository chatRepository;
  final DoctorRepository doctorRepository;
  final ContentRepository contentRepository;
  final AppointmentRepository appointmentRepository;
  final StoreRepository storeRepository;
  final ChildRepository childRepository;
  final ExperienceRepository experienceRepository;
  final AppNotificationService notificationService;
  final HomeRepository homeRepository;
  final AiRepository aiRepository;
  final ConnectivityService connectivityService;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.chatRepository,
    required this.doctorRepository,
    required this.contentRepository,
    required this.appointmentRepository,
    required this.storeRepository,
    required this.childRepository,
    required this.experienceRepository,
    required this.notificationService,
    required this.homeRepository,
    required this.aiRepository,
    required this.connectivityService,
  });

  Future<void> _handleOneSignalLogin(
    BuildContext context,
    UserModel user,
  ) async {
    if (user.id == "null" || user.id.isEmpty) {
      debugPrint("OneSignal Error: Invalid user ID. Aborting login.");
      return;
    }

    await Future.delayed(const Duration(seconds: 2));
    if (!context.mounted) return;

    OneSignal.login(user.id);

    OneSignal.User.pushSubscription.addObserver((state) async {
      final String? playerId = state.current.id;

      if (playerId != null && playerId.isNotEmpty) {
        debugPrint(
            "✅ OneSignal Player ID found via observer: $playerId. Sending to server...");
        if (context.mounted) {
          await context.read<AuthRepository>().updatePlayerId(playerId);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: chatRepository),
        RepositoryProvider.value(value: doctorRepository),
        RepositoryProvider.value(value: contentRepository),
        RepositoryProvider.value(value: appointmentRepository),
        RepositoryProvider.value(value: storeRepository),
        RepositoryProvider.value(value: childRepository),
        RepositoryProvider.value(value: experienceRepository),
        RepositoryProvider.value(value: notificationService),
        RepositoryProvider.value(value: homeRepository),
        RepositoryProvider.value(value: aiRepository),
        RepositoryProvider.value(value: connectivityService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>(
            create: (context) =>
                AuthCubit(authRepository: context.read<AuthRepository>())
                  ..checkAuthStatus(),
          ),
          BlocProvider<ChildrenCubit>(
            create: (context) => ChildrenCubit(context.read<ChildRepository>()),
          ),
          BlocProvider<CartCubit>(
            create: (context) =>
                CartCubit(context.read<StoreRepository>())..loadCart(),
          ),
          BlocProvider<ConnectivityCubit>(
            create: (context) =>
                ConnectivityCubit(context.read<ConnectivityService>()),
            lazy: false,
          ),
          BlocProvider<ExperienceCubit>(
            create: (context) =>
                ExperienceCubit(context.read<ExperienceRepository>()),
          ),
          BlocProvider<DoctorsCubit>(
            create: (context) => DoctorsCubit(context.read<DoctorRepository>()),
          ),
          BlocProvider<StoreCubit>(
            create: (context) => StoreCubit(context.read<StoreRepository>()),
          ),
          BlocProvider<MyAppointmentsCubit>(
            create: (context) =>
                MyAppointmentsCubit(context.read<AppointmentRepository>()),
          ),
          BlocProvider<ContentLibraryCubit>(
            create: (context) =>
                ContentLibraryCubit(context.read<ContentRepository>()),
          ),
        ],
        child: BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is Authenticated) {
              context.read<ChildrenCubit>().fetchChildren();
              if (!kIsWeb &&
                  (defaultTargetPlatform == TargetPlatform.android ||
                      defaultTargetPlatform == TargetPlatform.iOS)) {
                _handleOneSignalLogin(context, state.user);
              }
              navigatorKey.currentState?.pushNamedAndRemoveUntil(
                AppRoutes.main,
                (route) => false,
              );
            } else if (state is Unauthenticated) {
              if (!kIsWeb &&
                  (defaultTargetPlatform == TargetPlatform.android ||
                      defaultTargetPlatform == TargetPlatform.iOS)) {
                OneSignal.logout();
              }
              navigatorKey.currentState?.pushNamedAndRemoveUntil(
                AppRoutes.login,
                (route) => false,
              );
            }
          },
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              return MaterialApp(
                navigatorKey: navigatorKey,
                title: 'Muhjaa',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                onGenerateRoute: AppRouter.onGenerateRoute,
                initialRoute: AppRoutes.welcomeLogo,
                builder: (context, child) {
                  return ConnectivityBanner(
                    child: child ?? const SizedBox.shrink(),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
