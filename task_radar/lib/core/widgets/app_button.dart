import 'package:flutter/material.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/theme/app_colors.dart';
import 'package:task_radar/core/widgets/spinning_dots_loading.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool expand;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.buttonPrimary,
        minimumSize: expand
            ? const Size(double.infinity, AppSizes.buttonHeight)
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusExtraLarge),
        ),
      ),
      child: isLoading ? const SpinningDotsLoading(size: 20) : Text(text),
    );
  }
}
