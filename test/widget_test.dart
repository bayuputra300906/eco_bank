import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_eco_bank/main.dart';
import 'package:aplikasi_eco_bank/screens/admin/admin_main_shell.dart';
import 'package:aplikasi_eco_bank/screens/admin_login_screen.dart';
import 'package:aplikasi_eco_bank/screens/warga/form_setor_screen.dart';
import 'package:aplikasi_eco_bank/screens/warga/warga_main_shell.dart';
import 'package:aplikasi_eco_bank/screens/warga_login_screen.dart';
import 'package:aplikasi_eco_bank/screens/warga_register_screen.dart';
import 'package:aplikasi_eco_bank/theme/app_theme.dart';

void main() {
  testWidgets(
    'EcoBankApp opens WargaLoginScreen with empty form and validates credentials',
    (WidgetTester tester) async {
      await tester.pumpWidget(const EcoBankApp());

      expect(find.byType(WargaLoginScreen), findsOneWidget);
      expect(find.text('Masuk ke Akun Warga'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsNothing);

      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Email dan kata sandi wajib diisi.'), findsOneWidget);
      expect(find.byType(WargaLoginScreen), findsOneWidget);
    },
  );

  testWidgets('WargaLoginScreen opens WargaRegisterScreen via Daftar akun', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EcoBankApp());

    await tester.ensureVisible(find.text('Daftar akun'));
    await tester.tap(find.text('Daftar akun'));
    await tester.pumpAndSettle();

    expect(find.byType(WargaRegisterScreen), findsOneWidget);
    expect(find.text('Daftar Akun Warga'), findsOneWidget);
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
      expect(find.text('Belum ada setoran sampah'), findsOneWidget);
    },
  );

  testWidgets(
    'WargaMainShell renders empty state with Rp 0 balance when no Firestore data',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const WargaMainShell(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WargaMainShell), findsOneWidget);
      expect(find.text('Saldo EcoBank'), findsOneWidget);
      expect(find.text('Rp 0'), findsWidgets);
      expect(find.text('Belum ada setoran sampah'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsNothing);
    },
  );

  testWidgets('FormSetorScreen starts empty and validates required fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const FormSetorScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rp 0'), findsOneWidget);

    await tester.ensureVisible(find.text('Kirim Pengajuan'));
    await tester.tap(find.text('Kirim Pengajuan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Silakan pilih jenis sampah terlebih dahulu.'),
      findsOneWidget,
    );
  });
}
