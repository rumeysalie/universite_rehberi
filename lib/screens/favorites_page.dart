import 'package:flutter/material.dart';

import '../models/program.dart';
import '../repository/asset_program_repository.dart';
import '../services/favorites_store.dart';
import 'program_detail_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  static const Color bg = Color(0xFFF5F7FA);

  @override
  Widget build(BuildContext context) {
    final repo = AssetProgramRepository.instance;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(title: const Text("Favoriler")),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: FavoritesStore.instance.ids,
        builder: (context, ids, _) {
          if (ids.isEmpty) {
            return const _EmptyFavorites();
          }

          return FutureBuilder<List<Program>>(
            future: repo.getAllPrograms(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snap.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      "Veri yüklenirken hata oluştu:\n${snap.error}",
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              if (!snap.hasData) {
                return const Center(child: Text("Veri bulunamadı."));
              }

              final all = snap.data!;
              final favs = all.where((p) => ids.contains(p.id)).toList()
                ..sort((a, b) {
                  final c = a.department.compareTo(b.department);
                  if (c != 0) return c;
                  return a.university.compareTo(b.university);
                });

              if (favs.isEmpty) {
                return const _EmptyFavorites();
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                itemCount: favs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final p = favs[i];
                  final latest = p.latestBaseRank;

                  return _FavCard(
                    title: p.department,
                    subtitle1: p.university,
                    subtitle2: [
                      p.city,
                      p.level,
                      p.duration,
                      p.type,
                      p.field,
                      p.eduType,
                      if (p.scholarship.isNotEmpty) "Burs: ${p.scholarship}",
                      if (latest != null) "Sıra: $latest",
                    ].join(" • "),
                    isFav: true,
                    onToggle: () => FavoritesStore.instance.toggle(p.id),
                    onOpen: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProgramDetailPage(program: p),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _FavCard extends StatelessWidget {
  final String title;
  final String subtitle1;
  final String subtitle2;
  final bool isFav;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  const _FavCard({
    required this.title,
    required this.subtitle1,
    required this.subtitle2,
    required this.isFav,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onOpen,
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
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
                        subtitle1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF374151),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle2,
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
                const SizedBox(width: 6),
                IconButton(
                  onPressed: onToggle,
                  tooltip: isFav ? "Favoriden çıkar" : "Favorilere ekle",
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : const Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 54, color: Color(0xFF9CA3AF)),
            SizedBox(height: 12),
            Text(
              "Henüz favorin yok",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Bölüm ve üniversite listelerinden kalbe basarak favori ekleyebilirsin.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }
}
