import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:ws_manager/screen/approval_category.dart';
import 'package:ws_manager/service/approval_service.dart'; // Ganti dari document_service ke approval_service

class TotalApproval extends StatefulWidget {
  const TotalApproval({Key? key}) : super(key: key);

  @override
  State<TotalApproval> createState() => _TotalApprovalState();
}

class _TotalApprovalState extends State<TotalApproval> {
  final ApprovalService _approvalService =
      ApprovalService(); // Ganti nama service
  List<dynamic> approvalData = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchApprovalData();
  }

  Future<void> fetchApprovalData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });

      final response = await _approvalService.getAllApprovals();

      if (response.success && response.data != null) {
        setState(() {
          // Ambil langsung list dari model
          approvalData = response.data!.items
              .map((item) => {
                    'id': item.id,
                    'no': item.no,
                    'label': item.label,
                    'category': item.category,
                    'status': item.status,
                    'created_Time': item.createdAt.toIso8601String(),
                  })
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = response.message;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  String formatDateTime(String? dateTime) {
    if (dateTime == null || dateTime == '-') return '-';
    try {
      DateTime parsedDate;
      if (dateTime.contains('T')) {
        parsedDate = DateTime.parse(dateTime);
      } else {
        parsedDate = DateFormat('dd/MM/yyyy').parse(dateTime);
      }
      return DateFormat('yyyy-MM-dd, HH:mm').format(parsedDate);
    } catch (e) {
      return dateTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ===== Banner (Approval Summary) =====
            Container(
              width: double.infinity,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFF795FFC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  // Text kiri
                  Padding(
                    padding: const EdgeInsets.only(left: 16, top: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Approval Summary",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.5,
                            color: Colors.white,
                            fontFamily: "Inter",
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Kamu perlu menyelesaikan ${approvalData.length} approval lagi",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.5,
                            color: Color(0xFFEDEAFF),
                            fontFamily: "Inter",
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Gambar di kanan
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      child: Image.asset(
                        "assets/image/cctv.png",
                        width: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ===== Card (Total Approval) =====
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Total Approval + Badge angka
                    Row(
                      children: [
                        const Text(
                          "Total Approval",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF101828),
                            fontFamily: "Inter",
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEBE9FE),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            "${approvalData.length}",
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF7A5AF8),
                              fontFamily: "Inter",
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Subtitle
                    const Text(
                      "Your schedule for the day",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF475467),
                        fontFamily: "Inter",
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ===== List Approval Items =====
                    Expanded(
                      child: isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF7A5AF8),
                              ),
                            )
                          : errorMessage.isNotEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Iconsax.close_circle,
                                        size: 48,
                                        color: Color(0xFF475467),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        errorMessage,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF475467),
                                          fontFamily: "Inter",
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton(
                                        onPressed: fetchApprovalData,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF7A5AF8),
                                        ),
                                        child: const Text('Coba Lagi'),
                                      ),
                                    ],
                                  ),
                                )
                              : approvalData.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'Tidak ada approval',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF475467),
                                          fontFamily: "Inter",
                                        ),
                                      ),
                                    )
                                  : RefreshIndicator(
                                      onRefresh: fetchApprovalData,
                                      color: const Color(0xFF7A5AF8),
                                      child: ListView.builder(
                                        itemCount: approvalData.length,
                                        itemBuilder: (context, index) {
                                          final item = approvalData[index];

                                          return Container(
                                            margin: const EdgeInsets.only(
                                                bottom: 12),
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF9FAFB),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                  color:
                                                      const Color(0xFFEAECF0)),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          Container(
                                                            width: 24,
                                                            height: 24,
                                                            decoration:
                                                                const BoxDecoration(
                                                              color: Color(
                                                                  0xFF7A5AF8),
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                            child: const Icon(
                                                              Iconsax.record,
                                                              size: 14,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 8),
                                                          Expanded(
                                                            child: Text(
                                                              item['label'] ??
                                                                  '-',
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Color(
                                                                    0xFF2B2B2B),
                                                                fontFamily:
                                                                    "Inter",
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Row(
                                                      children: [
                                                        const Icon(
                                                          Iconsax.clock,
                                                          size: 14,
                                                          color:
                                                              Color(0xFF475467),
                                                        ),
                                                        const SizedBox(
                                                            width: 4),
                                                        Text(
                                                          formatDateTime(item[
                                                              'created_Time']),
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            color: Color(
                                                                0xFF475467),
                                                            fontFamily: "Inter",
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 12),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          Container(
                                                            width: 24,
                                                            height: 24,
                                                            decoration:
                                                                const BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,
                                                              image:
                                                                  DecorationImage(
                                                                image: AssetImage(
                                                                    "assets/image/avatar.png"),
                                                                fit: BoxFit
                                                                    .cover,
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 8),
                                                          Expanded(
                                                            child: Text(
                                                              item['no'] ?? '-',
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: Color(
                                                                    0xFF2B2B2B),
                                                                fontFamily:
                                                                    "Inter",
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    GestureDetector(
                                                      onTap: () {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (context) =>
                                                                const ApprovalCategory(),
                                                          ),
                                                        );
                                                      },
                                                      child: Container(
                                                        height: 24,
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 12,
                                                                vertical: 4),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: const Color(
                                                              0xFF6938EF),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      100),
                                                        ),
                                                        child: const Center(
                                                          child: Text(
                                                            "Lihat",
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color:
                                                                  Colors.white,
                                                              fontFamily:
                                                                  "Inter",
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
