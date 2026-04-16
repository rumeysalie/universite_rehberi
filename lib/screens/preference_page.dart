import 'package:flutter/material.dart';

import '../models/program.dart';
import '../repository/asset_program_repository.dart';

class PreferencePage extends StatefulWidget {
  const PreferencePage({super.key});

  @override
  State<PreferencePage> createState() => _PreferencePageState();
}

class _PreferencePageState extends State<PreferencePage> {
  final repo = AssetProgramRepository.instance;

  int? userRank;
  final List<Program> selected = [];
  String q = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("24 Tercihlik Akıllı Liste"),
        actions: [
          IconButton(
            tooltip: "Başarı sırası gir",
            icon: const Icon(Icons.edit),
            onPressed: () => _askUserRank(context),
          ),
        ],
      ),
      body: FutureBuilder<List<Program>>(
        future: repo.getAllPrograms(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data!;
          final filtered = q.trim().isEmpty
              ? all
              : all.where((p) {
                  final s =
                      "${p.university} ${p.department} ${p.city} ${p.type} ${p.field}"
                          .toLowerCase();
                  return s.contains(q.toLowerCase());
                }).toList();

          return Column(
            children: [
              _TopBar(
                selectedCount: selected.length,
                userRank: userRank,
                onSearch: (v) => setState(() => q = v),
                onClearSelected: selected.isEmpty
                    ? null
                    : () => setState(() => selected.clear()),
              ),
              if (selected.isNotEmpty) ...[
                const SizedBox(height: 8),
                _SectionTitle(
                  title: "Tercih Listen (${selected.length}/24)",
                  subtitle: "Sürükleyerek sırala",
                ),
                Expanded(
                  flex: 5,
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    itemCount: selected.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = selected.removeAt(oldIndex);
                        selected.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, i) {
                      final p = selected[i];
                      return Card(
                        key: ValueKey(p.id),
                        color: Colors.white,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFDBEAFE),
                            child: Text(
                              "${i + 1}",
                              style: const TextStyle(
                                color: Color(0xFF1D4ED8),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            "${p.university} • ${p.department}",
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            "${p.city} • ${p.level} • ${p.duration} • ${p.type} • ${p.field} • Burs: ${p.scholarship}",
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
                              height: 1.3,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _RiskChip(
                                label: _riskLabel(p),
                                color: _riskColor(p),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: "Listeden çıkar",
                                icon: const Icon(Icons.close),
                                onPressed: () =>
                                    setState(() => selected.removeAt(i)),
                              ),
                              const Icon(Icons.drag_handle),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ] else ...[
                const SizedBox(height: 10),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    "Listene program eklemek için aşağıdan seçim yap.",
                    style: TextStyle(color: Color(0xFF6B7280)),
                  ),
                ),
                const SizedBox(height: 6),
                const Expanded(flex: 3, child: _EmptySelected()),
              ],
              const _SectionTitle(
                title: "Program Havuzu",
                subtitle: "Ara, incele ve listene ekle",
              ),
              Expanded(
                flex: 6,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final p = filtered[i];
                    final isAdded = selected.any((x) => x.id == p.id);

                    return Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        title: Text(
                          p.department,
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          "${p.university} • ${p.city} • ${p.level} • ${p.duration} • ${p.type} • ${p.field}",
                          style: const TextStyle(
                            color: Color(0xFF6B7280),
                            height: 1.3,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _RiskChip(
                              label: _riskLabel(p),
                              color: _riskColor(p),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: isAdded
                                  ? null
                                  : () {
                                      if (selected.length >= 24) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Tercih listesi 24 ile sınırlı.",
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      setState(() => selected.add(p));
                                    },
                              child: Text(isAdded ? "Eklendi" : "Ekle"),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: (i) {
          if (i == 0) Navigator.pushReplacementNamed(context, "/home");
          if (i == 2) Navigator.pushReplacementNamed(context, "/profile");
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Ana Sayfa"),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: "Tercih"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }

  String _riskLabel(Program p) {
    final br = p.latestBaseRank;
    if (userRank == null || br == null) return "—";
    final r = userRank!;
    if (r <= (br * 0.85).round()) return "Rahat";
    if (r <= (br * 1.05).round()) return "Sınırda";
    return "Riskli";
  }

  Color _riskColor(Program p) {
    final label = _riskLabel(p);
    if (label == "Rahat") return Colors.green;
    if (label == "Sınırda") return Colors.orange;
    if (label == "Riskli") return Colors.red;
    return Colors.grey;
  }

  Future<void> _askUserRank(BuildContext context) async {
    final controller = TextEditingController(text: userRank?.toString() ?? "");
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Başarı Sırası"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Örn: 25000"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("İptal"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Kaydet"),
          ),
        ],
      ),
    );

    if (ok == true) {
      final val = int.tryParse(controller.text.trim());
      setState(() => userRank = val);
    }
  }
}

class _TopBar extends StatelessWidget {
  final int selectedCount;
  final int? userRank;
  final ValueChanged<String> onSearch;
  final VoidCallback? onClearSelected;

  const _TopBar({
    required this.selectedCount,
    required this.userRank,
    required this.onSearch,
    required this.onClearSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Container(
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
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Seçili: $selectedCount/24",
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                Text(
                  userRank == null ? "Sıra: girilmedi" : "Sıra: $userRank",
                  style: const TextStyle(color: Color(0xFF6B7280)),
                ),
                const SizedBox(width: 8),
                if (onClearSelected != null)
                  TextButton(
                    onPressed: onClearSelected,
                    child: const Text("Temizle"),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              onChanged: onSearch,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Program havuzunda ara",
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
          ),
          Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280))),
        ],
      ),
    );
  }
}

class _RiskChip extends StatelessWidget {
  final String label;
  final Color color;

  const _RiskChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _EmptySelected extends StatelessWidget {
  const _EmptySelected();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.playlist_add, size: 64, color: Color(0xFF9CA3AF)),
          SizedBox(height: 12),
          Text(
            "Listen henüz boş",
            style: TextStyle(
              color: Color(0xFF111827),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
