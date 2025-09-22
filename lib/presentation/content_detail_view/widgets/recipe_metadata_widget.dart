import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../theme/app_theme.dart';

class RecipeMetadataWidget extends StatelessWidget {
  final List<Map<String, dynamic>> ingredients;
  final List<Map<String, dynamic>> instructions;

  const RecipeMetadataWidget({
    super.key,
    required this.ingredients,
    required this.instructions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.lightTheme;
    if (ingredients.isEmpty && instructions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withAlpha(51),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ingredients.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.shopping_basket, color: theme.colorScheme.primary, size: 22),
                SizedBox(width: 2.w),
                Text(
                  'Ingredients',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            ...ingredients.map((ingredient) => Padding(
                  padding: EdgeInsets.only(bottom: 1.2.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.circle, size: 8, color: theme.colorScheme.primary),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          [
                            ingredient['item'],
                            if ((ingredient['quantity'] ?? '').toString().isNotEmpty) '(${ingredient['quantity']})',
                            if ((ingredient['notes'] ?? '').toString().isNotEmpty) '- ${ingredient['notes']}',
                          ].where((e) => e != null && e.toString().isNotEmpty).join(' '),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )),
            SizedBox(height: 2.h),
          ],
          if (instructions.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.list_alt, color: theme.colorScheme.primary, size: 22),
                SizedBox(width: 2.w),
                Text(
                  'Instructions',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            ...List.generate(instructions.length, (index) {
              final step = instructions[index];
              final stepNumber = index + 1;
              final time = step['time'];
              return Padding(
                padding: EdgeInsets.only(bottom: 1.2.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Removed the Icon here
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                          children: [
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Container(
                                width: 23, // Adjust size as needed
                                height: 23,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withOpacity(0.1),
                                  shape: BoxShape.rectangle,
                                  border: Border.all(color: theme.colorScheme.primary, width: 2),
                                ),
                                alignment: Alignment.center,
                                margin: const EdgeInsets.only(right: 8), // Space after the circle
                                child: Text(
                                  '$stepNumber',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                            TextSpan(text: step['step'] ?? ''),
                            if (time != null && time.toString().isNotEmpty)
                              TextSpan(
                                text: ' (${time.toString()})',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  fontSize: 16,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
