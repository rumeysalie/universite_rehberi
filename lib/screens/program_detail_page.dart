import 'package:flutter/material.dart';

import '../models/program.dart';
import '../services/favorites_store.dart';

class ProgramDetailPage extends StatelessWidget {
  final Program program;

  const ProgramDetailPage({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final stats = [...program.stats]..sort((a, b) => b.year.compareTo(a.year));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Program Detayı"),
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: FavoritesStore.instance.ids,
            builder: (context, ids, _) {
              final isFav = ids.contains(program.id);
              return IconButton(
                tooltip: isFav ? "Favoriden çıkar" : "Favorilere ekle",
                icon: Icon(isFav ? Icons.star : Icons.star_border),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await FavoritesStore.instance.toggle(program.id);

                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        isFav
                            ? "Favorilerden kaldırıldı"
                            : "Favorilere eklendi",
                      ),
                      duration: const Duration(milliseconds: 900),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              program.department,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "${program.university} • ${program.city}",
              style: const TextStyle(color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(program.level),
                _chip(program.duration),
                _chip(program.type),
                _chip(program.field),
                _chip(program.eduType),
                _chip("Burs: ${program.scholarship}"),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "Yıllara Göre Veriler",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                itemCount: stats.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final s = stats[i];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${s.year}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Kontenjan: ${s.quota} • Yerleşen: ${s.placed}",
                                style: const TextStyle(
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "Sıra: ${s.baseRank}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Puan: ${s.baseScore.toStringAsFixed(1)}",
                              style: const TextStyle(color: Color(0xFF6B7280)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF374151),
        ),
      ),
    );
  }
}
