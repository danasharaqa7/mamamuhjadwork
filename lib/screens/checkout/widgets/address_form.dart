import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/custom_text_form_field.dart';

class AddressForm extends StatefulWidget {
  const AddressForm({super.key});

  @override
  State<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<AddressForm> {
  String? _selectedCity;
  String? _selectedArea;

  // Mock data for dropdowns
  final List<String> _cities = ['نابلس', 'رام الله', 'الخليل', 'جنين'];
  final List<String> _areas = [
    'رفيديا',
    'المخفية',
    'البلدة القديمة',
    'شارع الجامعة',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "عنوان التوصيل",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // City Dropdown
        DropdownButtonFormField<String>(
          value: _selectedCity,
          hint: const Text('المدينة'),
          isExpanded: true,
          decoration: _dropdownDecoration(),
          items: _cities.map((String city) {
            return DropdownMenuItem<String>(value: city, child: Text(city));
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _selectedCity = newValue;
            });
          },
        ),
        const SizedBox(height: 16),

        // Area Dropdown
        DropdownButtonFormField<String>(
          value: _selectedArea,
          hint: const Text('المنطقة'),
          isExpanded: true,
          decoration: _dropdownDecoration(),
          items: _areas.map((String area) {
            return DropdownMenuItem<String>(value: area, child: Text(area));
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _selectedArea = newValue;
            });
          },
        ),
        const SizedBox(height: 16),

        // Street Field
        CustomTextFormField(
          controller: TextEditingController(
            text: 'شارع 15',
          ), // Mock initial value
          labelText: 'الشارع',
        ),
        const SizedBox(height: 16),

        // Phone Number Field
        CustomTextFormField(
          controller: TextEditingController(
            text: '0599770000',
          ), // Mock initial value
          labelText: 'رقم الهاتف',
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.cardBorder, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.cardBorder, width: 1.5),
      ),
    );
  }
}
