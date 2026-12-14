import 'package:material_ui/material_ui.dart';

/// Phosphor Icons (regular), MIT — font bundled at assets/fonts/Phosphor.ttf,
/// codepoints from phosphor_flutter 2.1.0. Keys match data/legacy/icon_map.dart.
const _family = 'Phosphor';

abstract final class AppIcons {
  static const arrowUUpLeft = IconData(0xe08a, fontFamily: _family);
  static const graduationCap = IconData(0xe62c, fontFamily: _family);
  static const student = IconData(0xe73e, fontFamily: _family);
  static const personSimpleSki = IconData(0xe71c, fontFamily: _family);
  static const receipt = IconData(0xe3ec, fontFamily: _family);
  static const gift = IconData(0xe276, fontFamily: _family);
  static const tag = IconData(0xe478, fontFamily: _family);
  static const barbell = IconData(0xe0b6, fontFamily: _family);
  static const cableCar = IconData(0xe49c, fontFamily: _family);
  static const bank = IconData(0xe0b4, fontFamily: _family);
  static const tennisBall = IconData(0xe720, fontFamily: _family);
  static const paintBrush = IconData(0xe6f0, fontFamily: _family);
  static const basket = IconData(0xe964, fontFamily: _family);
  static const users = IconData(0xe4d6, fontFamily: _family);
  static const percent = IconData(0xe3b6, fontFamily: _family);
  static const parachute = IconData(0xea7c, fontFamily: _family);
  static const tShirt = IconData(0xe670, fontFamily: _family);
  static const key = IconData(0xe2d6, fontFamily: _family);
  static const heartbeat = IconData(0xe2ac, fontFamily: _family);
  static const heart = IconData(0xe2a8, fontFamily: _family);
  static const car = IconData(0xe112, fontFamily: _family);
  static const money = IconData(0xe588, fontFamily: _family);
  static const piggyBank = IconData(0xea04, fontFamily: _family);
  static const simCard = IconData(0xe664, fontFamily: _family);
  static const washingMachine = IconData(0xede8, fontFamily: _family);
  static const pawPrint = IconData(0xe648, fontFamily: _family);
  static const forkKnife = IconData(0xe262, fontFamily: _family);
  static const deviceMobile = IconData(0xe1e0, fontFamily: _family);
  static const house = IconData(0xe2c2, fontFamily: _family);
  static const creditCard = IconData(0xe1d2, fontFamily: _family);
  static const handbag = IconData(0xe29c, fontFamily: _family);
  static const bus = IconData(0xe106, fontFamily: _family);
  static const shoppingCart = IconData(0xe41e, fontFamily: _family);
  static const wallet = IconData(0xe68a, fontFamily: _family);
  static const coins = IconData(0xe78e, fontFamily: _family);
  static const currencyDollar = IconData(0xe550, fontFamily: _family);
  static const currencyEur = IconData(0xe554, fontFamily: _family);
  static const currencyGbp = IconData(0xe556, fontFamily: _family);
  static const vault = IconData(0xe76e, fontFamily: _family);
  static const currencyEth = IconData(0xeada, fontFamily: _family);
  static const currencyBtc = IconData(0xe618, fontFamily: _family);
  static const question = IconData(0xe3e8, fontFamily: _family);
  static const downloadSimple = IconData(0xe20c, fontFamily: _family);
  static const chartBar = IconData(0xe150, fontFamily: _family);
}

const Map<String, IconData> _byKey = {
  'arrowUUpLeft': AppIcons.arrowUUpLeft,
  'graduationCap': AppIcons.graduationCap,
  'student': AppIcons.student,
  'personSimpleSki': AppIcons.personSimpleSki,
  'receipt': AppIcons.receipt,
  'gift': AppIcons.gift,
  'tag': AppIcons.tag,
  'barbell': AppIcons.barbell,
  'cableCar': AppIcons.cableCar,
  'bank': AppIcons.bank,
  'tennisBall': AppIcons.tennisBall,
  'paintBrush': AppIcons.paintBrush,
  'basket': AppIcons.basket,
  'users': AppIcons.users,
  'percent': AppIcons.percent,
  'parachute': AppIcons.parachute,
  'tShirt': AppIcons.tShirt,
  'key': AppIcons.key,
  'heartbeat': AppIcons.heartbeat,
  'heart': AppIcons.heart,
  'car': AppIcons.car,
  'money': AppIcons.money,
  'piggyBank': AppIcons.piggyBank,
  'simCard': AppIcons.simCard,
  'washingMachine': AppIcons.washingMachine,
  'pawPrint': AppIcons.pawPrint,
  'forkKnife': AppIcons.forkKnife,
  'deviceMobile': AppIcons.deviceMobile,
  'house': AppIcons.house,
  'creditCard': AppIcons.creditCard,
  'handbag': AppIcons.handbag,
  'bus': AppIcons.bus,
  'shoppingCart': AppIcons.shoppingCart,
  'wallet': AppIcons.wallet,
  'coins': AppIcons.coins,
  'currencyDollar': AppIcons.currencyDollar,
  'currencyEur': AppIcons.currencyEur,
  'currencyGbp': AppIcons.currencyGbp,
  'vault': AppIcons.vault,
  'currencyEth': AppIcons.currencyEth,
  'currencyBtc': AppIcons.currencyBtc,
  'question': AppIcons.question,
  'downloadSimple': AppIcons.downloadSimple,
  'chartBar': AppIcons.chartBar,
};

IconData iconFor(String key) => _byKey[key] ?? AppIcons.question;
