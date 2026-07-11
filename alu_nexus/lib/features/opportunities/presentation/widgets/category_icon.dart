import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../domain/opportunities/opportunity.dart';

/// Colored icon tile for an [OpportunityCategory], matching the category
/// icons in the reference mockups (docs/ALU_Nexus_UI_Mockups.html) — used
/// wherever a posting is listed so students can scan by category at a glance.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.category, this.size = 40});

  final OpportunityCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (bg, fg, icon) = switch (category) {
      OpportunityCategory.design => (colors.categoryDesignBg, colors.categoryDesignIcon, Icons.palette_outlined),
      OpportunityCategory.engineering => (colors.categoryEngineeringBg, colors.categoryEngineeringIcon, Icons.code),
      OpportunityCategory.marketing => (
          colors.categoryMarketingBg,
          colors.categoryMarketingIcon,
          Icons.campaign_outlined,
        ),
      OpportunityCategory.data => (colors.categoryDataBg, colors.categoryDataIcon, Icons.bar_chart_outlined),
      OpportunityCategory.other => (colors.categoryOtherBg, colors.categoryOtherIcon, Icons.more_horiz),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.28)),
      child: Icon(icon, color: fg, size: size * 0.5),
    );
  }
}
