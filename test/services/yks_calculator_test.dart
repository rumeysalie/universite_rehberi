import 'package:flutter_test/flutter_test.dart';
import 'package:universite_rehberi/models/program.dart';
import 'package:universite_rehberi/services/yks_calculator.dart';

void main() {
  test('higher nets produce higher estimated score', () {
    final programs = [_sampleProgram()];

    final low = YksCalculatorService.calculate(
      inputs: const YksInputs(
        scoreType: YksScoreType.say,
        turkish: 15,
        social: 10,
        math: 10,
        science: 5,
        aytMath: 10,
        aytScience: 8,
        aytLiterature: 0,
        aytSocial: 0,
        language: 0,
        diplomaGrade: 75,
      ),
      programs: programs,
    );

    final high = YksCalculatorService.calculate(
      inputs: const YksInputs(
        scoreType: YksScoreType.say,
        turkish: 35,
        social: 18,
        math: 30,
        science: 18,
        aytMath: 32,
        aytScience: 26,
        aytLiterature: 0,
        aytSocial: 0,
        language: 0,
        diplomaGrade: 85,
      ),
      programs: programs,
    );

    expect(high.score, greaterThan(low.score));
  });

  test('returns nearby program rank for matching score type', () {
    final estimate = YksCalculatorService.calculate(
      inputs: const YksInputs(
        scoreType: YksScoreType.say,
        turkish: 30,
        social: 15,
        math: 25,
        science: 10,
        aytMath: 28,
        aytScience: 22,
        aytLiterature: 0,
        aytSocial: 0,
        language: 0,
        diplomaGrade: 85,
      ),
      programs: [_sampleProgram()],
    );

    expect(estimate.estimatedRank, 25000);
    expect(estimate.nearbyPrograms, isNotEmpty);
  });
}

Program _sampleProgram() {
  return Program(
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
  );
}
