import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../service/approval_category_service.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  Map<String, dynamic>? overviewData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchOverview();
  }

  Future<void> fetchOverview() async {
    final service = ApprovalCategoryService();
    final data = await service.fetchApprovalOverview();

    if (data != null &&
        data['data'] != null &&
        data['data']['summary'] != null) {
      setState(() {
        overviewData = data['data']['summary'];
        isLoading = false;
      });
    } else {
      setState(() {
        overviewData = {'total': 0, 'waiting': 0, 'approved': 0};
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final startDate = DateTime(DateTime.now().year, 1, 1);
    final endDate = DateTime(DateTime.now().year, 12, 31);
    final dateFormat = DateFormat('dd MMMM yyyy');

    return Container(
      height: 170,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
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
                        value: (overviewData?['total'] ?? 0).toString(),
                        rotate: true,
                      ),
                      const SizedBox(width: 8),
                      _buildCard(
                        icon: Icons.circle,
                        iconColor: Colors.amber,
                        title: "Waiting",
                        value: (overviewData?['waiting'] ?? 0).toString(),
                      ),
                      const SizedBox(width: 8),
                      _buildCard(
                        icon: Icons.circle,
                        iconColor: Colors.green,
                        title: "Approved",
                        value: (overviewData?['approved'] ?? 0).toString(),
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
      child: SizedBox(
        height: 80,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.rotate(
                    angle: rotate ? -0.3 : 0,
                    child: Icon(icon, color: iconColor, size: 18),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
