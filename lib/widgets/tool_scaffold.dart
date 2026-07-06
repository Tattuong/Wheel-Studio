import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/iap_constants.dart';
import '../models/wheel_tool.dart';
import '../providers/shop_provider.dart';
import '../providers/tools_provider.dart';
import '../widgets/app_toast.dart';
import '../widgets/coin_balance_chip.dart';
import '../widgets/coin_purchase_sheet.dart';
import '../widgets/page_background.dart';
import '../widgets/tool_panel.dart';

class ToolScaffold extends StatelessWidget {
  final WheelToolType tool;
  final Widget body;
  final List<Widget>? actions;

  const ToolScaffold({
    super.key,
    required this.tool,
    required this.body,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkBackground
          : AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.t(context, tool.titleKey)),
        actions: [
          ...?actions,
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CoinBalanceChip(onTap: () => CoinPurchaseSheet.show(context)),
          ),
        ],
      ),
      body: PageBackgroundHeader(
        height: 160,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [body],
        ),
      ),
    );
  }
}

Future<void> rewardToolUse(BuildContext context) async {
  final shop = context.read<ShopProvider>();
  final tools = context.read<ToolsProvider>();
  if (!await tools.canEarnToolReward()) return;
  await tools.recordToolReward();
  await shop.addCoins(IapConstants.toolUseReward, 'toolUseReward');
}

Future<void> shareResult(BuildContext context, String text) async {
  await Share.share('$text\n\n— Wheel Studio');
  final shop = context.read<ShopProvider>();
  final tools = context.read<ToolsProvider>();
  if (await tools.canEarnShareReward()) {
    await tools.recordShareReward();
    await shop.addCoins(IapConstants.shareResultReward, 'shareReward');
    if (context.mounted) {
      AppToast.show(context, title: AppStrings.t(context, 'shareReward'), icon: Icons.share_outlined);
    }
  }
}

class EditableItemList extends StatefulWidget {
  final WheelToolType tool;
  final String hintKey;

  const EditableItemList({super.key, required this.tool, required this.hintKey});

  @override
  State<EditableItemList> createState() => _EditableItemListState();
}

class _EditableItemListState extends State<EditableItemList> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tools = context.watch<ToolsProvider>();
    final shop = context.watch<ShopProvider>();
    final items = tools.itemsFor(widget.tool);
    final unlimited = shop.hasUnlimitedItems;
    final limit = tools.itemLimit(unlimited);

    return ToolPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: AppStrings.t(context, widget.hintKey),
                  ),
                  onSubmitted: (_) => _add(context),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: tools.canAddItem(widget.tool, unlimited) ? () => _add(context) : null,
                child: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.t(context, 'itemCount', {'count': '${items.length}', 'limit': '$limit'}),
            style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
          ),
          if (!unlimited && items.length >= limit)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                AppStrings.t(context, 'itemLimitReached'),
                style: const TextStyle(fontSize: 12, color: AppColors.warning),
              ),
            ),
          const SizedBox(height: 12),
          ...items.asMap().entries.map(
                (e) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(e.value),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => tools.removeItem(widget.tool, e.key),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final shop = context.read<ShopProvider>();
    final tools = context.read<ToolsProvider>();
    final ok = await tools.addItem(widget.tool, _controller.text, shop.hasUnlimitedItems);
    if (ok) {
      _controller.clear();
    } else if (context.mounted) {
      AppToast.show(context, title: AppStrings.t(context, 'itemLimitReached'));
    }
  }
}

class ResultBanner extends StatelessWidget {
  final String? result;
  final VoidCallback? onShare;

  const ResultBanner({super.key, this.result, this.onShare});

  @override
  Widget build(BuildContext context) {
    if (result == null || result!.isEmpty) return const SizedBox.shrink();

    return ToolPanel(
      child: Column(
        children: [
          Text(
            AppStrings.t(context, 'result'),
            style: GoogleFonts.outfit(fontSize: 13, color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(
            result!,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          if (onShare != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onShare,
              icon: const Icon(Icons.share_outlined, size: 18),
              label: Text(AppStrings.t(context, 'shareResult')),
            ),
          ],
        ],
      ),
    );
  }
}
