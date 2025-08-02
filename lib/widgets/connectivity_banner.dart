// lib/widgets/connectivity_banner.dart

import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/connectivity/connectivity_cubit.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/main.dart'; // Import main.dart to access the key

class ConnectivityBanner extends StatefulWidget {
  final Widget child;
  const ConnectivityBanner({super.key, required this.child});

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  Flushbar? _flushbar;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectivityCubit, ConnectivityState>(
      listener: (context, state) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          if (state.isOnline) {
            _flushbar?.dismiss();
            _flushbar = null;
          } else {
            if (_flushbar == null) {
              // ✅ THE FIX: Use the public navigatorKey
              final navigatorContext = navigatorKey.currentContext;
              if (navigatorContext == null) return;

              _flushbar = Flushbar(
                messageText: const Text(
                  "أنت غير متصل بالإنترنت",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: AppColors.darkGreyText,
                duration: null,
                isDismissible: false,
                flushbarPosition: FlushbarPosition.TOP,
                icon: const Icon(
                  Icons.wifi_off_rounded,
                  color: Colors.white,
                ),
              )..show(navigatorContext);
            }
          }
        });
      },
      child: widget.child,
    );
  }
}
