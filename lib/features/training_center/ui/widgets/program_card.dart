import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';

import '../../data/models/training_program_model.dart';

class ProgramCard extends StatelessWidget {
  final TrainingProgramModel program;
  final VoidCallback? onTap;

  const ProgramCard({
    super.key,
    required this.program,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160.w,
        decoration: BoxDecoration(
          color: c.glassFill,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: c.glassBorder),
          boxShadow: AppShadows.glass(c),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              child: program.imageUrl != null
                  ? Image.network(
                      program.imageUrl!,
                      height: 80.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 80.h,
                        color: c.primarySoft,
                        child: Icon(
                          Icons.menu_book_rounded,
                          size: 32.sp,
                          color: c.primary,
                        ),
                      ),
                    )
                  : Container(
                      height: 80.h,
                      color: c.primarySoft,
                      child: Icon(
                        Icons.menu_book_rounded,
                        size: 32.sp,
                        color: c.primary,
                      ),
                    ),
            ),
            Padding(
              padding: EdgeInsets.all(10.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program.title,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  if (program.description != null)
                    Text(
                      program.description!,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 11.sp,
                        color: c.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  SizedBox(height: 6.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        program.price != null && program.price! > 0
                            ? '${program.price!.toStringAsFixed(0)} ريال'
                            : 'مجاني',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w800,
                          color: c.primary,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 13.sp,
                            color: c.warning,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            program.rating?.toStringAsFixed(1) ?? '0.0',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 11.sp,
                              color: c.textSecondary,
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
      ),
    );
  }
}
