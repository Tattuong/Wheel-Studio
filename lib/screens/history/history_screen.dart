import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/wheel_tool.dart';
import '../../providers/shop_provider.dart';
import '../../providers/tools_provider.dart';
import '../../widgets/page_background.dart';
import '../../widgets/tool_panel.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tools = context.watch<ToolsProvider>();
    final shop = context.watch<ShopProvider>();
    final history = tools.history;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('MMM d, HH:mm');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(title: Text(AppStrings.t(context, 'navHistory'))),
      body: PageBackgroundHeader(
        height: 120,
        child: history.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.history_outlined, size: 56, color: AppColors.onSurfaceVariant.withValues(alpha: 0.4)),
                    const SizedBox(height: 12),
                    Text(AppStrings.t(context, 'historyEmpty'), style: const TextStyle(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  if (shop.hasProStats) ...[
                    ToolPanel(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t(context, 'proStatsTitle'),
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: WheelToolType.values.map((tool) {
                              final count = tools.usageStats[tool] ?? 0;
                              return Chip(
                                avatar: Icon(tool.icon, size: 16, color: tool.accentColor),
                                label: Text(
                                  '${AppStrings.t(context, tool.titleKey)}: ${AppStrings.t(context, 'proStatsUses', {'count': '$count'})}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  ...history.asMap().entries.expand((entry) {
                    final i = entry.key;
                    final e = entry.value;
                    return [
                      if (i > 0) const SizedBox(height: 8),
                      ToolPanel(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: e.tool.accentColor.withValues(alpha: 0.15),
                            child: Icon(e.tool.icon, color: e.tool.accentColor, size: 20),
                          ),
                          title: Text(e.result, maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                            '${AppStrings.t(context, e.tool.titleKey)} · ${dateFmt.format(e.at)}',
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
                    ];
                  }),
                ],
              ),
      ),
    );
  }
}
