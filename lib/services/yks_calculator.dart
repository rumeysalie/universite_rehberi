import '../models/program.dart';

enum YksScoreType { tyt, say, ea, soz, dil }

class YksInputs {
  final YksScoreType scoreType;
  final double turkish;
  final double social;
  final double math;
  final double science;
  final double aytMath;
  final double aytScience;
  final double aytLiterature;
  final double aytSocial;
  final double language;
  final double diplomaGrade;

  const YksInputs({
    required this.scoreType,
    required this.turkish,
    required this.social,
    required this.math,
    required this.science,
    required this.aytMath,
    required this.aytScience,
    required this.aytLiterature,
    required this.aytSocial,
    required this.language,
    required this.diplomaGrade,
  });
}

class NearbyProgram {
  final String university;
  final String department;
  final int rank;
  final double score;

  const NearbyProgram({
    required this.university,
    required this.department,
    required this.rank,
    required this.score,
  });
}

class YksEstimate {
  final double score;
  final int? estimatedRank;
  final List<NearbyProgram> nearbyPrograms;

  const YksEstimate({
    required this.score,
    required this.estimatedRank,
    required this.nearbyPrograms,
  });
}

class YksCalculatorService {
  static const Map<YksScoreType, String> scoreTypeLabels = {
    YksScoreType.tyt: 'TYT',
    YksScoreType.say: 'SAY',
    YksScoreType.ea: 'EA',
    YksScoreType.soz: 'SÖZ',
    YksScoreType.dil: 'DİL',
  };

  static YksEstimate calculate({
    required YksInputs inputs,
    required List<Program> programs,
  }) {
    final score = _calculateScore(inputs);
    final nearbyPrograms = _findNearbyPrograms(
      score: score,
      scoreType: inputs.scoreType,
      programs: programs,
    );

    return YksEstimate(
      score: score,
      estimatedRank: nearbyPrograms.isEmpty ? null : nearbyPrograms.first.rank,
      nearbyPrograms: nearbyPrograms,
    );
  }

  static double _calculateScore(YksInputs inputs) {
    final base = 100 + inputs.diplomaGrade.clamp(0, 100) * 0.6;
    final tytContribution =
        (inputs.turkish * 1.32) +
        (inputs.social * 1.36) +
        (inputs.math * 1.36) +
        (inputs.science * 1.36);

    switch (inputs.scoreType) {
      case YksScoreType.tyt:
        return (base + tytContribution).clamp(100, 500);
      case YksScoreType.say:
        return (base +
                tytContribution +
                (inputs.aytMath * 2.2) +
                (inputs.aytScience * 2.2))
            .clamp(100, 560);
      case YksScoreType.ea:
        return (base +
                tytContribution +
                (inputs.aytMath * 2.0) +
                (inputs.aytLiterature * 2.1))
            .clamp(100, 560);
      case YksScoreType.soz:
        return (base +
                tytContribution +
                (inputs.aytLiterature * 2.5) +
                (inputs.aytSocial * 1.7))
            .clamp(100, 560);
      case YksScoreType.dil:
        return (base + tytContribution + (inputs.language * 2.2)).clamp(
          100,
          560,
        );
    }
  }

  static List<NearbyProgram> _findNearbyPrograms({
    required double score,
    required YksScoreType scoreType,
    required List<Program> programs,
  }) {
    final targetField = scoreTypeLabels[scoreType]!;

    final candidates = <NearbyProgram>[];
    for (final program in programs) {
      if (program.field.toUpperCase() != targetField) {
        continue;
      }

      final latest = _latestStat(program);
      if (latest == null) {
        continue;
      }

      candidates.add(
        NearbyProgram(
          university: program.university,
          department: program.department,
          rank: latest.baseRank,
          score: latest.baseScore,
        ),
      );
    }

    candidates.sort(
      (a, b) => (a.score - score).abs().compareTo((b.score - score).abs()),
    );
    return candidates.take(3).toList();
  }

  static YearStat? _latestStat(Program program) {
    if (program.stats.isEmpty) return null;
    final stats = [...program.stats]..sort((a, b) => b.year.compareTo(a.year));
    return stats.first;
  }
}
