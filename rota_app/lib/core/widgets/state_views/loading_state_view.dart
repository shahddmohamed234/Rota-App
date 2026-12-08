import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';

class LoadingStateView extends StatelessWidget {
  const LoadingStateView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final description = message;
    final announcement = description?.trim() ?? '';

    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(AppDimensions.spaceLG),
        child: Semantics(
          liveRegion: true,
          label: announcement.isEmpty ? 'Loading' : announcement,
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.accentSkySurface,
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                  border: Border.all(color: const Color(0xFFBAE6FD)),
                ),
                alignment: Alignment.center,
                child: const SizedBox.square(
                  dimension: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.8,
                    strokeCap: StrokeCap.round,
                    color: AppColors.accentSky,
                  ),
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: AppDimensions.spaceMD),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}