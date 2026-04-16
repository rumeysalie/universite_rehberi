import 'package:flutter/material.dart';

import '../models/program.dart';
import '../repository/asset_program_repository.dart';

class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  final _repo = AssetProgramRepository.instance;
  final List<Program> _selected = [];

  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Program Karsilastir'),
        actions: [
          if (_selected.isNotEmpty)
            TextButton(
              onPressed: () => setState(_selected.clear),
              child: const Text('Temizle'),
            ),
        ],
      ),
      body: FutureBuilder<List<Program>>(
        future: _repo.getAllPrograms(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allPrograms = snapshot.data!;
          final filtered = _filterPrograms(allPrograms);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Universite, bolum veya sehir ara',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _SelectionSummary(
                  selectedCount: _selected.length,
                  onClear: _selected.isEmpty
                      ? null
                      : () => setState(_selected.clear),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    if (_selected.isNotEmpty) ...[
                      const _SectionTitle(
                        title: 'Secilen Programlar',
                        subtitle: 'En az 2 program secerek karsilastir',
                      ),
                      const SizedBox(height: 12),
                      ..._selected.map(
                        (program) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _SelectedProgramCard(
                            program: program,
                            latestStat: _latestStat(program),
                            onRemove: () => setState(() {
                              _selected.removeWhere(
                                (item) => item.id == program.id,
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ComparisonPanel(programs: _selected),
                      const SizedBox(height: 24),
                    ],
                    const _SectionTitle(
                      title: 'Program Havuzu',
                      subtitle: 'Karsilastirmak icin program ekle',
                    ),
                    const SizedBox(height: 12),
                    if (filtered.isEmpty)
                      const _EmptyState(
                        icon: Icons.search_off,
                        title: 'Eslesen program bulunamadi',
                        message: 'Arama ifadesini degistirip tekrar dene.',
                      )
                    else
                      ...filtered.map(
                        (program) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ProgramPoolCard(
                            program: program,
                            latestStat: _latestStat(program),
                            isSelected: _selected.any(
                              (item) => item.id == program.id,
                            ),
                            canAddMore: _selected.length < 3,
                            onToggle: () => setState(() {
                              final isSelected = _selected.any(
                                (item) => item.id == program.id,
                              );
                              if (isSelected) {
                                _selected.removeWhere(
                                  (item) => item.id == program.id,
                                );
                                return;
                              }
                              if (_selected.length >= 3) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Ayni anda en fazla 3 program karsilastirabilirsin.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              _selected.add(program);
                            }),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Program> _filterPrograms(List<Program> allPrograms) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return [...allPrograms]..sort(_comparePrograms);
    }

    final filtered = allPrograms.where((program) {
      final haystack = [
        program.university,
        program.department,
        program.city,
        program.field,
        program.type,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();

    filtered.sort(_comparePrograms);
    return filtered;
  }

  int _comparePrograms(Program a, Program b) {
    final byDepartment = a.department.compareTo(b.department);
    if (byDepartment != 0) return byDepartment;
    return a.university.compareTo(b.university);
  }

  YearStat? _latestStat(Program program) {
    if (program.stats.isEmpty) return null;
    final stats = [...program.stats]..sort((a, b) => b.year.compareTo(a.year));
    return stats.first;
  }
}

class _SelectionSummary extends StatelessWidget {
  final int selectedCount;
  final VoidCallback? onClear;

  const _SelectionSummary({required this.selectedCount, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.compare_arrows, color: Color(0xFF2563EB)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Secili program: $selectedCount/3',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ),
          if (onClear != null)
            TextButton(onPressed: onClear, child: const Text('Secimi sil')),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280))),
      ],
    );
  }
}

class _SelectedProgramCard extends StatelessWidget {
  final Program program;
  final YearStat? latestStat;
  final VoidCallback onRemove;

  const _SelectedProgramCard({
    required this.program,
    required this.latestStat,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  program.department,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close),
                tooltip: 'Listeden cikar',
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${program.university} • ${program.city}',
            style: const TextStyle(
              color: Color(0xFF374151),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(program.level),
              _chip(program.duration),
              _chip(program.field),
              _chip(program.type),
              _chip(program.eduType),
              _chip('Burs: ${program.scholarship}'),
              if (latestStat != null)
                _chip('Son sira: ${latestStat!.baseRank}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF374151),
        ),
      ),
    );
  }
}

class _ProgramPoolCard extends StatelessWidget {
  final Program program;
  final YearStat? latestStat;
  final bool isSelected;
  final bool canAddMore;
  final VoidCallback onToggle;

  const _ProgramPoolCard({
    required this.program,
    required this.latestStat,
    required this.isSelected,
    required this.canAddMore,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  program.department,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  program.university,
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
                    if (latestStat != null) 'Sira: ${latestStat!.baseRank}',
                  ].join(' • '),
                  style: const TextStyle(color: Color(0xFF6B7280), height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: isSelected || canAddMore ? onToggle : null,
            child: Text(isSelected ? 'Cikar' : 'Ekle'),
          ),
        ],
      ),
    );
  }
}

class _ComparisonPanel extends StatelessWidget {
  final List<Program> programs;

  const _ComparisonPanel({required this.programs});

  @override
  Widget build(BuildContext context) {
    if (programs.length < 2) {
      return const _EmptyState(
        icon: Icons.balance,
        title: 'Karsilastirma icin en az 2 program sec',
        message: 'Secilen programlar burada yan yana gorunecek.',
      );
    }

    final years =
        programs
            .expand((program) => program.stats.map((stat) => stat.year))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          title: 'Karsilastirma Ozeti',
          subtitle: 'Son veriler ve yillik istatistikler',
        ),
        const SizedBox(height: 12),
        _SummaryTable(programs: programs),
        const SizedBox(height: 16),
        ...years.map(
          (year) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _YearComparisonCard(year: year, programs: programs),
          ),
        ),
      ],
    );
  }
}

class _SummaryTable extends StatelessWidget {
  final List<Program> programs;

  const _SummaryTable({required this.programs});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _SummaryRow(
            label: 'Universite',
            values: programs.map((program) => program.university).toList(),
          ),
          _SummaryRow(
            label: 'Bolum',
            values: programs.map((program) => program.department).toList(),
          ),
          _SummaryRow(
            label: 'Sehir',
            values: programs.map((program) => program.city).toList(),
          ),
          _SummaryRow(
            label: 'Seviye',
            values: programs.map((program) => program.level).toList(),
          ),
          _SummaryRow(
            label: 'Sure',
            values: programs.map((program) => program.duration).toList(),
          ),
          _SummaryRow(
            label: 'Alan',
            values: programs.map((program) => program.field).toList(),
          ),
          _SummaryRow(
            label: 'Ogretim',
            values: programs.map((program) => program.eduType).toList(),
          ),
          _SummaryRow(
            label: 'Burs',
            values: programs.map((program) => program.scholarship).toList(),
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final List<String> values;
  final bool isLast;

  const _SummaryRow({
    required this.label,
    required this.values,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 8),
          ...values.map(
            (value) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _YearComparisonCard extends StatelessWidget {
  final int year;
  final List<Program> programs;

  const _YearComparisonCard({required this.year, required this.programs});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$year verileri',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          ...programs.map((program) {
            final stat = _findYearStat(program, year);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${program.university} • ${program.department}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (stat == null)
                    const Text(
                      'Bu yil icin veri yok.',
                      style: TextStyle(color: Color(0xFF9CA3AF)),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _metricChip('Taban sira', stat.baseRank.toString()),
                        _metricChip(
                          'Taban puan',
                          stat.baseScore.toStringAsFixed(1),
                        ),
                        _metricChip('Kontenjan', stat.quota.toString()),
                        _metricChip('Yerlesen', stat.placed.toString()),
                      ],
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  YearStat? _findYearStat(Program program, int year) {
    for (final stat in program.stats) {
      if (stat.year == year) return stat;
    }
    return null;
  }

  Widget _metricChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF374151),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 44, color: const Color(0xFF9CA3AF)),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }
}
