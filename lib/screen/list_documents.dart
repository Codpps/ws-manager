import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ws_manager/model/document_model.dart';
import 'package:ws_manager/service/list_document_service.dart';
import 'package:ws_manager/widget/bottom_navigation.dart';
import 'package:ws_manager/screen/home.dart';
import 'package:ws_manager/screen/approval_category.dart';
import 'package:ws_manager/widget/document_skeleton.dart';

class ListDocuments extends StatefulWidget {
  final String label;
  final String status;

  const ListDocuments({
    super.key,
    required this.label,
    required this.status,
  });

  @override
  State<ListDocuments> createState() => _ListDocumentsState();
}

class _ListDocumentsState extends State<ListDocuments> {
  final ListDocumentService _service = ListDocumentService();
  late Future<DocumentResponse?> _futureDocuments;

  DateTime startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime endDate = DateTime.now();
  late String status;
  bool isDownloading = false;

  final dateFormat = DateFormat("yyyy-MM-dd");

  // Hanya 2 status yang ditampilkan
  final Map<String, String> statusOptions = {
    'Waiting Approve': 'Waiting_Approve',
    'Approved': 'Approved',
  };

  @override
  void initState() {
    super.initState();
    status = widget.status;
    _loadDocuments();
  }

  void _loadDocuments() {
    setState(() {
      _futureDocuments = _service
          .fetchDocuments(
        label: widget.label,
        status: status,
      )
          .then((response) {
        return DocumentResponse.fromJson(response ?? {});
      }).catchError((_) => null);
    });
  }

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
        _loadDocuments();
      });
    }
  }

  void _showResultMessage(String message, {bool success = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _approveDoc(String id) async {
    final res = await _service.approveDocument(
      label: widget.label,
      id: id,
      context: context,
    );

    if (res != null && res['success'] == true) {
      _showResultMessage('Berhasil Approve Dokumen!');
      _loadDocuments();
    } else {
      _showResultMessage('Gagal Approve Dokumen', success: false);
    }
  }

  Future<void> _rejectDoc(String id) async {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Alasan Reject"),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: "Masukkan alasan reject",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Alasan reject harus diisi')),
                );
                return;
              }
              Navigator.pop(ctx);
              final res = await _service.rejectDocument(
                label: widget.label,
                id: id,
                ketReject: controller.text,
                context: context,
              );
              if (res != null && res['success'] == true) {
                _showResultMessage('Dokumen berhasil di-reject');
                _loadDocuments();
              } else {
                _showResultMessage('Gagal reject dokumen', success: false);
              }
            },
            child: const Text("Kirim"),
          ),
        ],
      ),
    );
  }

  Future<void> _reviseDoc(String id) async {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Keterangan Revisi"),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: "Masukkan catatan revisi",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(
                      content: Text('Keterangan revisi harus diisi')),
                );
                return;
              }
              Navigator.pop(ctx);
              final res = await _service.reviseDocument(
                label: widget.label,
                id: id,
                ketRevise: controller.text,
                context: context,
              );
              if (res != null && res['success'] == true) {
                _showResultMessage('Revisi berhasil dikirim');
                _loadDocuments();
              } else {
                _showResultMessage('Gagal mengirim revisi', success: false);
              }
            },
            child: const Text("Kirim"),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadAndOpenPDF(String id) async {
    if (isDownloading) return;

    setState(() => isDownloading = true);
    _showResultMessage('⏳ Mengunduh PDF...', success: true);

    try {
      final filePath = await _service.downloadAndSavePDF(
        context: context,
        label: widget.label,
        id: id,
      );

      if (filePath != null) {
        _showResultMessage('PDF berhasil diunduh!');
        await _service.openPDF(context, widget.label, id);
      }
    } finally {
      setState(() => isDownloading = false);
    }
  }

  Future<void> _viewPDF(String id) async {
    await _service.openPDF(context, widget.label, id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          // HEADER
          Container(
            height: 180,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF7A5AF8),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${widget.label} Approval",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 22,
                                  color: Colors.white,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "List approval documents",
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                  color: Color(0xFFD9D6FE),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
          _buildFilterBar(),
          const SizedBox(height: 10),

          // LIST DOKUMEN
          Expanded(
            child: FutureBuilder<DocumentResponse?>(
              future: _futureDocuments,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const DocumentSkeletonList();
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final data = snapshot.data;

                if (data == null || !data.success || data.data.isEmpty) {
                  return const Center(
                    child: Text(
                      "Tidak ada data ditemukan",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                final documents = data.data;

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: documents.length,
                    itemBuilder: (context, index) {
                      final doc = documents[index];
                      return _buildDocumentCard(doc);
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
      bottomNavigationBar: BottomNavigation(
        initialIndex: 1,
        onTap: (i) {
          if (i == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (i == 1 || i == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ApprovalCategory()),
            );
          }
        },
      ),
    );
  }

  Widget _buildDocumentCard(Document doc) {
    final isApproved = status == 'Approved';
    final isWaitingApprove = status == 'Waiting_Approve';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  doc.no,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Color(0xFF424242),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              // Status dengan lingkaran warna
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Lingkaran warna status
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isWaitingApprove ? Colors.orange : Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isWaitingApprove ? 'Waiting Approve' : 'Approved',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        letterSpacing: -0.5,
                        color: isWaitingApprove ? Colors.orange : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),
          const Text("Customer",
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey)),
          const SizedBox(height: 2),
          Text(doc.customer,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87),
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Text("Rp.${doc.total}",
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2E7D32))),
          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              const Text("Created",
                  style: TextStyle(fontSize: 9, color: Colors.grey)),
              const SizedBox(width: 4),
              Text(doc.createdTime,
                  style: const TextStyle(
                      fontSize: 9,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.check_circle, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              const Text("Approved",
                  style: TextStyle(fontSize: 9, color: Colors.grey)),
              const SizedBox(width: 4),
              Text(doc.userApproved ?? "-",
                  style: const TextStyle(
                      fontSize: 9,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 12),

          // Action buttons
          Row(
            children: [
              _buildActionButton(
                isApproved ? "Approved" : "Approve",
                isApproved ? Colors.grey.shade400 : Colors.green,
                isApproved ? () {} : () => _approveDoc(doc.id),
                enabled: !isApproved,
              ),
              const SizedBox(width: 6),
              _buildActionButton(
                "Revisi",
                isApproved
                    ? Colors.grey.shade400
                    : const Color.fromARGB(255, 255, 175, 56),
                isApproved ? () {} : () => _reviseDoc(doc.id),
                enabled: !isApproved,
              ),
              const SizedBox(width: 6),
              _buildActionButton(
                "Reject",
                isApproved ? Colors.grey.shade400 : Colors.red,
                isApproved ? () {} : () => _rejectDoc(doc.id),
                enabled: !isApproved,
              ),
              const Spacer(),
              // View button
              GestureDetector(
                onTap: () => _viewPDF(doc.id),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.visibility,
                      size: 14, color: Colors.blue),
                ),
              ),
              const SizedBox(width: 6),
              // Download button
              GestureDetector(
                onTap: isDownloading ? null : () => _downloadAndOpenPDF(doc.id),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isDownloading
                        ? Colors.grey.shade300
                        : Colors.green.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: isDownloading
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download,
                          size: 14, color: Colors.green),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, Color color, VoidCallback onTap,
      {bool enabled = true}) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 70,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 45,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF7A5AF8)),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _pickDate(context, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today,
                      size: 13, color: Colors.black54),
                  const SizedBox(width: 2),
                  Text(dateFormat.format(startDate),
                      style: const TextStyle(fontSize: 10)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 5),
          const Text("Sd",
              style: TextStyle(fontSize: 8, fontWeight: FontWeight.w500)),
          const SizedBox(width: 5),
          GestureDetector(
            onTap: () => _pickDate(context, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today,
                      size: 13, color: Colors.black54),
                  const SizedBox(width: 2),
                  Text(dateFormat.format(startDate),
                      style: const TextStyle(fontSize: 10)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          const VerticalDivider(
            width: 1,
            thickness: 1,
            indent: 6,
            endIndent: 6,
            color: Colors.grey,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(6),
            ),
            child: DropdownButton<String>(
              value: status,
              underline: const SizedBox(),
              icon: const Icon(Icons.keyboard_arrow_down,
                  size: 14, color: Colors.grey),
              isDense: true,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(8),
              items: _buildDropdownItems(),
              onChanged: (val) {
                setState(() {
                  status = val!;
                  _loadDocuments();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  List<DropdownMenuItem<String>> _buildDropdownItems() {
    return statusOptions.entries.map((entry) {
      return DropdownMenuItem<String>(
        value: entry.value,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lingkaran warna di dropdown item juga
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: entry.value == 'Waiting_Approve' 
                    ? Colors.orange 
                    : Colors.green,
                shape: BoxShape.circle,
              ),
            ),
            Text(
              entry.key,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  String _getStatusLabel(String statusValue) {
    return statusOptions.entries
        .firstWhere(
          (entry) => entry.value == statusValue,
          orElse: () => MapEntry(statusValue, statusValue),
        )
        .key;
  }
}
