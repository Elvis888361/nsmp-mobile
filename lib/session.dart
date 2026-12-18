import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'models.dart';

class SessionState {
  final bool ready;
  final Me? me;
  final Premises? premises;
  const SessionState({this.ready = false, this.me, this.premises});
  bool get signedIn => me != null;
}

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    Api.i.onSignedOut = () => state = const SessionState(ready: true);
    _boot();
    return const SessionState();
  }

  Future<void> _boot() async {
    try {
      if (await Api.i.loadTokens()) await _hydrate();
    } catch (_) {/* offline or expired: show login */}
    if (!state.ready) state = SessionState(ready: true, me: state.me, premises: state.premises);
  }

  Future<void> _hydrate() async {
    final me = Me.fromJson(await Api.i.get('/auth/me'));
    final list = (await Api.i.get('/me/premises')) as List;
    state = SessionState(ready: true, me: me, premises: list.isEmpty ? null : Premises.fromJson(list.first));
  }

  Future<void> signIn(String access, String refresh) async {
    await Api.i.saveTokens(access, refresh);
    await _hydrate();
  }

  Future<void> signOut() async {
    await Api.i.clear();
    state = const SessionState(ready: true);
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

final premisesIdProvider = Provider<String?>((ref) => ref.watch(sessionProvider).premises?.id);


final homeProvider = FutureProvider.autoDispose<Home>((ref) async {
  final id = ref.watch(premisesIdProvider);
  if (id == null) throw ApiError(0, 'nopremises', 'No premises linked to this account.');
  final t = Stream<int>.periodic(const Duration(seconds: 20)).listen((_) => ref.invalidateSelf());
  ref.onDispose(t.cancel);
  return Home.fromJson(await Api.i.cachedGet('/premises/$id/home'));
});

final unitsProvider = FutureProvider.autoDispose<List<Unit>>((ref) async {
  final id = ref.watch(premisesIdProvider);
  if (id == null) return [];
  final raw = await Api.i.cachedGet('/premises/$id/storage-units');
  return (raw as List).map((e) => Unit.fromJson(e)).toList();
});

class AlertsData {
  final List<AlertItem> items;
  final int unread;
  AlertsData(this.items, this.unread);
}

final alertsProvider = FutureProvider.autoDispose<AlertsData>((ref) async {
  final t = Stream<int>.periodic(const Duration(seconds: 30)).listen((_) => ref.invalidateSelf());
  ref.onDispose(t.cancel);
  final j = await Api.i.cachedGet('/me/alerts');
  return AlertsData((j['results'] as List).map((e) => AlertItem.fromJson(e)).toList(), (j['unread'] ?? 0) as int);
});

final walletProvider = FutureProvider.autoDispose<Wallet>((ref) async {
  final id = ref.watch(premisesIdProvider);
  return Wallet.fromJson(await Api.i.cachedGet('/premises/$id/wallet'));
});

final ledgerProvider = FutureProvider.autoDispose<List<LedgerRow>>((ref) async {
  final id = ref.watch(premisesIdProvider);
  final j = await Api.i.cachedGet('/premises/$id/ledger');
  return (j['results'] as List).map((e) => LedgerRow.fromJson(e)).toList();
});

final seriesProvider = FutureProvider.autoDispose.family<Series, ({String id, String period})>((ref, a) async {
  final t = Stream<int>.periodic(const Duration(seconds: 30)).listen((_) => ref.invalidateSelf());
  ref.onDispose(t.cancel);
  return Series.fromJson(await Api.i.cachedGet('/storage-units/${a.id}/series?period=${a.period}'));
});

final categoriesProvider = FutureProvider.autoDispose<List<Category>>((ref) async {
  final raw = await Api.i.get('/storage-categories');
  return (raw as List).map((e) => Category.fromJson(e)).toList();
});

void refreshAll(WidgetRef ref) {
  ref.invalidate(homeProvider);
  ref.invalidate(unitsProvider);
  ref.invalidate(alertsProvider);
  ref.invalidate(walletProvider);
  ref.invalidate(ledgerProvider);
}
