import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_eco_bank/main.dart';
import 'package:aplikasi_eco_bank/screens/admin/admin_main_shell.dart';
import 'package:aplikasi_eco_bank/screens/admin_login_screen.dart';
import 'package:aplikasi_eco_bank/screens/warga/warga_main_shell.dart';
import 'package:aplikasi_eco_bank/screens/warga_login_screen.dart';

void main() {
  testWidgets('EcoBankApp opens WargaLoginScreen and navigates to WargaMainShell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EcoBankApp());

    expect(find.byType(WargaLoginScreen), findsOneWidget);
    expect(find.text('Masuk ke Akun Warga'), findsOneWidget);
    expect(find.text('Masuk sebagai Admin'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.byType(WargaMainShell), findsOneWidget);
  });

  testWidgets(
    'WargaLoginScreen navigates to AdminLoginScreen, back to WargaLoginScreen, and enters AdminMainShell',
    (WidgetTester tester) async {
      await tester.pumpWidget(const EcoBankApp());

      await tester.ensureVisible(find.text('Masuk sebagai Admin'));
      await tester.tap(find.text('Masuk sebagai Admin'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminLoginScreen), findsOneWidget);
      expect(find.text('Kembali ke Login Warga'), findsOneWidget);

      await tester.ensureVisible(find.text('Kembali ke Login Warga'));
      await tester.tap(find.text('Kembali ke Login Warga'));
      await tester.pumpAndSettle();

      expect(find.byType(WargaLoginScreen), findsOneWidget);

      await tester.ensureVisible(find.text('Masuk sebagai Admin'));
      await tester.tap(find.text('Masuk sebagai Admin'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminMainShell), findsOneWidget);
    },
  );
}
