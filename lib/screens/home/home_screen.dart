import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/wheel_tool.dart';
import '../../providers/shop_provider.dart';
import '../../providers/tools_provider.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/coin_purchase_sheet.dart';
import '../../widgets/lucky_wheel.dart';
import '../../widgets/spin_celebration.dart';
import '../../widgets/page_background.dart';
import '../../widgets/tool_panel.dart';
import '../../widgets/tool_scaffold.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: PageBackgroundHeader(
        height: 220,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t(context, 'homeGreeting'),
                            style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.t(context, 'appName'),
                            style: GoogleFonts.outfit(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : AppColors.onSurface,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.t(context, 'appTagline'),
                            style: TextStyle(
                              color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CoinBalanceChip(onTap: () => CoinPurchaseSheet.show(context)),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.92,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _ToolCard(tool: WheelToolType.values[i]),
                  childCount: WheelToolType.values.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final WheelToolType tool;

  const _ToolCard({required this.tool});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? AppColors.darkSurface : Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: isDark ? 0 : 2,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _screenFor(tool))),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tool.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(tool.icon, color: tool.accentColor, size: 28),
              ),
              const Spacer(),
              Text(
                AppStrings.t(context, tool.titleKey),
                style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.t(context, tool.descKey),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant, height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _screenFor(WheelToolType tool) => switch (tool) {
        WheelToolType.luckyWheel => const LuckyWheelScreen(),
        WheelToolType.randomColor => const RandomColorScreen(),
        WheelToolType.randomNumber => const RandomNumberScreen(),
        WheelToolType.randomCard => const RandomCardScreen(),
        WheelToolType.randomName => const RandomNameScreen(),
        WheelToolType.randomTeam => const RandomTeamScreen(),
      };
}

class LuckyWheelScreen extends StatefulWidget {
  const LuckyWheelScreen({super.key});

  @override
  State<LuckyWheelScreen> createState() => _LuckyWheelScreenState();
}

class _LuckyWheelScreenState extends State<LuckyWheelScreen> {
  final _wheelKey = GlobalKey<LuckyWheelWidgetState>();
  String? _result;
  int _celebrateTick = 0;

  @override
  Widget build(BuildContext context) {
    final tools = context.watch<ToolsProvider>();
    final shop = context.watch<ShopProvider>();
    final items = tools.itemsFor(WheelToolType.luckyWheel);

    return ToolScaffold(
      tool: WheelToolType.luckyWheel,
      body: Column(
        children: [
          Center(
            child: SpinCelebration(
              trigger: shop.hasSpinEffects ? _celebrateTick : 0,
              child: LuckyWheelWidget(
                key: _wheelKey,
                items: items,
                style: tools.wheelStyle,
                spinEffects: shop.hasSpinEffects,
                onResult: (r) => setState(() {
                  _result = r;
                  if (shop.hasSpinEffects) _celebrateTick++;
                }),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: items.length >= 2 && !(_wheelKey.currentState?.isSpinning ?? false)
                  ? () async {
                      final r = await _wheelKey.currentState?.spin();
                      if (r != null) {
                        context.read<ToolsProvider>().recordWheelResult(r);
                        await rewardToolUse(context);
                      }
                    }
                  : null,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(AppStrings.t(context, 'spinWheel')),
            ),
          ),
          const SizedBox(height: 16),
          ResultBanner(
            result: _result,
            onShare: _result != null ? () => shareResult(context, _result!) : null,
          ),
          const SizedBox(height: 16),
          ToolPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(AppStrings.t(context, 'wheelStyle'), style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (!shop.hasPremiumWheels) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.lock_outline, size: 16, color: AppColors.onSurfaceVariant.withValues(alpha: 0.7)),
                    ],
                  ],
                ),
                if (!shop.hasPremiumWheels)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      AppStrings.t(context, 'wheelStyleLocked'),
                      style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant),
                    ),
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: WheelStyle.values.map((s) {
                    final selected = tools.wheelStyle == s;
                    final locked = s.isPremium && !shop.hasPremiumWheels;
                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(AppStrings.t(context, s.labelKey)),
                          if (locked) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.lock, size: 14),
                          ],
                        ],
                      ),
                      selected: selected,
                      onSelected: locked
                          ? null
                          : (_) => tools.setWheelStyle(s, premiumUnlocked: shop.hasPremiumWheels),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          EditableItemList(tool: WheelToolType.luckyWheel, hintKey: 'wheelItemHint'),
        ],
      ),
    );
  }
}

class RandomColorScreen extends StatefulWidget {
  const RandomColorScreen({super.key});

  @override
  State<RandomColorScreen> createState() => _RandomColorScreenState();
}

class _RandomColorScreenState extends State<RandomColorScreen> {
  Color? _color;
  String? _hex;

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      tool: WheelToolType.randomColor,
      body: Column(
        children: [
          ToolPanel(
            padding: EdgeInsets.zero,
            child: AspectRatio(
              aspectRatio: 1.2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _color ?? AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _hex != null
                    ? Center(
                        child: Text(
                          _hex!,
                          style: GoogleFonts.outfit(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: _contrastColor(_color!),
                          ),
                        ),
                      )
                    : Center(
                        child: Text(
                          AppStrings.t(context, 'tapGenerateColor'),
                          style: const TextStyle(color: AppColors.onSurfaceVariant),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                final c = context.read<ToolsProvider>().pickColor();
                setState(() {
                  _color = c;
                  _hex = '#${c.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
                });
                await rewardToolUse(context);
              },
              icon: const Icon(Icons.palette_outlined),
              label: Text(AppStrings.t(context, 'generateColor')),
            ),
          ),
          const SizedBox(height: 16),
          ResultBanner(
            result: _hex,
            onShare: _hex != null ? () => shareResult(context, 'Random color: $_hex') : null,
          ),
        ],
      ),
    );
  }

  Color _contrastColor(Color c) => c.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;
}

class RandomNumberScreen extends StatefulWidget {
  const RandomNumberScreen({super.key});

  @override
  State<RandomNumberScreen> createState() => _RandomNumberScreenState();
}

class _RandomNumberScreenState extends State<RandomNumberScreen> {
  final _minCtrl = TextEditingController();
  final _maxCtrl = TextEditingController();
  String? _result;

  @override
  void initState() {
    super.initState();
    final tools = context.read<ToolsProvider>();
    _minCtrl.text = tools.numberMin.toString();
    _maxCtrl.text = tools.numberMax.toString();
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tools = context.watch<ToolsProvider>();

    return ToolScaffold(
      tool: WheelToolType.randomNumber,
      body: Column(
        children: [
          ToolPanel(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: AppStrings.t(context, 'minLabel')),
                    onChanged: (_) => _saveRange(tools),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: AppStrings.t(context, 'maxLabel')),
                    onChanged: (_) => _saveRange(tools),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ResultBanner(
            result: _result,
            onShare: _result != null ? () => shareResult(context, 'Random number: $_result') : null,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                _saveRange(tools);
                final n = tools.pickNumber();
                setState(() => _result = n.toString());
                await rewardToolUse(context);
              },
              icon: const Icon(Icons.casino_outlined),
              label: Text(AppStrings.t(context, 'generateNumber')),
            ),
          ),
        ],
      ),
    );
  }

  void _saveRange(ToolsProvider tools) {
    final min = int.tryParse(_minCtrl.text) ?? 1;
    final max = int.tryParse(_maxCtrl.text) ?? 100;
    tools.setNumberRange(min, max);
  }
}

class RandomCardScreen extends StatefulWidget {
  const RandomCardScreen({super.key});

  @override
  State<RandomCardScreen> createState() => _RandomCardScreenState();
}

class _RandomCardScreenState extends State<RandomCardScreen> {
  String? _card;

  @override
  Widget build(BuildContext context) {
    final tools = context.watch<ToolsProvider>();
    final remaining = tools.remainingDeck.length;

    return ToolScaffold(
      tool: WheelToolType.randomCard,
      body: Column(
        children: [
          ToolPanel(
            child: Column(
              children: [
                Text(
                  AppStrings.t(context, 'cardsRemaining', {'count': '$remaining'}),
                  style: const TextStyle(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _card != null
                      ? Text(
                          _card!,
                          key: ValueKey(_card),
                          style: GoogleFonts.outfit(fontSize: 64, fontWeight: FontWeight.w900),
                        )
                      : Icon(Icons.style_outlined, size: 64, color: AppColors.onSurfaceVariant.withValues(alpha: 0.4)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: remaining > 0
                      ? () async {
                          final c = tools.drawCard();
                          setState(() => _card = c);
                          if (c != null) await rewardToolUse(context);
                        }
                      : null,
                  icon: const Icon(Icons.style_outlined),
                  label: Text(AppStrings.t(context, 'drawCard')),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () async {
                  await tools.resetDeck();
                  setState(() => _card = null);
                },
                child: Text(AppStrings.t(context, 'resetDeck')),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultBanner(
            result: _card,
            onShare: _card != null ? () => shareResult(context, 'Random card: $_card') : null,
          ),
        ],
      ),
    );
  }
}

class RandomNameScreen extends StatefulWidget {
  const RandomNameScreen({super.key});

  @override
  State<RandomNameScreen> createState() => _RandomNameScreenState();
}

class _RandomNameScreenState extends State<RandomNameScreen> {
  String? _name;

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ToolsProvider>().itemsFor(WheelToolType.randomName);

    return ToolScaffold(
      tool: WheelToolType.randomName,
      body: Column(
        children: [
          ResultBanner(
            result: _name,
            onShare: _name != null ? () => shareResult(context, 'Random name: $_name') : null,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: items.isNotEmpty
                  ? () async {
                      final n = context.read<ToolsProvider>().pickFromList(WheelToolType.randomName);
                      setState(() => _name = n);
                      await rewardToolUse(context);
                    }
                  : null,
              icon: const Icon(Icons.person_outline),
              label: Text(AppStrings.t(context, 'pickName')),
            ),
          ),
          const SizedBox(height: 16),
          EditableItemList(tool: WheelToolType.randomName, hintKey: 'nameItemHint'),
        ],
      ),
    );
  }
}

class RandomTeamScreen extends StatefulWidget {
  const RandomTeamScreen({super.key});

  @override
  State<RandomTeamScreen> createState() => _RandomTeamScreenState();
}

class _RandomTeamScreenState extends State<RandomTeamScreen> {
  List<List<String>> _teams = [];

  @override
  Widget build(BuildContext context) {
    final tools = context.watch<ToolsProvider>();
    final shop = context.watch<ShopProvider>();
    final members = tools.itemsFor(WheelToolType.randomTeam);

    return ToolScaffold(
      tool: WheelToolType.randomTeam,
      body: Column(
        children: [
          ToolPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shop.hasTeamPro
                                ? AppStrings.t(context, 'teamBalancedMode')
                                : AppStrings.t(context, 'teamBasicMode'),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          if (!shop.hasTeamPro)
                            Text(
                              AppStrings.t(context, 'teamProUnlock'),
                              style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      shop.hasTeamPro ? Icons.verified_outlined : Icons.lock_outline,
                      color: shop.hasTeamPro ? AppColors.success : AppColors.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(AppStrings.t(context, 'teamCountLabel')),
                    const Spacer(),
                    IconButton(
                      onPressed: tools.teamCount > 2
                          ? () => tools.setTeamCount(tools.teamCount - 1)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('${tools.teamCount}', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800)),
                    IconButton(
                      onPressed: tools.teamCount < 20
                          ? () => tools.setTeamCount(tools.teamCount + 1)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: members.length >= 2
                  ? () async {
                      final teams = tools.splitTeams(balanced: shop.hasTeamPro);
                      setState(() => _teams = teams);
                      await rewardToolUse(context);
                    }
                  : null,
              icon: const Icon(Icons.groups_outlined),
              label: Text(AppStrings.t(context, 'splitTeams')),
            ),
          ),
          const SizedBox(height: 16),
          if (_teams.isNotEmpty)
            ..._teams.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ToolPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t(context, 'teamLabel', {'num': '${e.key + 1}'}),
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          ...e.value.map((m) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('• $m'),
                              )),
                        ],
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 16),
          EditableItemList(tool: WheelToolType.randomTeam, hintKey: 'teamMemberHint'),
        ],
      ),
    );
  }
}
