import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/indian_meal_result.dart';
import '../services/food_log_service.dart';
import '../services/roboflow_nutrition_service.dart';

part 'roboflow_meal_analyzer_history.dart';
part 'roboflow_meal_analyzer_inputs.dart';
part 'roboflow_meal_analyzer_results.dart';

class RoboflowMealAnalyzerWidget extends StatefulWidget {
  const RoboflowMealAnalyzerWidget({super.key, this.onMealLogged});

  final VoidCallback? onMealLogged;

  @override
  State<RoboflowMealAnalyzerWidget> createState() =>
      _RoboflowMealAnalyzerWidgetState();
}

class _RoboflowMealAnalyzerWidgetState
    extends State<RoboflowMealAnalyzerWidget> {
  XFile? _selectedXFile;
  Uint8List? _imageBytes;
  bool _isLoading = false;
  bool _isSaving = false;
  IndianMealResult? _nutritionResult;
  String? _errorMessage;

  final ImagePicker _picker = ImagePicker();
  final TextEditingController _textFoodController = TextEditingController();
  final TextEditingController _textGramController = TextEditingController();

  @override
  void dispose() {
    _textFoodController.dispose();
    _textGramController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1280,
      );
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _selectedXFile = pickedFile;
          _imageBytes = bytes;
          _nutritionResult = null;
          _errorMessage = null;
        });
        await _analyzeMeal();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to select image: $e';
      });
    }
  }

  Future<void> _analyzeMeal() async {
    if (_selectedXFile == null || _imageBytes == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final filename = _selectedXFile!.name.isNotEmpty
        ? _selectedXFile!.name
        : 'meal.jpg';
    final result = await RoboflowNutritionService.instance.analyzeMealBytes(
      _imageBytes!,
      filename: filename,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.success && result.isFood) {
        _nutritionResult = result;
        _errorMessage = null;
      } else {
        _nutritionResult = null;
        _errorMessage =
            result.error ??
            'No food detected in this image. Please take or upload a clear photo of your meal.';
      }
    });
  }

  Future<void> _analyzeMealFromText() async {
    final foodText = _textFoodController.text.trim();
    if (foodText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter what food items you ate!'),
          backgroundColor: const Color(0xFFD32F2F),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    final grams = double.tryParse(_textGramController.text.trim());

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _selectedXFile = null;
      _imageBytes = null;
    });

    final result = await RoboflowNutritionService.instance.analyzeMealText(
      foodText,
      portionGrams: grams,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.success && result.isFood) {
        _nutritionResult = result;
        _errorMessage = null;
      } else {
        _nutritionResult = null;
        _errorMessage =
            result.error ??
            'No food detected in this image. Please take or upload a clear photo of your meal.';
      }
    });
  }

  Future<void> _logMealToFoodLog() async {
    if (_nutritionResult == null || !_nutritionResult!.success) return;

    setState(() {
      _isSaving = true;
    });

    final totals = _nutritionResult!.totals;
    final itemNames = _nutritionResult!.items.map((i) => i.name).join(', ');
    final title = itemNames.isNotEmpty ? itemNames : 'Scanned Meal';
    final itemsSummaryStr = _nutritionResult!.items
        .map(
          (i) =>
              'â€¢ ${i.name} (${i.portionGrams.toInt()}g, ${i.caloriesKcal.toInt()} kcal)',
        )
        .join('\n');
    final double totalPortion = _nutritionResult!.items.fold(
      0.0,
      (sum, i) => sum + i.portionGrams,
    );

    await FoodLogService.instance.addEntry(
      name: title,
      calories: totals.totalCaloriesKcal > 0 ? totals.totalCaloriesKcal : null,
      proteinG: totals.totalProteinG > 0 ? totals.totalProteinG : null,
      carbsG: totals.totalCarbsG > 0 ? totals.totalCarbsG : null,
      fatG: totals.totalFatG > 0 ? totals.totalFatG : null,
      portionGrams: totalPortion > 0 ? totalPortion : null,
      itemsSummary: itemsSummaryStr.isNotEmpty ? itemsSummaryStr : null,
      photoPath: _selectedXFile?.path,
      imageBytes: _imageBytes,
    );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
      _selectedXFile = null;
      _imageBytes = null;
      _nutritionResult = null;
      _errorMessage = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved "$title" (${totals.totalCaloriesKcal.toInt()} kcal) to History!',
        ),
        backgroundColor: const Color(0xFFFF7A59),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );

    widget.onMealLogged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Photo Preview Box
          Container(
            constraints: const BoxConstraints(minHeight: 230),
            height: _imageBytes != null ? 250 : null,
            padding: _imageBytes == null
                ? const EdgeInsets.symmetric(vertical: 22)
                : EdgeInsets.zero,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 22,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: _imageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF0E6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lunch_dining_rounded,
                          size: 44,
                          color: Color(0xFFFF7A59),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Scan Meal Image',
                        style: TextStyle(
                          color: Color(0xFF111111),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          'Snap or upload a photo of your meal to calculate calories & macros',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF6F6A64),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),

          // Action Buttons: Camera & Gallery
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded, size: 20),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Camera'),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 8,
                    ),
                    backgroundColor: const Color(0xFFFF7A59),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded, size: 20),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Gallery'),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 8,
                    ),
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF111111),
                    elevation: 0,
                    side: const BorderSide(color: Color(0xFFE5DFD7), width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          ..._buildTextEntryAndStatusSection(),
          ..._buildLoggedMealsHistorySection(),
        ],
      ),
    );
  }
}
