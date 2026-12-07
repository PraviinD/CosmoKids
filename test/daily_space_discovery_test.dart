import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cosmokids/data/repositories/space_discovery_repository.dart';
import 'package:cosmokids/ui/home/widgets/daily_discovery_card.dart';

void main() {
  const repository = SpaceDiscoveryRepository();

  test('all discoveries have unique IDs, real categories and learning levels', () {
    final entries = repository.all();
    expect(entries.length, greaterThanOrEqualTo(30));
    expect(entries.map((item) => item.id).toSet().length, entries.length);
    final categories = entries.map((item) => item.category).toSet();
    for (final category in ['Planet','Moon','Comet','Star','Galaxy','Nebula',
      'Dwarf planet','Asteroid','Black hole']) {
      expect(categories, contains(category));
    }
    for (final item in entries) {
      expect(item.juniorDescription, isNotEmpty);
      expect(item.explorerDescription, isNotEmpty);
      expect(item.sourceUrl, startsWith('https://'));
      expect(repository.byId(item.id), same(item));
    }
    expect(repository.byId('not-an-object'), isNull);
  });

  test('the same date always selects the same discovery', () {
    final morning = DateTime(2026, 12, 6, 0, 1);
    final evening = DateTime(2026, 12, 6, 23, 59);
    expect(repository.forDate(morning).id, repository.forDate(evening).id);
  });

  test('consecutive dates have different discoveries and varied categories', () {
    final days = [for (var i = 0; i < 40; i++) DateTime(2026, 12, 1 + i)];
    final objects = days.map(repository.forDate).toList();
    for (var i = 1; i < objects.length; i++) {
      expect(objects[i].id, isNot(objects[i - 1].id));
    }
    expect(objects.map((entry) => entry.category).toSet().length, greaterThan(5));
  });

  test('rotation remains stable across daylight-saving offset changes', () {
    // Compare calendar dates, not a difference in local clock hours.
    expect(repository.indexForDate(DateTime(2026, 3, 8, 0, 30)),
        repository.indexForDate(DateTime(2026, 3, 8, 23, 30)));
  });

  for (final width in [310.0, 353.0, 410.0]) {
    testWidgets('featured card button remains visible at $width px', (tester) async {
      var tapped = false;
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(
        child: SizedBox(width: width, child: DailyDiscoveryCard(
          item: repository.all().first,
          onDiscover: () => tapped = true,
        )),
      ))));
      expect(tester.takeException(), isNull);
      expect(find.text('Discover more'), findsOneWidget);
      await tester.ensureVisible(find.text('Discover more'));
      await tester.tap(find.text('Discover more'));
      expect(tapped, isTrue);
    });
  }
}
