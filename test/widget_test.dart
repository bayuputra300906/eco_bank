import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eco_bank/models/user_model.dart';
import 'package:eco_bank/screens/beranda_screen.dart';
import 'package:eco_bank/screens/riwayat_screen.dart';
import 'package:eco_bank/screens/setor_screen.dart';

void main() {
  test('UserModel.fromMap dan toMap memetakan field dengan benar', () {
    final model = UserModel.fromMap(<String, dynamic>{
      'uid': 'uid-123',
      'nama': 'Bayu',
      'email': 'bayu@example.com',
      'saldo': 0,
    });

    expect(model.uid, 'uid-123');
    expect(model.nama, 'Bayu');
    expect(model.email, 'bayu@example.com');
    expect(model.saldo, 0);

    final map = model.toMap();
    expect(map['uid'], 'uid-123');
    expect(map['nama'], 'Bayu');
    expect(map['email'], 'bayu@example.com');
    expect(map['saldo'], 0);
  });

  testWidgets('Halaman placeholder EcoBank tampil tanpa error', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: BerandaScreen()),
    );
    expect(find.text('Halaman Beranda'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: SetorScreen()),
    );
    expect(find.text('Halaman Setor Sampah'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: RiwayatScreen()),
    );
    expect(find.text('Halaman Riwayat'), findsOneWidget);
  });
}
