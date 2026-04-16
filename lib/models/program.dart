class YearStat {
  final int year;
  final int baseRank;
  final double baseScore;
  final int quota;
  final int placed;

  YearStat({
    required this.year,
    required this.baseRank,
    required this.baseScore,
    required this.quota,
    required this.placed,
  });

  factory YearStat.fromJson(Map<String, dynamic> json) {
    return YearStat(
      year: json["year"] as int,
      baseRank: json["baseRank"] as int,
      baseScore: (json["baseScore"] as num).toDouble(),
      quota: json["quota"] as int,
      placed: json["placed"] as int,
    );
  }
}

class Program {
  final String id;
  final String university;
  final String department;
  final String city;
  final String type; // Devlet / Vakif
  final String field; // SAY / EA / SOZ / DIL / TYT
  final String eduType; // Orgun / IO / Uzaktan vb.
  final String scholarship;
  final String level; // lisans / onlisans
  final String duration; // 4 Yillik / 2 Yillik
  final List<YearStat> stats;

  Program({
    required this.id,
    required this.university,
    required this.department,
    required this.city,
    required this.type,
    required this.field,
    required this.eduType,
    required this.scholarship,
    required this.level,
    required this.duration,
    required this.stats,
  });

  int? get latestBaseRank => stats.isEmpty
      ? null
      : ([...stats]..sort((a, b) => b.year.compareTo(a.year))).first.baseRank;

  factory Program.fromJson(Map<String, dynamic> json) {
    final statsJson = (json["stats"] as List<dynamic>? ?? []);
    return Program(
      id: json["id"] as String,
      university: json["university"] as String,
      department: json["department"] as String,
      city: json["city"] as String,
      type: json["type"] as String,
      field: json["field"] as String,
      eduType: json["eduType"] as String,
      scholarship: json["scholarship"] as String,
      level: (json["level"] as String?) ?? "bilinmiyor",
      duration: (json["duration"] as String?) ?? "",
      stats: statsJson
          .map((e) => YearStat.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
