import 'package:flutter/material.dart';

import '../models/program.dart';
import '../repository/asset_program_repository.dart';
import '../services/favorites_store.dart';
import 'program_detail_page.dart';

class UniversitiesPage extends StatefulWidget {
  const UniversitiesPage({super.key});

  @override
  State<UniversitiesPage> createState() => _UniversitiesPageState();
}

class _UniversitiesPageState extends State<UniversitiesPage> {
  final repo = AssetProgramRepository.instance;

  String qUni = "";
  String qDept = "";
  String? city;
  String? type;
  String? field;
  String? eduType;
  String? scholarship;
  String? level;

  List<Program> _results = [];
  bool _appliedOnce = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text("Universiteleri Filtrele")),
      body: FutureBuilder<List<Program>>(
        future: repo.getAllPrograms(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final all = snap.data!;
          final cities = _unique(all.map((e) => e.city)).toList()..sort();
          final types = _unique(all.map((e) => e.type)).toList()..sort();
          final fields = _unique(all.map((e) => e.field)).toList()..sort();
          final eduTypes = _unique(all.map((e) => e.eduType)).toList()..sort();
          final scholarships = _unique(all.map((e) => e.scholarship)).toList()
            ..sort();
          final levels = _unique(all.map((e) => e.level)).toList()..sort();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                child: _FilterCard(
                  qUni: qUni,
                  qDept: qDept,
                  city: city,
                  type: type,
                  field: field,
                  eduType: eduType,
                  scholarship: scholarship,
                  level: level,
                  cities: cities,
                  types: types,
                  fields: fields,
                  eduTypes: eduTypes,
                  scholarships: scholarships,
                  levels: levels,
                  onChange: (next) => setState(() {
                    qUni = next.qUni;
                    qDept = next.qDept;
                    city = next.city;
                    type = next.type;
                    field = next.field;
                    eduType = next.eduType;
                    scholarship = next.scholarship;
                    level = next.level;
                  }),
                  onClear: () => setState(() {
                    qUni = "";
                    qDept = "";
                    city = null;
                    type = null;
                    field = null;
                    eduType = null;
                    scholarship = null;
                    level = null;
                    _results = [];
                    _appliedOnce = false;
                  }),
                  onApply: () {
                    final res = _applyFilters(all);
                    setState(() {
                      _results = res;
                      _appliedOnce = true;
                    });
                  },
                ),
              ),
              Expanded(
                child: _appliedOnce
                    ? _ResultsList(programs: _results)
                    : const _HintBox(),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Program> _applyFilters(List<Program> all) {
    final uniQ = qUni.trim().toLowerCase();
    final deptQ = qDept.trim().toLowerCase();

    final filtered = all.where((p) {
      if (uniQ.isNotEmpty && !p.university.toLowerCase().contains(uniQ)) {
        return false;
      }
      if (deptQ.isNotEmpty && !p.department.toLowerCase().contains(deptQ)) {
        return false;
      }
      if (city != null && city!.isNotEmpty && p.city != city) return false;
      if (type != null && type!.isNotEmpty && p.type != type) return false;
      if (field != null && field!.isNotEmpty && p.field != field) return false;
      if (eduType != null && eduType!.isNotEmpty && p.eduType != eduType) {
        return false;
      }
      if (scholarship != null &&
          scholarship!.isNotEmpty &&
          p.scholarship != scholarship) {
        return false;
      }
      if (level != null && level!.isNotEmpty && p.level != level) {
        return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final c = a.department.compareTo(b.department);
      if (c != 0) return c;
      return a.university.compareTo(b.university);
    });

    return filtered;
  }

  Set<String> _unique(Iterable<String> xs) {
    final set = <String>{};
    for (final x in xs) {
      final v = x.trim();
      if (v.isNotEmpty) set.add(v);
    }
    return set;
  }
}

class _HintBox extends StatelessWidget {
  const _HintBox();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.filter_alt_outlined, size: 54, color: Color(0xFF9CA3AF)),
            SizedBox(height: 12),
            Text(
              "Filtrelerini sec ve Uygula",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Uygula butonuna basinca uygun programlar burada listelenecek.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  final List<Program> programs;
  const _ResultsList({required this.programs});

  @override
  Widget build(BuildContext context) {
    if (programs.isEmpty) {
      return const Center(
        child: Text(
          "Sonuc bulunamadi.",
          style: TextStyle(color: Color(0xFF6B7280)),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
      itemCount: programs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final p = programs[i];
        final latest = p.latestBaseRank;
        return _ProgramCard(program: p, latestRank: latest);
      },
    );
  }
}

class _ProgramCard extends StatelessWidget {
  final Program program;
  final int? latestRank;

  const _ProgramCard({required this.program, required this.latestRank});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProgramDetailPage(program: program),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      program.department,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      program.university,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF374151),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        program.city,
                        program.level,
                        program.duration,
                        program.type,
                        program.field,
                        program.eduType,
                        if (program.scholarship.isNotEmpty)
                          "Burs: ${program.scholarship}",
                        if (latestRank != null) "Sira: $latestRank",
                      ].join(" • "),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              ValueListenableBuilder<Set<String>>(
                valueListenable: FavoritesStore.instance.ids,
                builder: (context, ids, _) {
                  final isFav = ids.contains(program.id);
                  return IconButton(
                    tooltip: isFav ? "Favoriden cikar" : "Favorilere ekle",
                    onPressed: () => FavoritesStore.instance.toggle(program.id),
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : const Color(0xFF9CA3AF),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterState {
  final String qUni;
  final String qDept;
  final String? city;
  final String? type;
  final String? field;
  final String? eduType;
  final String? scholarship;
  final String? level;

  const _FilterState({
    required this.qUni,
    required this.qDept,
    required this.city,
    required this.type,
    required this.field,
    required this.eduType,
    required this.scholarship,
    required this.level,
  });
}

class _FilterCard extends StatelessWidget {
  final String qUni;
  final String qDept;
  final String? city;
  final String? type;
  final String? field;
  final String? eduType;
  final String? scholarship;
  final String? level;

  final List<String> cities;
  final List<String> types;
  final List<String> fields;
  final List<String> eduTypes;
  final List<String> scholarships;
  final List<String> levels;

  final ValueChanged<_FilterState> onChange;
  final VoidCallback onApply;
  final VoidCallback onClear;

  const _FilterCard({
    required this.qUni,
    required this.qDept,
    required this.city,
    required this.type,
    required this.field,
    required this.eduType,
    required this.scholarship,
    required this.level,
    required this.cities,
    required this.types,
    required this.fields,
    required this.eduTypes,
    required this.scholarships,
    required this.levels,
    required this.onChange,
    required this.onApply,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.tune, color: Color(0xFF374151)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    "Filtreler",
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(onPressed: onClear, child: const Text("Sifirla")),
              ],
            ),
            const SizedBox(height: 10),
            _TextField(
              label: "Universite adi",
              hint: "Orn: Hacettepe",
              value: qUni,
              onChanged: (v) => onChange(
                _FilterState(
                  qUni: v,
                  qDept: qDept,
                  city: city,
                  type: type,
                  field: field,
                  eduType: eduType,
                  scholarship: scholarship,
                  level: level,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _TextField(
              label: "Bolum adi",
              hint: "Orn: Bilgisayar Muhendisligi",
              value: qDept,
              onChanged: (v) => onChange(
                _FilterState(
                  qUni: qUni,
                  qDept: v,
                  city: city,
                  type: type,
                  field: field,
                  eduType: eduType,
                  scholarship: scholarship,
                  level: level,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Drop(
                    label: "Sehir",
                    value: city,
                    items: cities,
                    onChanged: (v) => onChange(
                      _FilterState(
                        qUni: qUni,
                        qDept: qDept,
                        city: v,
                        type: type,
                        field: field,
                        eduType: eduType,
                        scholarship: scholarship,
                        level: level,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Drop(
                    label: "Tur",
                    value: type,
                    items: types,
                    onChanged: (v) => onChange(
                      _FilterState(
                        qUni: qUni,
                        qDept: qDept,
                        city: city,
                        type: v,
                        field: field,
                        eduType: eduType,
                        scholarship: scholarship,
                        level: level,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Drop(
                    label: "Alan",
                    value: field,
                    items: fields,
                    onChanged: (v) => onChange(
                      _FilterState(
                        qUni: qUni,
                        qDept: qDept,
                        city: city,
                        type: type,
                        field: v,
                        eduType: eduType,
                        scholarship: scholarship,
                        level: level,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Drop(
                    label: "Ogretim",
                    value: eduType,
                    items: eduTypes,
                    onChanged: (v) => onChange(
                      _FilterState(
                        qUni: qUni,
                        qDept: qDept,
                        city: city,
                        type: type,
                        field: field,
                        eduType: v,
                        scholarship: scholarship,
                        level: level,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Drop(
                    label: "Burs",
                    value: scholarship,
                    items: scholarships,
                    onChanged: (v) => onChange(
                      _FilterState(
                        qUni: qUni,
                        qDept: qDept,
                        city: city,
                        type: type,
                        field: field,
                        eduType: eduType,
                        scholarship: v,
                        level: level,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Drop(
                    label: "Seviye",
                    value: level,
                    items: levels,
                    onChanged: (v) => onChange(
                      _FilterState(
                        qUni: qUni,
                        qDept: qDept,
                        city: city,
                        type: type,
                        field: field,
                        eduType: eduType,
                        scholarship: scholarship,
                        level: v,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: onApply,
                icon: const Icon(Icons.search),
                label: const Text("Uygula"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final String label;
  final String hint;
  final String value;
  final ValueChanged<String> onChanged;

  const _TextField({
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: TextEditingController(text: value)
        ..selection = TextSelection.fromPosition(
          TextPosition(offset: value.length),
        ),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _Drop extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _Drop({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: (value == null || value!.isEmpty) ? null : value,
      items: items
          .map(
            (e) => DropdownMenuItem<String>(
              value: e,
              child: Text(e, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
