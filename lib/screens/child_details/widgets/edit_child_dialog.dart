import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:muhjaaa/cubits/child_details/child_details_cubit.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/custom_text_form_field.dart';

class EditChildDialog extends StatefulWidget {
  final BabyInfoModel childInfo;

  const EditChildDialog({super.key, required this.childInfo});

  @override
  State<EditChildDialog> createState() => _EditChildDialogState();
}

class _EditChildDialogState extends State<EditChildDialog> {
  late final GlobalKey<FormState> _formKey;
  late final TextEditingController _nameController;
  late final TextEditingController _weightController;
  late final TextEditingController _heightController;
  late BabyInfoModel _updatedInfo;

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
    _formKey = GlobalKey<FormState>();
    _updatedInfo = widget.childInfo; // Start with the initial info
    _nameController = TextEditingController(text: _updatedInfo.name);
    _weightController = TextEditingController(
      text: _updatedInfo.weightKg?.toString() ?? '',
    );
    _heightController = TextEditingController(
      text: _updatedInfo.heightCm?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save(); // Trigger onSaved for all fields
      // Update the model with the latest text controller values
      _updatedInfo = _updatedInfo.copyWith(
        name: _nameController.text,
        weightKg: double.tryParse(_weightController.text),
        heightCm: double.tryParse(_heightController.text),
      );
      // Call the cubit to save the data
      context.read<ChildDetailsCubit>().saveChildDetails(_updatedInfo);
      Navigator.of(context).pop(); // Close the dialog
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('تعديل معلومات الطفل', textAlign: TextAlign.center),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextFormField(
                controller: _nameController,
                labelText: 'الاسم',
                validator: (v) => v!.isEmpty ? 'الاسم مطلوب' : null,
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: _weightController,
                labelText: 'الوزن (كغم)',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: _heightController,
                labelText: 'الطول (سم)',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _updatedInfo.bloodType,
                hint: const Text('فصيلة الدم'),
                items: _bloodTypes
                    .map(
                      (type) =>
                          DropdownMenuItem(value: type, child: Text(type)),
                    )
                    .toList(),
                onChanged: (value) => setState(
                  () => _updatedInfo = _updatedInfo.copyWith(bloodType: value),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(
                  _updatedInfo.birthDate != null
                      ? DateFormat('yyyy-MM-dd').format(_updatedInfo.birthDate!)
                      : 'اختر تاريخ الميلاد',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _updatedInfo.birthDate ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(
                      () =>
                          _updatedInfo = _updatedInfo.copyWith(birthDate: date),
                    );
                  }
                },
              ),
              SwitchListTile(
                title: const Text('حالة صحية خاصة؟'),
                value: _updatedInfo.hasSpecialCondition,
                onChanged: (val) => setState(
                  () => _updatedInfo = _updatedInfo.copyWith(
                    hasSpecialCondition: val,
                  ),
                ),
                activeColor: AppColors.primaryRed,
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
        ElevatedButton(onPressed: _onSave, child: const Text('حفظ')),
      ],
    );
  }
}
