import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/add_baby/add_baby_cubit.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/custom_text_form_field.dart';

class BabyStepPhysicalInfo extends StatefulWidget {
  final GlobalKey<FormState> formKey;

  const BabyStepPhysicalInfo({super.key, required this.formKey});

  @override
  State<BabyStepPhysicalInfo> createState() => _BabyStepPhysicalInfoState();
}

class _BabyStepPhysicalInfoState extends State<BabyStepPhysicalInfo> {
  late TextEditingController _weightController;
  late TextEditingController _lengthController;

  // List of blood types for the dropdown
  final List<String> _bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  @override
  void initState() {
    super.initState();
    final state = context.read<AddBabyCubit>().state;
    // 🌟 FIX: Use weightKg and heightCm
    _weightController = TextEditingController(
      text: state.babyInfo.weightKg?.toString() ?? '',
    );
    _lengthController = TextEditingController(
      text: state.babyInfo.heightCm?.toString() ?? '',
    );

    _weightController.addListener(() {
      context.read<AddBabyCubit>().updateWeight(_weightController.text);
    });
    _lengthController.addListener(() {
      context.read<AddBabyCubit>().updateLength(_lengthController.text);
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    _lengthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AddBabyCubit>().state;
    final cubit = context.read<AddBabyCubit>();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Form(
          key: widget.formKey,
          autovalidateMode: state.autovalidateMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: MediaQuery.of(context).size.height * 0.42,
                margin: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(child: Image.asset("assets/images/AddBaby.png")),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            "الوزن (كغم)",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        CustomTextFormField(
                          controller: _weightController,
                          hintText: "ادخلي وزن طفلك",
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'مطلوب';
                            if (double.tryParse(value) == null)
                              return 'رقم غير صالح';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            "الطول (سم)",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        CustomTextFormField(
                          controller: _lengthController,
                          hintText: "ادخلي طول طفلك",
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'مطلوب';
                            if (double.tryParse(value) == null)
                              return 'رقم غير صالح';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    "فصيلة الدم",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              // 🌟 UX IMPROVEMENT: Replaced TextField with Dropdown
              DropdownButtonFormField<String>(
                value: state.babyInfo.bloodType,
                hint: const Text('اختاري فصيلة الدم'),
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.lightGrey50,
                      width: 1.0,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.lightGrey50,
                      width: 1.0,
                    ),
                  ),
                ),
                items: _bloodTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    cubit.updateBloodType(newValue);
                  }
                },
                // Blood type is optional, so no validator needed
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
