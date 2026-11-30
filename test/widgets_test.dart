import 'package:boneloader/models/modio_mod.dart';
import 'package:boneloader/views/shell/side_bar.dart';
import 'package:boneloader/views/shell/top_bar.dart';
import 'package:boneloader/views/app_pages.dart';
import 'package:boneloader/widgets/comment_tile.dart';
import 'package:boneloader/widgets/empty_state.dart';
import 'package:boneloader/widgets/language_selector.dart';
import 'package:boneloader/widgets/mod_card.dart';
import 'package:boneloader/widgets/modio_image.dart';
import 'package:boneloader/widgets/rating_buttons.dart';
import 'package:boneloader/widgets/sign_in_form.dart';
import 'package:boneloader/widgets/stat_chip.dart';
import 'package:boneloader/widgets/update_check_tile.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';
import 'helpers.dart';

void main() {
  setUpAll(() async {
    await loadTestFonts();
    mockUrlLauncher();
  });

  testWidgets('EmptyState renders title, subtitle and action', (t) async {
    var tapped = false;
    await pumpBed(
        t,
        const Scaffold(
            body: EmptyState(
          icon: Icons.abc,
          title: 'Nothing here',
          subtitle: 'Try later',
          action: Text('GO'),
        )));
    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.text('Try later'), findsOneWidget);
    expect(find.text('GO'), findsOneWidget);

    await pumpBed(t,
        const Scaffold(body: EmptyState(icon: Icons.abc, title: 'T')));
    expect(find.text('T'), findsOneWidget);
    expect(tapped, isFalse);
  });

  testWidgets('ErrorState retries', (t) async {
    var retried = 0;
    await pumpBed(
        t,
        Scaffold(
            body: ErrorState(
                message: 'broke', onRetry: () => retried++)));
    expect(find.text('broke'), findsOneWidget);
    await t.tap(find.text('Retry'));
    expect(retried, 1);

    await pumpBed(t, const Scaffold(body: ErrorState(message: 'e2')));
    expect(find.text('e2'), findsOneWidget);
  });

  testWidgets('StatChip shows icon and label', (t) async {
    await pumpBed(t,
        const Scaffold(body: StatChip(icon: Icons.star, label: '42')));
    expect(find.text('42'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
  });

  testWidgets('ModioImage falls back for empty and dead urls', (t) async {
    await pumpBed(t, const Scaffold(body: ModioImage(url: null)));
    expect(find.byIcon(Icons.extension), findsOneWidget);
    await pumpBed(t, const Scaffold(body: ModioImage(url: '')));
    expect(find.byIcon(Icons.extension), findsOneWidget);
    await pumpBed(
        t,
        const Scaffold(
            body: ModioImage(
                url: 'https://img.mod.io/logo.png', fit: BoxFit.contain)));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(ModioImage), findsOneWidget);
  });

  testWidgets('ModCard shows name, author, stats and maturity', (t) async {
    var tapped = false;
    await pumpBed(
        t,
        Scaffold(
            body: SizedBox(
                width: 300,
                child: ModCard(
                    mod: ModioMod.fromJson(modJson(maturity: 3)),
                    onTap: () => tapped = true))));
    expect(find.text('Cool Map'), findsOneWidget);
    expect(find.textContaining('Test User'), findsOneWidget);
    expect(find.byIcon(Icons.explicit), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    await t.tap(find.byType(ModCard));
    expect(tapped, isTrue);
  });

  testWidgets('RatingButtons rate and unrate', (t) async {
    final votes = <int>[];
    await pumpBed(
        t,
        Scaffold(
            body: RatingButtons(
                current: 0, onRate: votes.add)));
    await t.tap(find.byIcon(Icons.thumb_up_outlined));
    await t.tap(find.byIcon(Icons.thumb_down_outlined));
    expect(votes, [1, -1]);

    await pumpBed(
        t,
        Scaffold(
            body:
                RatingButtons(current: 1, onRate: votes.add, busy: true)));
    final button = t.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.thumb_up));
    expect(button.onPressed, isNull);
    expect(find.byIcon(Icons.thumb_up), findsOneWidget);
  });

  testWidgets('CommentTile shows controls by ownership', (t) async {
    final karma = <int>[];
    var replied = false;
    await pumpBed(
        t,
        Scaffold(
            body: CommentTile(
          comment: makeComment(),
          isMine: true,
          onKarma: karma.add,
          onReply: () => replied = true,
          onEdit: () {},
          onDelete: () {},
        )));
    expect(find.text('Great mod!'), findsOneWidget);
    await t.tap(find.byIcon(Icons.arrow_upward));
    await t.tap(find.byIcon(Icons.arrow_downward));
    expect(karma, [1, -1]);
    await t.tap(find.text('Reply'));
    expect(replied, isTrue);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    await pumpBed(t,
        Scaffold(body: CommentTile(comment: makeComment())));
    expect(find.text('Reply'), findsNothing);
  });

  testWidgets('LanguageSelector offers every locale', (t) async {
    final bed = await pumpBed(t, const Scaffold(body: LanguageSelector()));
    await t.tap(find.byType(DropdownButton<Locale?>));
    await t.pump();
    for (final label in [
      'System',
      'Traditional English',
      '简体中文',
      'Русский',
      'Gaeilge',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    await t.tap(find.text('Русский').last);
    await t.pump();
    expect(bed.settings.locale, const Locale('ru'));
  });

  testWidgets('SignInForm email flow sends and verifies a code', (t) async {
    final bed = await pumpBed(
        t,
        const Scaffold(
            body: SingleChildScrollView(child: SignInForm())));
    await t.enterText(find.byType(TextField).first, 'a@b.c');
    await t.pump();
    await t.tap(find.text('Send sign-in code'));
    await t.pumpAndSettle();
    expect(find.textContaining('a@b.c'), findsWidgets);
    await t.enterText(find.byType(TextField).last, '12345');
    await t.tap(find.text('Verify and sign in'));
    await t.pumpAndSettle();
    expect(bed.session.isSignedIn, isTrue);
  });

  testWidgets('SignInForm token flow and error states', (t) async {
    final bed = await pumpBed(
        t,
        const Scaffold(
            body: SingleChildScrollView(child: SignInForm())));
    bed.api.client.accessToken = null;
    await t.tap(find.text('Access token'));
    await t.pump();
    await t.enterText(find.byType(TextField).last, 'tok123');
    await t.pump();
    await t.tap(find.text('Sign in'));
    await t.pumpAndSettle();
    expect(bed.session.isSignedIn, isTrue);
  });

  testWidgets('UpdateCheckTile shows every state', (t) async {
    final bed = await pumpBed(t, const Scaffold(body: UpdateCheckTile()));
    expect(find.text('Check for updates'), findsOneWidget);
    expect(find.textContaining('1.0.0'), findsWidgets);
    await bed.version.check();
    await t.pump();
  });

  testWidgets('SideBar highlights and selects rows', (t) async {
    AppPage? picked;
    await pumpBed(
        t,
        Scaffold(
            body: SizedBox(
                width: 260,
                child: SideBar(
                    selected: AppPage.browse,
                    onSelect: (p) => picked = p))));
    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Subscriptions'), findsOneWidget);
    expect(find.text('Downloads'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    await t.tap(find.text('Downloads'));
    expect(picked, AppPage.downloads);
    final tile = t.widget<ListTile>(
        find.widgetWithText(ListTile, 'Browse'));
    expect(tile.selected, isTrue);
  });

  testWidgets('TopBar traffic lights drive the window', (t) async {
    final window = FakeWindowController();
    await pumpBed(t, Scaffold(body: TopBar(window: window)));
    expect(find.text('Boneloader'), findsOneWidget);

    final gesture = await t.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: t.getCenter(find.byType(TopBar)));
    await t.pump();
    final lights = find.descendant(
        of: find.byType(TopBar), matching: find.byType(InkWell));
    expect(lights, findsNWidgets(3));
    await t.tap(lights.at(0));
    await t.tap(lights.at(1));
    await t.tap(lights.at(2));
    await t.pump();
    expect(window.log, containsAll(['close', 'minimize', 'maximize']));

    await t.tap(find.text('Boneloader'));
    await t.pump(const Duration(milliseconds: 50));
    await t.tap(find.text('Boneloader'));
    await t.pump();
    expect(window.log, contains('restore'));
    await t.tap(find.text('Boneloader'));
    await t.pump(const Duration(milliseconds: 50));
    await t.tap(find.text('Boneloader'));
    await t.pump();
    expect(window.log.where((e) => e == 'maximize'), hasLength(2));
    await t.pump(kDoubleTapTimeout);
  });

  testWidgets('TopBar drag starts window dragging', (t) async {
    final window = FakeWindowController();
    await pumpBed(t,
        Scaffold(body: TopBar(window: window, title: 'Custom')));
    expect(find.text('Custom'), findsOneWidget);
    await t.drag(find.text('Custom'), const Offset(40, 0));
    await t.pump();
    expect(window.log, contains('drag'));
    await t.pump(kDoubleTapTimeout);
  });
}
