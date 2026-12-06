import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import 'design.dart';

/// Formats [value] with thousands separators, e.g. 1234567.5 -> "1,234,567.50".
String groupedNumber(num value, int decimals) {
  final fixed = value.abs().toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final sign = value < 0 ? '-' : '';
  return parts.length > 1 ? '$sign$whole.${parts[1]}' : '$sign$whole';
}

/// True when [currency] is a foreign currency the API sent with a usable rate.
bool isForeign(dynamic currency) =>
    currency is Map &&
    currency['code'] != 'MYR' &&
    (num.tryParse('${currency['rate']}') ?? 0) > 0;

/// "≈ Rp 1,234,000" for an RM amount, or null when there is nothing to convert.
String? localMoney(dynamic myr, dynamic currency) {
  if (!isForeign(currency)) return null;
  final amount = num.tryParse('$myr');
  if (amount == null) return null;
  final rate = num.parse('${currency['rate']}');
  final decimals = (currency['decimals'] as num?)?.toInt() ?? 2;
  return '≈ ${currency['symbol']} ${groupedNumber(amount * rate, decimals)}';
}

/// "RM 100.00" followed by the local amount on a new line when available.
String moneyWithLocal(dynamic myr, dynamic currency) {
  final local = localMoney(myr, currency);
  return local == null ? money(myr) : '${money(myr)}\n$local';
}

/// "RM 1 ≈ ฿8.13"
String rateLabel(Map currency) {
  final rate = num.parse('${currency['rate']}');
  final decimals = rate >= 100 ? 0 : (rate >= 10 ? 1 : 2);
  return 'RM 1 ≈ ${currency['symbol']} ${groupedNumber(rate, decimals)}';
}

String currencyName(BuildContext context, Map currency) => context.t(
  '${currency['name']}',
  '${currency['name_ms'] ?? currency['name']}',
);

/// Explains the visited country's money (and the traveller's home money when
/// it differs) with today's rate. Bookings stay in RM.
class CurrencyCard extends StatelessWidget {
  const CurrencyCard({
    super.key,
    required this.place,
    required this.local,
    this.home,
    this.compact = false,
  });
  final String place;
  final dynamic local;
  final dynamic home;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (local is! Map) return const SizedBox.shrink();
    final localMap = local as Map;
    final showHome =
        isForeign(home) && (home as Map)['code'] != localMap['code'];
    final live = localMap['rate_source'] == 'live';
    final lines = <Widget>[
      Text(
        context.t('Money in $place', 'Mata wang di $place'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 6),
      Text(
        '${currencyName(context, localMap)} (${localMap['symbol']}, ${localMap['code']})',
      ),
      if (isForeign(localMap))
        Text(
          rateLabel(localMap),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      if (showHome) ...[
        const SizedBox(height: 8),
        Text(
          '${context.t('Your home money', 'Mata wang asal anda')}: ${currencyName(context, home as Map)} — ${rateLabel(home as Map)}',
        ),
      ],
      if (!compact) ...[
        const SizedBox(height: 8),
        Text(
          isForeign(localMap)
              ? (live
                    ? context.t(
                        'Rate from ${dateLabel(localMap['rate_date'])}. Local amounts are a guide; bookings are charged in RM.',
                        'Kadar pada ${dateLabel(localMap['rate_date'])}. Jumlah tempatan ialah panduan; tempahan dicaj dalam RM.',
                      )
                    : context.t(
                        'Approximate rate. Local amounts are a guide; bookings are charged in RM.',
                        'Kadar anggaran. Jumlah tempatan ialah panduan; tempahan dicaj dalam RM.',
                      ))
              : context.t(
                  'Prices are already in the local currency.',
                  'Harga sudah dalam mata wang tempatan.',
                ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ];
    return SurfaceCard(
      color: const Color(0xFFFFF7E6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Palette.gold,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              '${localMap['symbol']}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: Palette.ink,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: lines,
            ),
          ),
        ],
      ),
    );
  }
}

Json? cityCurrency(List<Json> cities, String code) {
  for (final city in cities) {
    if (city['code'] == code && city['currency'] is Map) {
      return (city['currency'] as Map).cast<String, dynamic>();
    }
  }
  return null;
}
