import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universite_rehberi/models/program.dart';
import 'package:universite_rehberi/repository/program_repository.dart';
import 'package:universite_rehberi/screens/yks_calculator_page.dart';

void main() {
  testWidgets('YKS calculator shows estimated result', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: YksCalculatorPage(repository: _FakeProgramRepository()),
      ),
    );

    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Türkçe'), '30');
    await tester.enterText(find.widgetWithText(TextFormField, 'Sosyal'), '15');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Matematik'),
      '25',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Fen'), '10');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'AYT Matematik'),
      '28',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'AYT Fen'), '22');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Diploma notu (0-100)'),
      '85',
    );

    await tester.ensureVisible(find.text('Hesapla'));
    await tester.tap(find.text('Hesapla'));
    await tester.pumpAndSettle();

    expect(find.text('Tahmini Sonuç'), findsOneWidget);
    expect(find.textContaining('Tahmini puan'), findsOneWidget);
    expect(find.textContaining('Başarı sırası:'), findsOneWidget);
  });
}

class _FakeProgramRepository implements ProgramRepository {
  final List<Program> _programs = [
    Program(
      id: '1',
      university: 'Test Üniversitesi',
      department: 'Bilgisayar Mühendisliği',
      city: 'Ankara',
      type: 'Devlet',
      field: 'SAY',
      eduType: 'Örgün',
      scholarship: 'Yok',
      level: 'lisans',
      duration: '4 Yıllık',
      stats: [
        YearStat(
          year: 2025,
          baseRank: 25000,
          baseScore: 420.0,
          quota: 80,
          placed: 80,
        ),
      ],
    ),
  ];

  @override
  Future<List<Program>> getAllPrograms() async => _programs;

  @override
  Future<List<String>> getDepartments() async => ['Bilgisayar Mühendisliği'];

  @override
  Future<Program?> getProgramById(String id) async => _programs.first;

  @override
  Future<List<Program>> getProgramsByDepartment(String department) async =>
      _programs;

  @override
  Future<List<Program>> getProgramsByUniversity(String university) async =>
      _programs;

  @override
  Future<List<String>> getUniversities() async => ['Test Üniversitesi'];

  @override
  Future<List<Program>> searchPrograms(String query) async => _programs;
}
