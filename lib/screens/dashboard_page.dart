import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Color blue = Colors.blue.shade600;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F0FF), // Açık mavi
              Color(0xFFF8FBFF), // Daha beyaz ton
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),

                // 🔹 Hoş geldin
                Text(
                  "Hoş geldin, Mustafa 👋",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.blue.shade800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Tercih sürecine güçlü bir başlangıç yap!",
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                ),

                const SizedBox(height: 35),

                // 🔹 Kartlar
                Expanded(
                  child: ListView(
                    children: [
                      dashboardCard(
                        icon: Icons.school_rounded,
                        title: "Üniversite Ara",
                        color: blue,
                        onTap: () {},
                      ),
                      dashboardCard(
                        icon: Icons.compare_arrows_rounded,
                        title: "Bölüm Karşılaştır",
                        color: blue,
                        onTap: () {},
                      ),
                      dashboardCard(
                        icon: Icons.list_alt_rounded,
                        title: "Tercih Listesi",
                        color: blue,
                        onTap: () {},
                      ),

                      const SizedBox(height: 20),

                      // 🔹 Küçük öneri kartları
                      Text(
                        "Sana özel öneriler",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: blue,
                        ),
                      ),

                      const SizedBox(height: 14),

                      suggestionCard(
                        title: "Sıralamana uygun önerilen bölümler",
                        icon: Icons.star_rounded,
                      ),

                      suggestionCard(
                        title: "5 yıllık taban puan analizi",
                        icon: Icons.show_chart_rounded,
                      ),

                      suggestionCard(
                        title: "Favori üniversitelerin",
                        icon: Icons.favorite_rounded,
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 📌 Büyük dashboard kartı
  Widget dashboardCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(22),
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),

          // ➤ C stili: ince mavi çizgi + hafif gölge
          border: Border.all(color: color, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(width: 18),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.blue.shade900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📌 Küçük öneri kartı
  Widget suggestionCard({required String title, required IconData icon}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: Colors.blue.shade400, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.07),
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.blue.shade900,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
