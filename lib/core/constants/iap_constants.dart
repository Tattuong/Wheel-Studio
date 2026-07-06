class IapConstants {
  IapConstants._();

  static const String productPrefix = 'ws';

  static const String remoteConfigUrl = 'https://api2.blwsmartware.net/R224.json';

  static const Duration configTimeout = Duration(seconds: 10);

  static const String removeAdsId = 'ws_remove_ads';

  static const List<String> coinPackIds = [
    'ws_pack_1',
    'ws_pack_2',
    'ws_pack_3',
    'ws_pack_4',
    'ws_pack_5',
    'ws_pack_6',
    'ws_pack_7',
    'ws_pack_8',
    'ws_pack_9',
    'ws_pack_10',
  ];

  static List<String> get allProductIds => [...coinPackIds, removeAdsId];

  static const List<int> coinPackAmounts = [
    50,
    100,
    200,
    350,
    500,
    750,
    1000,
    1500,
    2200,
    3000,
  ];

  static int coinsForProduct(String productId) {
    final index = coinPackIds.indexOf(productId);
    if (index < 0) return 0;
    return coinPackAmounts[index];
  }

  static bool isRemoveAdsProduct(String productId) => productId == removeAdsId;

  static const int freeItemLimit = 15;
  static const int dailyLoginReward = 15;
  static const int toolUseReward = 3;
  static const int maxToolRewardsPerDay = 15;
  static const int shareResultReward = 5;
  static const int maxShareRewardsPerDay = 5;
}
