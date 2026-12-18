class Unit {
  final String id, name, kind, roomLabel, category, safeRange, state;
  final double minTemp, maxTemp;
  final double? lastValue;
  final DateTime? lastReadingAt, outOfRangeSince;
  Unit.fromJson(Map<String, dynamic> j)
      : id = j['id'], name = j['name'], kind = j['kind'] ?? '', roomLabel = j['room_label'] ?? '',
        category = j['category'] ?? '', safeRange = j['safe_range'] ?? '', state = j['state'] ?? 'unknown',
        minTemp = (j['min_temp'] as num).toDouble(), maxTemp = (j['max_temp'] as num).toDouble(),
        lastValue = (j['last_value'] as num?)?.toDouble(),
        lastReadingAt = _d(j['last_reading_at']), outOfRangeSince = _d(j['out_of_range_since']);
}

DateTime? _d(dynamic v) => v == null ? null : DateTime.parse(v as String).toLocal();

class Wallet {
  final String id, status, paybill;
  final int balanceCents, sensors, dailyCents;
  final int? daysLeft;
  final bool blocksRenewal;
  final List<int> options;
  Wallet.fromJson(Map<String, dynamic> j)
      : id = j['id'], status = j['status'], paybill = j['paybill_account'] ?? '',
        balanceCents = j['balance_cents'], sensors = j['sensors_billed'], dailyCents = j['daily_cents'],
        daysLeft = j['days_left'], blocksRenewal = j['blocks_renewal'] ?? false,
        options = ((j['topup_options_cents'] ?? const []) as List).map((e) => e as int).toList();
}

class Home {
  final String premisesName;
  final int sensors, inRange, alerts, offline;
  final List<Unit> needsAttention;
  final Wallet? wallet;
  Home.fromJson(Map<String, dynamic> j)
      : premisesName = j['premises']['name'], sensors = j['summary']['sensors'], inRange = j['summary']['in_range'],
        alerts = j['summary']['alerts'], offline = j['summary']['offline'],
        needsAttention = (j['needs_attention'] as List).map((e) => Unit.fromJson(e)).toList(),
        wallet = j['wallet'] == null ? null : Wallet.fromJson(j['wallet']);
}

class Point {
  final DateTime t;
  final double v;
  Point(this.t, this.v);
}

class Series {
  final Unit unit;
  final List<Point> points;
  final double? timeInRange;
  Series.fromJson(Map<String, dynamic> j)
      : unit = Unit.fromJson({...(j['unit'] as Map<String, dynamic>), 'category': '', 'kind': ''}),
        points = (j['points'] as List).map((p) => Point(DateTime.parse(p['t']).toLocal(), (p['v'] as num).toDouble())).toList(),
        timeInRange = (j['time_in_range_pct'] as num?)?.toDouble();
}

class AlertItem {
  final String id, severity, title, body;
  final String? caseRef, unitId;
  final DateTime createdAt;
  final bool read;
  AlertItem.fromJson(Map<String, dynamic> j)
      : id = j['id'], severity = j['severity'], title = j['title'], body = j['body'] ?? '', caseRef = j['case_reference'],
        unitId = j['unit_id'], createdAt = DateTime.parse(j['created_at']).toLocal(), read = j['read_at'] != null;
}

class LedgerRow {
  final String kind, description;
  final int amount;
  final DateTime at;
  LedgerRow.fromJson(Map<String, dynamic> j)
      : kind = j['kind'], description = j['description'] ?? '', amount = j['amount_cents'], at = DateTime.parse(j['created_at']).toLocal();
}

class Category {
  final String id, name, safeRange;
  Category.fromJson(Map<String, dynamic> j) : id = j['id'], name = j['name'], safeRange = j['safe_range'];
}

class Premises {
  final String id, name, licence;
  Premises.fromJson(Map<String, dynamic> j) : id = j['id'], name = j['name'], licence = j['licence_number'] ?? '';
}

class Me {
  final String name, phone;
  Me.fromJson(Map<String, dynamic> j) : name = j['full_name'] ?? '', phone = j['phone'] ?? '';
}
