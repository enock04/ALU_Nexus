import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../domain/opportunities/opportunity.dart';
import 'category_icon.dart';

/// A tappable category icon with a selection ring, used to browse/filter
/// opportunities by category. Shared between Home's quick-browse row and
/// the Opportunities tab's filter row so both look identical.
class CategoryFilterButton extends StatelessWidget {
  const CategoryFilterButton({super.key, required this.category, required this.selected, required this.onTap});

  final OpportunityCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            decoration: selected
                ? BoxDecoration(
                    border: Border.all(color: AppColors.gradientStart, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  )
                : null,
            padding: const EdgeInsets.all(2),
            child: CategoryIcon(category: category, size: 44),
          ),
          const SizedBox(height: 4),
          Text(category.value, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
