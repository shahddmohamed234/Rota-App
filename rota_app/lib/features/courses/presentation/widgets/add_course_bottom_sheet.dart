import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/repositories/courses_repository.dart';

class AddCourseBottomSheet extends StatefulWidget {
  const AddCourseBottomSheet({super.key});

  @override
  State<AddCourseBottomSheet> createState() => _AddCourseBottomSheetState();
}

class _AddCourseBottomSheetState extends State<AddCourseBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _instructorController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();

  int _selectedSemester = 5;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _codeController.dispose();
    _titleController.dispose();
    _instructorController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final Either<Failure, CourseEntity> result =
        await sl<CoursesRepository>().addCourse(
          code: _codeController.text,
          title: _titleController.text,
          department: _departmentController.text,
          instructorName: _instructorController.text,
          semester: _selectedSemester,
        );

    if (!mounted) return;

    result.fold(
      (Failure failure) {
        setState(() {
          _isSaving = false;
          _errorMessage = failure.message;
        });
      },
      (CourseEntity createdCourse) {
        Navigator.of(context).pop(createdCourse);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.pageHorizontalPadding,
              12,
              AppDimensions.pageHorizontalPadding,
              20,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.dividerBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add New Course',
                              style: textTheme.titleLarge?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Create a custom course and instructor locally',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    validator: (String? v) =>
                        _validateRequired(v, 'Course code'),
                    decoration: const InputDecoration(
                      labelText: 'Course Code (e.g., COMP308)',
                      prefixIcon: Icon(Icons.tag_rounded, size: 19),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.words,
                    validator: (String? v) =>
                        _validateRequired(v, 'Course title'),
                    decoration: const InputDecoration(
                      labelText: 'Course Title',
                      prefixIcon: Icon(Icons.menu_book_outlined, size: 19),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _instructorController,
                    textCapitalization: TextCapitalization.words,
                    validator: (String? v) =>
                        _validateRequired(v, 'Instructor name'),
                    decoration: const InputDecoration(
                      labelText: 'Instructor Name (e.g., Dr. Ayse Yilmaz)',
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _departmentController,
                    textCapitalization: TextCapitalization.words,
                    validator: (String? v) =>
                        _validateRequired(v, 'Department'),
                    decoration: const InputDecoration(
                      labelText: 'Department (e.g., Software Engineering)',
                      prefixIcon: Icon(Icons.school_outlined, size: 19),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _selectedSemester,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Semester',
                      labelStyle: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      prefixIcon: Icon(
                        Icons.calendar_today_outlined,
                        size: 19,
                      ),
                    ),
                    items: [
                      for (int i = 1; i <= 8; i++)
                        DropdownMenuItem<int>(
                          value: i,
                          child: Text('Semester $i'),
                        ),
                    ],
                    onChanged: _isSaving
                        ? null
                        : (int? value) {
                            if (value != null) {
                              setState(() => _selectedSemester = value);
                            }
                          },
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.errorSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.errorRed.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Color(0xFF991B1B),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  RotaPrimaryButton(
                    label: 'Save & Select Course',
                    icon: Icons.check_rounded,
                    isLoading: _isSaving,
                    onPressed: _isSaving ? null : _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}