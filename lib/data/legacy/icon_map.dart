/// Our icon keys are Phosphor icon names (resolved to IconData in the UI).
/// Legacy icon names of the old app map onto them; unknown -> `question`.
const _legacyToKey = <String, String>{
  // categories
  'return': 'arrowUUpLeft',
  'education': 'graduationCap',
  'school_alt': 'student',
  'skiing': 'personSimpleSki',
  'bill': 'receipt',
  'present': 'gift',
  'sale': 'tag',
  'sport': 'barbell',
  'funicular': 'cableCar',
  'bank': 'bank',
  'tennis': 'tennisBall',
  'brush': 'paintBrush',
  'basket': 'basket',
  'family': 'users',
  'percent': 'percent',
  'parachute': 'parachute',
  'clothes': 'tShirt',
  'rent': 'key',
  'heart': 'heartbeat',
  'love': 'heart',
  'parking': 'car',
  'money': 'money',
  'piggy_bank': 'piggyBank',
  'prepaid': 'simCard',
  'washer': 'washingMachine',
  'pets': 'pawPrint',
  'cafe': 'forkKnife',
  'mobile': 'deviceMobile',
  'home': 'house',
  'payment': 'creditCard',
  'purse': 'handbag',
  'transport': 'bus',
  'products': 'shoppingCart',
  // accounts
  'cash': 'money',
  'online_wallet': 'wallet',
  'binance_usd': 'coins',
  'dollar': 'currencyDollar',
  'euro': 'currencyEur',
  'british_pound': 'currencyGbp',
  'safe': 'vault',
  'ethereum': 'currencyEth',
  'bitcoin': 'currencyBtc',
  'solano': 'coins',
};

/// Every icon key the app may store.
final Set<String> iconKeys = {..._legacyToKey.values, 'question'};

String mapLegacyIcon(String legacy) => _legacyToKey[legacy] ?? 'question';
