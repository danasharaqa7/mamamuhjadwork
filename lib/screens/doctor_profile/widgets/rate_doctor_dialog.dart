// lib/screens/doctor_profile/widgets/rate_doctor_dialog.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:muhjaaa/cubits/doctor_profile/doctor_profile_cubit.dart';
import 'package:muhjaaa/cubits/doctor_profile/doctor_profile_state.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/custom_text_form_field.dart';

class RateDoctorDialog extends StatefulWidget {
  final String doctorId;
  const RateDoctorDialog({super.key, required this.doctorId});

  @override
  State<RateDoctorDialog> createState() => _RateDoctorDialogState();
}

class _RateDoctorDialogState extends State<RateDoctorDialog> {
  double _rating = 3.0;
  final _commentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitRating() {
    if (_formKey.currentState!.validate()) {
      context.read<DoctorProfileCubit>().submitRating(
        doctorId: widget.doctorId,
        rating: _rating,
        comment: _commentController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DoctorProfileCubit, DoctorProfileState>(
      listener: (context, state) {
        if (state is DoctorProfileRatingSuccess) {
          Navigator.of(context).pop(); // Close dialog on success
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('شكراً لك، تم إرسال تقييمك بنجاح!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        // You can also listen for failure state to show an error inside the dialog
      },
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('تقييم الطبيب', textAlign: TextAlign.center),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RatingBar.builder(
                  initialRating: _rating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) =>
                      const Icon(Icons.star, color: Colors.amber),
                  onRatingUpdate: (rating) {
                    setState(() {
                      _rating = rating;
                    });
                  },
                ),
                const SizedBox(height: 24),
                CustomTextFormField(
                  controller: _commentController,
                  hintText: 'اكتب تعليقك هنا (اختياري)...',
                  maxLines: 4,
                  // The comment is optional, so no validator needed unless required
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: _submitRating,
            child: const Text('إرسال التقييم'),
          ),
        ],
      ),
    );
  }
}
