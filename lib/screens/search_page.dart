import 'package:flutter/material.dart';

import '../repository/asset_program_repository.dart';
import 'program_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final repo = AssetProgramRepository.instance;
  String q = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    final initial = (args is Map && args["q"] is String)
        ? args["q"] as String
        : "";
    if (q.isEmpty && initial.isNotEmpty) {
      q = initial;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text("Arama")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: TextEditingController(text: q)
                ..selection = TextSelection.fromPosition(
                  TextPosition(offset: q.length),
                ),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Üniversite / bölüm / şehir",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => q = v),
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: repo.searchPrograms(q),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final results = snap.data!;
                if (results.isEmpty) {
                  return const Center(child: Text("Sonuç yok."));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final p = results[i];
                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        title: Text(
                          "${p.university} - ${p.department}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        subtitle: Text(
                          "${p.city} • ${p.type} • ${p.field}",
                          style: const TextStyle(color: Color(0xFF6B7280)),
                        ),
                        trailing: Text(
                          p.latestBaseRank == null
                              ? "-"
                              : "Sıra: ${p.latestBaseRank}",
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProgramDetailPage(program: p),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
