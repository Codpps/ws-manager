import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    // tanggal awal & akhir tahun
    final startDate = DateTime(DateTime.now().year, 1, 1);
    final endDate = DateTime(DateTime.now().year, 12, 31);
    final dateFormat = DateFormat('dd MMMM yyyy');

    return Container(
      height: 170,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, // 🔹 background putih
        borderRadius: BorderRadius.circular(20), // 🔹 radius biar smooth
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05), // 🔹 efek shadow halus
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Total Approval",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Periode: ${dateFormat.format(startDate)} - ${dateFormat.format(endDate)}",
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              children: [
                _buildCard(
                  icon: Icons.credit_card,
                  iconColor: const Color(0xFF7A5AF8),
                  title: "Total",
                  value: "200",
                  rotate: true,
                ),
                const SizedBox(width: 8),
                _buildCard(
                  icon: Icons.circle,
                  iconColor: Colors.amber,
                  title: "Waiting",
                  value: "50",
                ),
                const SizedBox(width: 8),
                _buildCard(
                  icon: Icons.circle,
                  iconColor: Colors.green,
                  title: "Approved",
                  value: "50",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    bool rotate = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // icon + title di atas
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Transform.rotate(
                  angle: rotate ? -0.3 : 0,
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 6),
                Expanded(
                  // ⬅️ biar teks nggak overflow
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow
                        .ellipsis, // ⬅️ potong teks kalau kepanjangan
                    maxLines: 1, // ⬅️ hanya 1 baris
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // value di bawah rata kiri
            Text(
              value,
              style: const TextStyle(
                fontSize: 20, // 🔹 lebih besar biar tegas
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              textAlign: TextAlign.left,
            ),
          ],
        ),
      ),
    );
  }
}
