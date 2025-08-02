// lib/screens/main/main_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:muhjaaa/cubits/main_screen/main_screen_cubit.dart';
import 'package:muhjaaa/cubits/main_screen/main_screen_state.dart';
import 'package:muhjaaa/screens/content_library/content_library_screen.dart';
import 'package:muhjaaa/screens/doctor_list/doctor_list_screen.dart';
import 'package:muhjaaa/screens/home/home_screen.dart';
import 'package:muhjaaa/screens/mothers_experiences/mothers_experiences_screen.dart';
import 'package:muhjaaa/screens/my_appointments/my_appointments_screen.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';
import 'package:muhjaaa/widgets/expanding_floating_action_button.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ This is now clean and only provides the cubit for this screen's own state.
    return BlocProvider(
      create: (context) => MainScreenCubit(),
      child: const _MainScreenView(),
    );
  }
}

class _MainScreenView extends StatefulWidget {
  const _MainScreenView();

  @override
  State<_MainScreenView> createState() => _MainScreenViewState();
}

class _MainScreenViewState extends State<_MainScreenView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    final initialIndex = context.read<MainScreenCubit>().state.tabIndex;
    _pageController = PageController(initialPage: initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  static const List<Widget> _screens = [
    DoctorListScreen(),
    MothersExperiencesScreen(),
    HomeScreenProvider(),
    MyAppointmentsScreen(),
    ContentLibraryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MainScreenCubit, MainScreenState>(
      listener: (context, state) {
        if (_pageController.hasClients &&
            _pageController.page?.round() != state.tabIndex) {
          _pageController.animateToPage(
            state.tabIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          drawer: const AppDrawer(),
          body: Stack(
            children: [
              PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  context.read<MainScreenCubit>().changeTab(index);
                },
                children: _screens,
              ),
              const ExpandingFloatingActionButton(),
            ],
          ),
          bottomNavigationBar: _CustomBottomNavBar(
            selectedIndex: state.tabIndex,
            onItemTapped: (index) =>
                context.read<MainScreenCubit>().changeTab(index),
          ),
        );
      },
    );
  }
}

class _CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const _CustomBottomNavBar({
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70 + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom,
        left: 16,
        right: 16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(iconAsset: 'assets/icons/doctors.svg', index: 0),
          _buildNavItem(iconAsset: 'assets/icons/experience.svg', index: 1),
          _buildNavItem(iconAsset: 'assets/icons/home.svg', index: 2),
          _buildNavItem(
            iconAsset: 'assets/icons/book-appointment.svg',
            index: 3,
          ),
          _buildNavItem(iconAsset: 'assets/icons/library.svg', index: 4),
        ],
      ),
    );
  }

  Widget _buildNavItem({required String iconAsset, required int index}) {
    final bool isSelected = selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onItemTapped(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                isSelected ? AppColors.primaryRed : Colors.grey[600]!,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2,
              width: 20,
              color: isSelected ? AppColors.primaryRed : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}
