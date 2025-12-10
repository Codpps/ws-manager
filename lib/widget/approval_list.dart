import 'package:flutter/material.dart';
import 'package:ws_manager/screen/list_documents.dart';
import '../service/approval_category_service.dart';

class ApprovalListWidget extends StatefulWidget {
  final double width;
  final double maxHeight;

  const ApprovalListWidget({
    Key? key,
    this.width = 360,
    this.maxHeight = 300,
  }) : super(key: key);

  @override
  State<ApprovalListWidget> createState() => _ApprovalListWidgetState();
}

class _ApprovalListWidgetState extends State<ApprovalListWidget> {
  List<Map<String, dynamic>> categories = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchApprovalData();
  }

  Future<void> fetchApprovalData() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final service = ApprovalCategoryService();
      final data = await service.fetchApprovalOverview();

      if (data != null &&
          data['data'] != null &&
          data['data']['categories'] != null) {
        final Map<String, dynamic> categoryMap =
            Map<String, dynamic>.from(data['data']['categories']);

        // ubah Map → List agar bisa di-loop
        final List<Map<String, dynamic>> list =
            categoryMap.entries.map((entry) {
          final value = entry.value ?? {};
          return {
            'name': entry.key,
            'label': value['label'] ?? entry.key,
            'waiting': value['waiting'] ?? 0,
            'approved': value['approved'] ?? 0,
          };
        }).toList();

        setState(() {
          categories = list;
          isLoading = false;
        });
      } else {
        setState(() {
          categories = [];
          errorMessage = 'No categories found';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  String formatName(String name) {
    if (name.isEmpty) return '';
    final formatted = name.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (match) => '${match.group(1)} ${match.group(2)}',
    );
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final sortedCategories = [...categories]
      ..sort((a, b) => (b['waiting'] ?? 0).compareTo(a['waiting'] ?? 0));

    return Container(
      width: widget.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? _buildErrorState()
              : _buildListView(sortedCategories),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.red, size: 40),
          const SizedBox(height: 8),
          Text(errorMessage, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: fetchApprovalData,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<Map<String, dynamic>> sortedCategories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Approval List',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'List Menu',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: widget.maxHeight,
          child: sortedCategories.isEmpty
              ? const Center(
                  child: Text(
                    'No approval data found',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: sortedCategories.length,
                  itemBuilder: (context, index) {
                    final item = sortedCategories[index];
                    final name = item['name'] ?? '';
                    final label = item['label'] ?? name;
                    final waiting = item['waiting'] ?? 0;

                    return GestureDetector(
                      onTap: () {
                        final formattedLabel = label.replaceAll(' ', '');
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ListDocuments(
                              label: formattedLabel,
                              status: 'Waiting_Approve',
                            ),
                          ),
                        );
                      },
                      child: _buildSideBySideBars(
                        context,
                        title: formatName(name),
                        waiting: waiting,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSideBySideBars(
    BuildContext context, {
    required String title,
    required int waiting,
  }) {
    final isWaiting = waiting > 0;
    final iconColor = isWaiting ? Colors.red : const Color(0xFF7983F2);
    final textColor = isWaiting ? Colors.red : const Color(0xFF7983F2);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF7983F2),
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Container(
            width: 70,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEBEBEB),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications,
                    color: iconColor,
                    size: 14,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  waiting.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
