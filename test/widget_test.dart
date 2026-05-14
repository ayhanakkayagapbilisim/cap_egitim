import 'package:cap_egitim/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> scrollToText(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    160,
    scrollable: find.byType(Scrollable).first,
  );
}

void main() {
  testWidgets('CAP renders role based login and owner dashboard', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1600));
    await tester.pumpWidget(const CapApp());

    expect(find.text('Giris tipini sec'), findsOneWidget);
    expect(find.text('Kurum Sahibi'), findsWidgets);
    expect(find.text('Ogretmen'), findsOneWidget);
    expect(find.text('Ogrenci'), findsOneWidget);
    expect(find.text('Veli'), findsOneWidget);
    expect(find.text('sahip@capdemo.com'), findsWidgets);
    expect(find.text('Sahip2026'), findsWidgets);

    await scrollToText(tester, 'Kurum Sahibi olarak giris yap');
    await tester.tap(find.text('Kurum Sahibi olarak giris yap'));
    await tester.pumpAndSettle();

    expect(find.text('Kurum performansi'), findsOneWidget);
    expect(find.text('550'), findsOneWidget);
    expect(find.text('Satis'), findsOneWidget);
    expect(find.byIcon(Icons.logout), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Kurum Sahibi bildirimleri'), findsOneWidget);
    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Demo teklifi hazirla'));
    await tester.pumpAndSettle();
    expect(find.textContaining('basarili'), findsOneWidget);
  });

  testWidgets('teacher, student and parent roles open their own panels', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1600));
    await tester.pumpWidget(const CapApp());

    await tester.tap(find.text('Ogretmen'));
    await tester.pumpAndSettle();
    await scrollToText(tester, 'Ogretmen olarak giris yap');
    await tester.tap(find.text('Ogretmen olarak giris yap'));
    await tester.pumpAndSettle();

    expect(find.text('Bugunku dersler'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ogrenci'));
    await tester.pumpAndSettle();
    await scrollToText(tester, 'Ogrenci olarak giris yap');
    await tester.tap(find.text('Ogrenci olarak giris yap'));
    await tester.pumpAndSettle();

    expect(find.text('Bugunku planin'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Veli'));
    await tester.pumpAndSettle();
    await scrollToText(tester, 'Veli olarak giris yap');
    await tester.tap(find.text('Veli olarak giris yap'));
    await tester.pumpAndSettle();

    expect(find.text('Cocugumun durumu'), findsOneWidget);
  });

  testWidgets('wrong credentials show a clear login warning', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1600));
    await tester.pumpWidget(const CapApp());

    await tester.enterText(find.byType(TextField).last, 'yanlis-sifre');
    await scrollToText(tester, 'Kurum Sahibi olarak giris yap');
    await tester.tap(find.text('Kurum Sahibi olarak giris yap'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Giris bilgileri hatali'), findsOneWidget);
    expect(find.text('Kurum performansi'), findsNothing);
  });

  testWidgets('typing yok sends an attendance notification to parent panel', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1600));
    await tester.pumpWidget(const CapApp());

    await tester.tap(find.text('Ogretmen'));
    await tester.pumpAndSettle();
    await scrollToText(tester, 'Ogretmen olarak giris yap');
    await tester.tap(find.text('Ogretmen olarak giris yap'));
    await tester.pumpAndSettle();

    expect(find.text('Canli yoklama ve veli bildirimi'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'yok');
    await tester.tap(find.text('Yoklamayi kaydet'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Veliye otomatik bildirim'), findsWidgets);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Veli'));
    await tester.pumpAndSettle();
    await scrollToText(tester, 'Veli olarak giris yap');
    await tester.tap(find.text('Veli olarak giris yap'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Ayse Demir bugun TYT Matematik'),
      findsOneWidget,
    );
  });
}
