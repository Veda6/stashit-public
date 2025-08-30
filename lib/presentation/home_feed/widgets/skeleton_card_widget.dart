import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class SkeletonCardWidget extends StatefulWidget {
  const SkeletonCardWidget({Key? key}) : super(key: key);

  @override
  State<SkeletonCardWidget> createState() => _SkeletonCardWidgetState();
}

class _SkeletonCardWidgetState extends State<SkeletonCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image skeleton
              Container(
                width: double.infinity,
                height: 20.h,
                decoration: BoxDecoration(
                  color: AppTheme.getBorderColor(true)
                      .withValues(alpha: _animation.value),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(12)),
                ),
              ),

              Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category badge skeleton
                    Container(
                      width: 20.w,
                      height: 3.h,
                      decoration: BoxDecoration(
                        color: AppTheme.getBorderColor(true)
                            .withValues(alpha: _animation.value),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    SizedBox(height: 1.h),

                    // Title skeleton
                    Container(
                      width: 80.w,
                      height: 2.5.h,
                      decoration: BoxDecoration(
                        color: AppTheme.getBorderColor(true)
                            .withValues(alpha: _animation.value),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(height: 0.5.h),

                    // Description skeleton
                    Container(
                      width: 60.w,
                      height: 2.h,
                      decoration: BoxDecoration(
                        color: AppTheme.getBorderColor(true)
                            .withValues(alpha: _animation.value),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(height: 1.h),

                    // Metadata skeleton
                    Row(
                      children: [
                        Container(
                          width: 15.w,
                          height: 2.h,
                          decoration: BoxDecoration(
                            color: AppTheme.getBorderColor(true)
                                .withValues(alpha: _animation.value),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Container(
                          width: 12.w,
                          height: 2.h,
                          decoration: BoxDecoration(
                            color: AppTheme.getBorderColor(true)
                                .withValues(alpha: _animation.value),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),

                    // Footer skeleton
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 25.w,
                          height: 2.h,
                          decoration: BoxDecoration(
                            color: AppTheme.getBorderColor(true)
                                .withValues(alpha: _animation.value),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6.w,
                              height: 6.w,
                              decoration: BoxDecoration(
                                color: AppTheme.getBorderColor(true)
                                    .withValues(alpha: _animation.value),
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Container(
                              width: 6.w,
                              height: 6.w,
                              decoration: BoxDecoration(
                                color: AppTheme.getBorderColor(true)
                                    .withValues(alpha: _animation.value),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
