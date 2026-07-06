import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/iap_constants.dart';
import '../core/services/storage_service.dart';
import '../models/wheel_tool.dart';

class ToolsProvider extends ChangeNotifier {
  static const _historyKey = 'ws_tool_history';
  static const _listsPrefix = 'ws_tool_list_';
  static const _wheelStyleKey = 'ws_wheel_style';
  static const _toolRewardsKey = 'ws_tool_rewards_day';
  static const _toolRewardsCountKey = 'ws_tool_rewards_count';
  static const _shareRewardsKey = 'ws_share_rewards_day';
  static const _shareRewardsCountKey = 'ws_share_rewards_count';
  static const _numberMinKey = 'ws_number_min';
  static const _numberMaxKey = 'ws_number_max';
  static const _teamCountKey = 'ws_team_count';
  static const _remainingDeckKey = 'ws_remaining_deck';

  final _random = Random();
  final _uuid = const Uuid();

  List<ToolHistoryEntry> _history = [];
  Map<WheelToolType, List<String>> _lists = {};
  WheelStyle _wheelStyle = WheelStyle.classic;
  int _numberMin = 1;
  int _numberMax = 100;
  int _teamCount = 2;
  List<String> _remainingDeck = List<String>.from(standardDeck);
  bool _loaded = false;

  List<ToolHistoryEntry> get history => List.unmodifiable(_history);

  Map<WheelToolType, int> get usageStats {
    final counts = <WheelToolType, int>{};
    for (final e in _history) {
      counts[e.tool] = (counts[e.tool] ?? 0) + 1;
    }
    return counts;
  }

  int get totalUsage => _history.length;
  WheelStyle get wheelStyle => _wheelStyle;
  int get numberMin => _numberMin;
  int get numberMax => _numberMax;
  int get teamCount => _teamCount;
  List<String> get remainingDeck => List.unmodifiable(_remainingDeck);

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;

    final historyRaw = await StorageService.instance.getStringList(_historyKey);
    if (historyRaw != null) {
      _history = historyRaw
          .map((s) => ToolHistoryEntry.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    }

    for (final tool in WheelToolType.values) {
      final saved = await StorageService.instance.getStringList('$_listsPrefix${tool.name}');
      _lists[tool] = saved ?? _defaultList(tool);
    }

    final styleName = await StorageService.instance.getString(_wheelStyleKey);
    _wheelStyle = WheelStyle.values.firstWhere(
      (s) => s.name == styleName,
      orElse: () => WheelStyle.classic,
    );
    _numberMin = await StorageService.instance.getInt(_numberMinKey) ?? 1;
    _numberMax = await StorageService.instance.getInt(_numberMaxKey) ?? 100;
    _teamCount = await StorageService.instance.getInt(_teamCountKey) ?? 2;

    final deckSaved = await StorageService.instance.getStringList(_remainingDeckKey);
    _remainingDeck = deckSaved ?? List<String>.from(standardDeck);

    notifyListeners();
  }

  List<String> _defaultList(WheelToolType tool) => switch (tool) {
        WheelToolType.luckyWheel => List<String>.from(defaultWheelItems),
        WheelToolType.randomName => List<String>.from(defaultNamePool),
        WheelToolType.randomTeam => <String>[],
        WheelToolType.randomCard => List<String>.from(standardDeck),
        _ => <String>[],
      };

  List<String> itemsFor(WheelToolType tool) => List.unmodifiable(_lists[tool] ?? []);

  int itemLimit(bool unlimited) => unlimited ? 999 : IapConstants.freeItemLimit;

  bool canAddItem(WheelToolType tool, bool unlimited) =>
      itemsFor(tool).length < itemLimit(unlimited);

  Future<bool> addItem(WheelToolType tool, String value, bool unlimited) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final list = List<String>.from(itemsFor(tool));
    if (list.length >= itemLimit(unlimited)) return false;
    if (list.contains(trimmed)) return false;
    list.add(trimmed);
    await _saveList(tool, list);
    notifyListeners();
    return true;
  }

  Future<void> removeItem(WheelToolType tool, int index) async {
    final list = List<String>.from(itemsFor(tool));
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    await _saveList(tool, list);
    notifyListeners();
  }

  Future<void> updateItem(WheelToolType tool, int index, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    final list = List<String>.from(itemsFor(tool));
    if (index < 0 || index >= list.length) return;
    list[index] = trimmed;
    await _saveList(tool, list);
    notifyListeners();
  }

  Future<void> _saveList(WheelToolType tool, List<String> list) async {
    _lists[tool] = list;
    await StorageService.instance.saveStringList('$_listsPrefix${tool.name}', list);
  }

  Future<void> setWheelStyle(WheelStyle style, {required bool premiumUnlocked}) async {
    if (style.isPremium && !premiumUnlocked) return;
    _wheelStyle = style;
    await StorageService.instance.saveString(_wheelStyleKey, style.name);
    notifyListeners();
  }

  Future<void> setNumberRange(int min, int max) async {
    _numberMin = min;
    _numberMax = max;
    await StorageService.instance.saveInt(_numberMinKey, min);
    await StorageService.instance.saveInt(_numberMaxKey, max);
    notifyListeners();
  }

  Future<void> setTeamCount(int count) async {
    _teamCount = count.clamp(2, 20);
    await StorageService.instance.saveInt(_teamCountKey, _teamCount);
    notifyListeners();
  }

  Future<void> resetDeck() async {
    _remainingDeck = List<String>.from(standardDeck)..shuffle(_random);
    await StorageService.instance.saveStringList(_remainingDeckKey, _remainingDeck);
    notifyListeners();
  }

  String? drawCard() {
    if (_remainingDeck.isEmpty) return null;
    final card = _remainingDeck.removeAt(0);
    StorageService.instance.saveStringList(_remainingDeckKey, _remainingDeck);
    _addHistory(WheelToolType.randomCard, card);
    notifyListeners();
    return card;
  }

  String pickFromList(WheelToolType tool) {
    final list = itemsFor(tool);
    if (list.isEmpty) return '';
    final result = list[_random.nextInt(list.length)];
    _addHistory(tool, result);
    notifyListeners();
    return result;
  }

  void recordWheelResult(String result) {
    if (result.isEmpty) return;
    _addHistory(WheelToolType.luckyWheel, result);
    notifyListeners();
  }

  int pickNumber() {
    final lo = min(_numberMin, _numberMax);
    final hi = max(_numberMin, _numberMax);
    final result = lo + _random.nextInt(hi - lo + 1);
    _addHistory(WheelToolType.randomNumber, result.toString());
    notifyListeners();
    return result;
  }

  Color pickColor() {
    final color = Color.fromARGB(
      255,
      _random.nextInt(256),
      _random.nextInt(256),
      _random.nextInt(256),
    );
    final hex = '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
    _addHistory(WheelToolType.randomColor, hex);
    notifyListeners();
    return color;
  }

  List<List<String>> splitTeams({required bool balanced}) {
    final members = List<String>.from(itemsFor(WheelToolType.randomTeam));
    if (members.isEmpty) return [];
    members.shuffle(_random);

    final teams = List.generate(_teamCount, (_) => <String>[]);
    if (balanced) {
      for (var i = 0; i < members.length; i++) {
        teams[i % _teamCount].add(members[i]);
      }
    } else {
      final perTeam = (members.length / _teamCount).ceil();
      for (var t = 0; t < _teamCount; t++) {
        final start = t * perTeam;
        if (start >= members.length) break;
        final end = min(start + perTeam, members.length);
        teams[t].addAll(members.sublist(start, end));
      }
    }

    final summary = teams
        .asMap()
        .entries
        .where((e) => e.value.isNotEmpty)
        .map((e) => 'Team ${e.key + 1}: ${e.value.join(', ')}')
        .join(' | ');
    _addHistory(WheelToolType.randomTeam, summary);
    notifyListeners();
    return teams.where((t) => t.isNotEmpty).toList();
  }

  void _addHistory(WheelToolType tool, String result) {
    final entry = ToolHistoryEntry(
      id: _uuid.v4(),
      tool: tool,
      result: result,
      at: DateTime.now(),
    );
    _history.insert(0, entry);
    if (_history.length > 100) _history = _history.sublist(0, 100);
    StorageService.instance.saveStringList(
      _historyKey,
      _history.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<bool> canEarnToolReward() async {
    final today = _dateKey(DateTime.now());
    final day = await StorageService.instance.getString(_toolRewardsKey);
    final count = await StorageService.instance.getInt(_toolRewardsCountKey) ?? 0;
    if (day != today) return true;
    return count < IapConstants.maxToolRewardsPerDay;
  }

  Future<bool> canEarnShareReward() async {
    final today = _dateKey(DateTime.now());
    final day = await StorageService.instance.getString(_shareRewardsKey);
    final count = await StorageService.instance.getInt(_shareRewardsCountKey) ?? 0;
    if (day != today) return true;
    return count < IapConstants.maxShareRewardsPerDay;
  }

  Future<void> recordToolReward() async {
    final today = _dateKey(DateTime.now());
    final day = await StorageService.instance.getString(_toolRewardsKey);
    var count = await StorageService.instance.getInt(_toolRewardsCountKey) ?? 0;
    if (day != today) {
      count = 0;
      await StorageService.instance.saveString(_toolRewardsKey, today);
    }
    count++;
    await StorageService.instance.saveInt(_toolRewardsCountKey, count);
  }

  Future<void> recordShareReward() async {
    final today = _dateKey(DateTime.now());
    final day = await StorageService.instance.getString(_shareRewardsKey);
    var count = await StorageService.instance.getInt(_shareRewardsCountKey) ?? 0;
    if (day != today) {
      count = 0;
      await StorageService.instance.saveString(_shareRewardsKey, today);
    }
    count++;
    await StorageService.instance.saveInt(_shareRewardsCountKey, count);
  }

  Future<void> clearHistory() async {
    _history = [];
    await StorageService.instance.saveStringList(_historyKey, []);
    notifyListeners();
  }

  String exportHistoryText() {
    final buffer = StringBuffer('Wheel Studio — Results\n\n');
    for (final e in _history) {
      buffer.writeln('• [${e.tool.name}] ${e.result}');
    }
    return buffer.toString();
  }

  String _dateKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';
}
