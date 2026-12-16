import '../balance/balance.dart';
import 'buckets.dart';

/// The date a balance bar is measured at: the bucket's last day, or [today]
/// for the bucket that contains it.
String balanceBarDate(Bucket b, String today) => b.period.to.compareTo(today) < 0 ? b.period.to : today;

/// Total money (base currency, today's rates) at each bucket's
/// [balanceBarDate]; null for buckets that start after [today]. Accounts are
/// counted as in [totalInBase] (removed and `ignoreInBalance` left out).
List<int?> balanceBars(
  List<Bucket> buckets,
  List<AccountRec> accounts,
  List<TxnRec> txns,
  List<TransferRec> transfers,
  double? Function(String code) rateToBase, {
  required String today,
  String base = 'UAH',
  Set<String>? missingRates,
}) =>
    [
      for (final b in buckets)
        if (b.period.from.compareTo(today) > 0)
          null
        else
          () {
            final end = balanceBarDate(b, today);
            final balances = accountBalances(accounts, [for (final t in txns) if (t.date.compareTo(end) <= 0) t],
                [for (final t in transfers) if (t.date.compareTo(end) <= 0) t]);
            return totalInBase(balances, accounts, base, rateToBase, missingRates: missingRates);
          }(),
    ];
