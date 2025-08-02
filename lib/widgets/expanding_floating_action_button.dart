// lib/widgets/expanding_floating_action_button.dart

import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/children/children_cubit.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ExpandingFloatingActionButton extends StatefulWidget {
  const ExpandingFloatingActionButton({super.key});

  @override
  State<ExpandingFloatingActionButton> createState() =>
      _ExpandingFloatingActionButtonState();
}

class _ExpandingFloatingActionButtonState
    extends State<ExpandingFloatingActionButton> with TickerProviderStateMixin {
  // Controller for the expanding menu
  late AnimationController _expandAnimationController;
  late Animation<double> _degree;
  late Animation<double> _translation;
  late Animation<double> _opacity;

  // ✅ --- LOGIC FROM YOUR OLD FILE RE-INTEGRATED HERE --- ✅
  // This controller handles the smooth snapping animation.
  late AnimationController _snapAnimationController;
  late Animation<Offset> _snapAnimation;

  // This holds the current position of the button on the screen.
  Offset _position = const Offset(0, 0);
  final double _buttonSize = 56.0;

  @override
  void initState() {
    super.initState();

    // --- Setup for the expanding menu animation ---
    _expandAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    final expandCurve = CurvedAnimation(
      parent: _expandAnimationController,
      curve: Curves.easeOut,
    );
    _degree = Tween<double>(begin: 0, end: 45).animate(expandCurve);
    _translation = Tween<double>(begin: 0.0, end: 1.0).animate(expandCurve);
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(expandCurve);

    // --- Setup for the snapping movement animation ---
    _snapAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500), // Slower, smoother duration
    );

    // The listener updates the position on every tick of the animation.
    _snapAnimationController.addListener(() {
      setState(() {
        _position = _snapAnimation.value;
      });
    });

    // Set the initial position after the first frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setInitialPosition();
    });
  }

  void _setInitialPosition() {
    if (!mounted) return;
    final size = MediaQuery.of(context).size;
    final safePadding = MediaQuery.of(context).padding;
    setState(() {
      _position = Offset(
        size.width - _buttonSize - 20,
        size.height - _buttonSize - safePadding.bottom - 110,
      );
    });
  }

  @override
  void dispose() {
    _expandAnimationController.dispose();
    _snapAnimationController.dispose();
    super.dispose();
  }

  // This function finds the nearest corner and starts the custom animation.
  void _snapToNearestCorner() {
    if (!mounted) return;
    final size = MediaQuery.of(context).size;
    final safePadding = MediaQuery.of(context).padding;

    final corners = [
      Offset(20, safePadding.top + 20), // Top-Left
      Offset(size.width - _buttonSize - 20, safePadding.top + 20), // Top-Right
      Offset(20,
          size.height - _buttonSize - safePadding.bottom - 120), // Bottom-Left
      Offset(size.width - _buttonSize - 20,
          size.height - _buttonSize - safePadding.bottom - 120), // Bottom-Right
    ];

    Offset nearestCorner = corners.first;
    double minDistance = (corners.first - _position).distance;

    for (final corner in corners.skip(1)) {
      final distance = (corner - _position).distance;
      if (distance < minDistance) {
        minDistance = distance;
        nearestCorner = corner;
      }
    }

    // Setup the animation to go from the current position to the target corner.
    _snapAnimation =
        Tween<Offset>(begin: _position, end: nearestCorner).animate(
      CurvedAnimation(
        parent: _snapAnimationController,
        curve: Curves.easeInOut, // A nice smooth curve
      ),
    );

    // Reset and start the animation.
    _snapAnimationController.reset();
    _snapAnimationController.forward();
  }

  void _toggleMenu() {
    if (_expandAnimationController.isCompleted) {
      _expandAnimationController.reverse();
    } else {
      _expandAnimationController.forward();
    }
  }

  Widget _buildChildButton({
    required IconData icon,
    required VoidCallback onTap,
    required double distance,
    required String heroTag,
  }) {
    return Transform.translate(
      offset: Offset(0.0, -distance * _translation.value),
      child: Opacity(
        opacity: _opacity.value,
        child: FloatingActionButton(
          onPressed: () {
            onTap();
            _toggleMenu();
          },
          heroTag: heroTag,
          mini: true,
          backgroundColor: AppColors.primaryRed,
          shape: const CircleBorder(),
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        // We use GestureDetector instead of Draggable for more direct control.
        onPanUpdate: (details) {
          setState(() {
            _position += details.delta;
          });
        },
        onPanEnd: (details) {
          _snapToNearestCorner();
        },
        child: AnimatedBuilder(
          animation: _expandAnimationController,
          builder: (context, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!_expandAnimationController.isDismissed)
                  _buildChildButton(
                    icon: Icons.shopping_cart_outlined,
                    distance: 60.0,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.cart),
                    heroTag: 'fab_cart',
                  ),
                if (!_expandAnimationController.isDismissed)
                  const SizedBox(height: 12),
                if (!_expandAnimationController.isDismissed)
                  _buildChildButton(
                    icon: Icons.calendar_month_outlined,
                    distance: 120.0,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.appointments),
                    heroTag: 'fab_appointments',
                  ),
                if (!_expandAnimationController.isDismissed)
                  const SizedBox(height: 12),
                if (!_expandAnimationController.isDismissed)
                  _buildChildButton(
                    icon: Icons.child_care,
                    distance: 180.0,
                    onTap: () async {
                      final result = await Navigator.pushNamed(
                        context,
                        AppRoutes.addBaby,
                      );
                      if (result == true && context.mounted) {
                        context.read<ChildrenCubit>().fetchChildren();
                      }
                    },
                    heroTag: 'fab_add_baby',
                  ),
                if (!_expandAnimationController.isDismissed)
                  const SizedBox(height: 12),
                // The main button that the user interacts with
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.aiSessionList);
                  },
                  onLongPress: _toggleMenu,
                  child: Transform.rotate(
                    angle: -_degree.value * (math.pi / 180),
                    child: const FloatingActionButton(
                      heroTag: 'fab_main_ai',
                      onPressed:
                          null, // Let the parent GestureDetectors handle taps
                      backgroundColor: AppColors.primaryRed,
                      shape: CircleBorder(),
                      child: Padding(
                        padding: EdgeInsets.all(2.0),
                        child: CircleAvatar(
                          radius: 25,
                          backgroundImage:
                              AssetImage('assets/images/ai_avatar.png'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
