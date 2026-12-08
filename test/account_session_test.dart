import 'dart:async';

import 'package:cosmokids/data/repositories/providers.dart';
import 'package:cosmokids/data/services/firestore_service.dart';
import 'package:cosmokids/domain/models/auth_identity.dart';
import 'package:cosmokids/ui/builder/view_models/builder_view_model.dart';
import 'package:cosmokids/ui/builder/widgets/builder_screen.dart';
import 'package:cosmokids/ui/leaderboard/view_models/leaderboard_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _SessionStore extends FirestoreService {
  final pendingLoad = Completer<FirestoreRecord?>();
  final pendingSave = Completer<String>();
  final boards = <StreamController<List<FirestoreRecord>>>[];

  @override
  Future<FirestoreRecord?> getUniverse(String uid, String id) => pendingLoad.future;

  @override
  Future<String> saveUniverse(String uid, String id, Map<String, dynamic> data) =>
      pendingSave.future;

  @override
  Stream<List<FirestoreRecord>> watchLeaderboard({int limit = 30}) {
    final board = StreamController<List<FirestoreRecord>>.broadcast();
    boards.add(board);
    return board.stream;
  }
}

void main() {
  late StreamController<AuthIdentity?> auth;
  late _SessionStore store;
  late ProviderContainer container;

  setUp(() {
    auth = StreamController<AuthIdentity?>.broadcast();
    store = _SessionStore();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authStateProvider.overrideWith((ref) => auth.stream),
        firebaseReadyProvider.overrideWithValue(true),
        firestoreServiceProvider.overrideWithValue(store),
      ],
    );
    // The app keeps this subscription alive across page changes.
    container.listen(builderViewModelProvider.notifier, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await auth.close();
    for (final board in store.boards) {
      await board.close();
    }
  });

  Future<void> changeUser(String? uid) async {
    auth.add(uid == null ? null : AuthIdentity(uid: uid));
    await Future<void>.delayed(Duration.zero);
    await container.pump();
  }

  test('visitor draft survives sign-in and private drafts clear on account changes', () async {
    await changeUser(null);
    final builder = container.read(builderViewModelProvider.notifier);
    builder.addPlanet();
    builder.rename('Visitor draft');
    await changeUser('alice');
    expect(container.read(builderViewModelProvider).title, 'Visitor draft');

    builder.rename('Private A');
    await changeUser('bob');
    expect(container.read(builderViewModelProvider).planets, isEmpty);
    expect(container.read(builderViewModelProvider).title, 'My Universe');
    builder.addPlanet();
    await changeUser(null);
    expect(container.read(builderViewModelProvider).planets, isEmpty);
  });

  test('old reads and writes cannot update a new session even for the same UID', () async {
    await changeUser('alice');
    final builder = container.read(builderViewModelProvider.notifier);
    builder.addPlanet();
    final load = builder.loadById('previous-document');
    final save = builder.saveToCloud('Private A');
    await changeUser(null);
    await changeUser('alice');
    builder.rename('Fresh draft');
    store.pendingLoad.complete(const FirestoreRecord('previous-document', {
      'title': 'Old title', 'planets': [],
    }));
    store.pendingSave.complete('old-saved-id');

    expect(await load, isNull);
    expect(await save, isNull);
    final current = container.read(builderViewModelProvider);
    expect(current.title, 'Fresh draft');
    expect(current.id, isEmpty);
    expect(current.planets, isEmpty);
  });

  testWidgets('an open builder clears its title field when the owner changes', (tester) async {
    // Bind the Firebase substitute and its subscriptions to the widget test clock.
    final sessions = StreamController<AuthIdentity?>.broadcast(sync: true);
    addTearDown(sessions.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [authStateProvider.overrideWith((ref) => sessions.stream)],
      child: const MaterialApp(home: Scaffold(body: BuilderScreen())),
    ));
    final app = ProviderScope.containerOf(tester.element(find.byType(BuilderScreen)));
    sessions.add(const AuthIdentity(uid: 'alice'));
    await tester.pump();
    await tester.pump();
    expect(app.read(signedInUidProvider), 'alice');
    final title = find.byType(TextField).first;
    await tester.enterText(title, 'Private title');
    expect(app.read(builderViewModelProvider).title, 'Private title');
    sessions.add(const AuthIdentity(uid: 'bob'));
    await tester.pump();
    await tester.pump();
    expect(app.read(signedInUidProvider), 'bob');
    expect(app.read(builderViewModelProvider).title, 'My Universe');
    expect(tester.widget<TextField>(title).controller!.text, 'My Universe');
    expect(find.text('Private title'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('leaderboard cancels at sign-out and recovers from an old listener error', () async {
    container.listen(leaderboardViewModelProvider, (_, _) {});
    await changeUser(null);
    expect(store.boards, isEmpty);
    await changeUser('alice');
    final first = store.boards.single;
    expect(first.hasListener, isTrue);
    final error = expectLater(container.read(leaderboardProvider.future), throwsStateError);
    first.addError(StateError('permissions changed'));
    await error;

    await changeUser(null);
    expect(first.hasListener, isFalse);
    expect(container.read(leaderboardViewModelProvider).entries.requireValue, isEmpty);
    await changeUser('bob');
    expect(store.boards, hasLength(2));
    final freshRows = container.read(leaderboardProvider.future);
    store.boards.last.add([const FirestoreRecord('bob', {'nickname': 'Comet', 'totalPoints': 50})]);
    expect((await freshRows).single.nickname, 'Comet');

    await changeUser('carol');
    expect(store.boards[1].hasListener, isFalse);
    expect(store.boards, hasLength(3));
    expect(store.boards.last.hasListener, isTrue);
  });
}
