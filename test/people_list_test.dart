import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/widgets/people_list.dart';

void main() {
  group('peopleSearchMatches', () {
    test('empty query matches everything', () {
      expect(peopleSearchMatches('', ['Ayesha Khan']), isTrue);
      expect(peopleSearchMatches('   ', [null]), isTrue);
    });

    test('matches name, email, class, roll and subject', () {
      expect(
        peopleSearchMatches('ayesha', ['Ayesha Khan', 'ayesha@school.edu']),
        isTrue,
      );
      expect(peopleSearchMatches('class 5', ['Ali', 'Class 5', '12']), isTrue);
      expect(peopleSearchMatches('roll 12', ['Ali', 'Roll 12']), isTrue);
      expect(peopleSearchMatches('maths', ['Sara', 'Mathematics']), isFalse);
      expect(
        peopleSearchMatches('mathematics', ['Sara', 'Mathematics']),
        isTrue,
      );
    });

    test('every token must match (AND search)', () {
      expect(
        peopleSearchMatches('ali class 5', ['Ali Raza', 'Class 5']),
        isTrue,
      );
      expect(
        peopleSearchMatches('ali class 6', ['Ali Raza', 'Class 5']),
        isFalse,
      );
    });

    test('ignores null fields and case', () {
      expect(peopleSearchMatches('KHAN', [null, 'Ayesha Khan']), isTrue);
    });
  });

  Future<void> pumpAt(WidgetTester tester, Size size, Widget child) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
    await tester.pump();
  }

  for (final width in [320.0, 390.0, 1200.0]) {
    testWidgets('person tile + search render without overflow at $width', (
      tester,
    ) async {
      var edited = false;
      await pumpAt(
        tester,
        Size(width, 800),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              PeopleSearchField(
                controller: TextEditingController(text: 'ayesha'),
                hintText: 'Search teachers...',
                query: 'ayesha',
                onChanged: (_) {},
                resultText: 'Showing 1 of 12 teachers',
              ),
              const SizedBox(height: 12),
              PersonTile(
                name: 'Ayesha Khan With A Very Long Name',
                meta: 'Class 5, Class 6, Class 7',
                pillLabel: 'Mathematics',
                pillIcon: Icons.calculate_rounded,
                onTap: () {},
                actions: [
                  PersonTileAction(
                    icon: Icons.edit_rounded,
                    tooltip: 'Edit teacher',
                    color: Colors.teal,
                    onTap: () => edited = true,
                  ),
                  PersonTileAction(
                    icon: Icons.delete_rounded,
                    tooltip: 'Delete teacher',
                    color: Colors.red,
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      expect(find.text('ayesha'), findsOneWidget);
      expect(find.text('Showing 1 of 12 teachers'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.edit_rounded));
      expect(edited, isTrue);
    });
  }

  testWidgets('search filters a people list live and clears', (tester) async {
    await pumpAt(tester, const Size(390, 800), const _Harness());
    expect(find.text('Ayesha Khan'), findsOneWidget);
    expect(find.text('Ali Raza'), findsOneWidget);
    expect(find.text('Showing 3 of 3 students'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'class 5');
    await tester.pump();
    expect(find.text('Ayesha Khan'), findsOneWidget);
    expect(find.text('Ali Raza'), findsOneWidget);
    expect(find.text('Sara Iqbal'), findsNothing);
    expect(find.text('Showing 2 of 3 students'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No students match your search'), findsOneWidget);
    expect(find.text('Showing 0 of 3 students'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(find.text('Sara Iqbal'), findsOneWidget);
    expect(find.text('Showing 3 of 3 students'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tiles form a multi-column grid on wide screens', (tester) async {
    await pumpAt(
      tester,
      const Size(1200, 800),
      const Padding(
        padding: EdgeInsets.all(16),
        child: ResponsivePeopleTiles(
          children: [
            PersonTile(name: 'One', meta: 'Class 1'),
            PersonTile(name: 'Two', meta: 'Class 2'),
            PersonTile(name: 'Three', meta: 'Class 3'),
          ],
        ),
      ),
    );
    final one = tester.getTopLeft(find.text('One'));
    final two = tester.getTopLeft(find.text('Two'));
    final three = tester.getTopLeft(find.text('Three'));
    // Same row, increasing x: a grid, not a single column.
    expect(two.dy, one.dy);
    expect(three.dy, one.dy);
    expect(two.dx, greaterThan(one.dx));
    expect(three.dx, greaterThan(two.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('tiles stack in one column on mobile', (tester) async {
    await pumpAt(
      tester,
      const Size(390, 800),
      const Padding(
        padding: EdgeInsets.all(14),
        child: ResponsivePeopleTiles(
          children: [
            PersonTile(name: 'One', meta: 'Class 1'),
            PersonTile(name: 'Two', meta: 'Class 2'),
          ],
        ),
      ),
    );
    final one = tester.getTopLeft(find.text('One'));
    final two = tester.getTopLeft(find.text('Two'));
    expect(two.dx, one.dx);
    expect(two.dy, greaterThan(one.dy));
    expect(tester.takeException(), isNull);
  });
}

class _Harness extends StatefulWidget {
  const _Harness();

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  final _controller = TextEditingController();
  String _query = '';

  static const _students = [
    ('Ayesha Khan', 'Class 5', '1'),
    ('Ali Raza', 'Class 5', '2'),
    ('Sara Iqbal', 'Class 6', '1'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _students
        .where((s) => peopleSearchMatches(_query, [s.$1, s.$2, 'Roll ${s.$3}']))
        .toList();
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          PeopleSearchField(
            controller: _controller,
            hintText: 'Search students...',
            query: _query,
            onChanged: (v) => setState(() => _query = v),
            resultText:
                'Showing ${visible.length} of ${_students.length} students',
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            const Text('No students match your search')
          else
            ResponsivePeopleTiles(
              children: [
                for (final s in visible)
                  PersonTile(name: s.$1, meta: 'Roll ${s.$3}', pillLabel: s.$2),
              ],
            ),
        ],
      ),
    );
  }
}
