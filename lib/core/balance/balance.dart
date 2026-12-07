import '../money/convert.dart';
import '../period/period.dart';

/// Plain records so balance math stays free of database types.
class TxnRec {
  const TxnRec({
    required this.accountUid,
    required this.type,
    required this.amountInAccountCurrency,
    required this.amountInDefaultCurrency,
    required this.date,
    this.categoryUid,
    this.isRemoved = false,
  });

  final String accountUid;

  /// `Expense` or `Income`.
  final String type;
  final int amountInAccountCurrency;
  final int amountInDefaultCurrency;
  final String? categoryUid;
  final String date;
  final bool isRemoved;
}

class TransferRec {
  const TransferRec({
    required this.fromAccountUid,
    required this.toAccountUid,
    required this.fromAmount,
    required this.toAmount,
    required this.date,
    this.isRemoved = false,
  });

  /// Null for an opening balance.
  final String? fromAccountUid;
  final String toAccountUid;
  final int fromAmount;
  final int toAmount;
  final String date;
  final bool isRemoved;
}

class AccountRec {
  const AccountRec({
    required this.uid,
    required this.currencyCode,
    this.ignoreInBalance = false,
    this.isRemoved = false,
  });

  final String uid;
  final String currencyCode;
  final bool ignoreInBalance;
  final bool isRemoved;
}

/// Balance of every account in its own currency's minor units (spec §5.3):
/// income − expenses + incoming transfers − outgoing transfers.
Map<String, int> accountBalances(List<AccountRec> accounts, List<TxnRec> txns, List<TransferRec> transfers) {
  final bal = {for (final a in accounts) a.uid: 0};
  void add(String uid, int v) {
    if (bal.containsKey(uid)) bal[uid] = bal[uid]! + v;
  }

  for (final t in txns) {
    if (t.isRemoved) continue;
    add(t.accountUid, t.type == 'Income' ? t.amountInAccountCurrency : -t.amountInAccountCurrency);
  }
  for (final tr in transfers) {
    if (tr.isRemoved) continue;
    add(tr.toAccountUid, tr.toAmount);
    if (tr.fromAccountUid != null) add(tr.fromAccountUid!, -tr.fromAmount);
  }
  return bal;
}

/// Sum of [balances] converted to [base], skipping removed accounts and
/// accounts excluded from the total. A non-zero balance in a currency with
/// no rate is left out and its code added to [missingRates], never counted
/// as zero silently.
int totalInBase(
  Map<String, int> balances,
  List<AccountRec> accounts,
  String base,
  double? Function(String code) rateToBase, {
  Set<String>? missingRates,
}) {
  var total = 0;
  for (final a in accounts) {
    if (a.isRemoved || a.ignoreInBalance) continue;
    final v = balances[a.uid] ?? 0;
    if (a.currencyCode == base) {
      total += v;
      continue;
    }
    if (v == 0) continue;
    final rate = rateToBase(a.currencyCode);
    if (rate == null) {
      missingRates?.add(a.currencyCode);
      continue;
    }
    total += convertMinor(v, a.currencyCode, base, rate);
  }
  return total;
}

/// Base-currency totals per category for [type] within [p].
/// Transactions without a category are grouped under `''`.
Map<String, int> categoryTotals(List<TxnRec> txns, String type, Period p) {
  final out = <String, int>{};
  for (final t in txns) {
    if (t.isRemoved || t.type != type || !p.contains(t.date)) continue;
    final key = t.categoryUid ?? '';
    out[key] = (out[key] ?? 0) + t.amountInDefaultCurrency;
  }
  return out;
}
