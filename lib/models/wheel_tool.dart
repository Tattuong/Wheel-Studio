import 'package:flutter/material.dart';

enum WheelToolType {
  luckyWheel,
  randomColor,
  randomNumber,
  randomCard,
  randomName,
  randomTeam,
}

extension WheelToolTypeX on WheelToolType {
  String get id => name;

  String get titleKey => switch (this) {
        WheelToolType.luckyWheel => 'toolLuckyWheel',
        WheelToolType.randomColor => 'toolRandomColor',
        WheelToolType.randomNumber => 'toolRandomNumber',
        WheelToolType.randomCard => 'toolRandomCard',
        WheelToolType.randomName => 'toolRandomName',
        WheelToolType.randomTeam => 'toolRandomTeam',
      };

  String get descKey => switch (this) {
        WheelToolType.luckyWheel => 'toolLuckyWheelDesc',
        WheelToolType.randomColor => 'toolRandomColorDesc',
        WheelToolType.randomNumber => 'toolRandomNumberDesc',
        WheelToolType.randomCard => 'toolRandomCardDesc',
        WheelToolType.randomName => 'toolRandomNameDesc',
        WheelToolType.randomTeam => 'toolRandomTeamDesc',
      };

  IconData get icon => switch (this) {
        WheelToolType.luckyWheel => Icons.album_outlined,
        WheelToolType.randomColor => Icons.palette_outlined,
        WheelToolType.randomNumber => Icons.numbers_outlined,
        WheelToolType.randomCard => Icons.style_outlined,
        WheelToolType.randomName => Icons.person_outline,
        WheelToolType.randomTeam => Icons.groups_outlined,
      };

  IconData get activeIcon => switch (this) {
        WheelToolType.luckyWheel => Icons.album_rounded,
        WheelToolType.randomColor => Icons.palette_rounded,
        WheelToolType.randomNumber => Icons.numbers_rounded,
        WheelToolType.randomCard => Icons.style_rounded,
        WheelToolType.randomName => Icons.person_rounded,
        WheelToolType.randomTeam => Icons.groups_rounded,
      };

  Color get accentColor => switch (this) {
        WheelToolType.luckyWheel => const Color(0xFF6C5CE7),
        WheelToolType.randomColor => const Color(0xFFFD79A8),
        WheelToolType.randomNumber => const Color(0xFF0984E3),
        WheelToolType.randomCard => const Color(0xFFE17055),
        WheelToolType.randomName => const Color(0xFF00B894),
        WheelToolType.randomTeam => const Color(0xFFFF7675),
      };
}

class ToolHistoryEntry {
  final String id;
  final WheelToolType tool;
  final String result;
  final DateTime at;

  const ToolHistoryEntry({
    required this.id,
    required this.tool,
    required this.result,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tool': tool.name,
        'result': result,
        'at': at.toIso8601String(),
      };

  factory ToolHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ToolHistoryEntry(
      id: json['id'] as String,
      tool: WheelToolType.values.firstWhere(
        (t) => t.name == json['tool'],
        orElse: () => WheelToolType.luckyWheel,
      ),
      result: json['result'] as String,
      at: DateTime.parse(json['at'] as String),
    );
  }
}

enum WheelStyle {
  classic,
  gold,
  neon,
}

extension WheelStyleX on WheelStyle {
  String get id => name;

  String get labelKey => switch (this) {
        WheelStyle.classic => 'wheelStyleClassic',
        WheelStyle.gold => 'wheelStyleGold',
        WheelStyle.neon => 'wheelStyleNeon',
      };

  bool get isPremium => this != WheelStyle.classic;
}

const standardDeck = [
  'A♠', '2♠', '3♠', '4♠', '5♠', '6♠', '7♠', '8♠', '9♠', '10♠', 'J♠', 'Q♠', 'K♠',
  'A♥', '2♥', '3♥', '4♥', '5♥', '6♥', '7♥', '8♥', '9♥', '10♥', 'J♥', 'Q♥', 'K♥',
  'A♦', '2♦', '3♦', '4♦', '5♦', '6♦', '7♦', '8♦', '9♦', '10♦', 'J♦', 'Q♦', 'K♦',
  'A♣', '2♣', '3♣', '4♣', '5♣', '6♣', '7♣', '8♣', '9♣', '10♣', 'J♣', 'Q♣', 'K♣',
];

const defaultWheelItems = [
  'Choice 1',
  'Choice 2',
  'Choice 3',
  'Choice 4',
  'Choice 5',
  'Choice 6',
];

const defaultNamePool = [
  'Alex',
  'Jordan',
  'Sam',
  'Taylor',
  'Casey',
  'Riley',
  'Morgan',
  'Quinn',
];
