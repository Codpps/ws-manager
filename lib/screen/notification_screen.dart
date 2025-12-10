// screen/notification_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../service/notification_service.dart';
import '../model/notification_model.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationService _notificationService = NotificationService();
  List<NotificationModel> notifications = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });

      final response = await _notificationService.getNotifications();

      if (response['success'] == true) {
        final List<dynamic> data = response['data'] ?? [];
        setState(() {
          notifications = data
              .map((item) => NotificationModel.fromJson(item))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = response['message'] ?? 'Failed to load notifications';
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

  String getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}mnt';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}jam';
    } else if (difference.inDays < 30) {
      return '${difference.inDays}hari';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '${months}bulan';
    } else {
      final years = (difference.inDays / 365).floor();
      return '${years}tahun';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: true,
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2D2D2D),
            fontFamily: "Inter",
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF7A5AF8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Iconsax.notification,
                      size: 20,
                      color: Color(0xFF7A5AF8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Notifikasi Terbaru",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontFamily: "Inter",
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Kamu memiliki ${notifications.length} notifikasi",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFEDEAFF),
                            fontFamily: "Inter",
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // List Notifikasi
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
                    // Header
                    const Row(
                      children: [
                        Text(
                          "Semua Notifikasi",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF101828),
                            fontFamily: "Inter",
                          ),
                        ),
                        SizedBox(width: 8),
                        // Badge jumlah notifikasi
                        // Container(
                        //   padding: const EdgeInsets.symmetric(
                        //     horizontal: 8,
                        //     vertical: 2,
                        //   ),
                        //   decoration: BoxDecoration(
                        //     color: const Color(0xFFEBE9FE),
                        //     borderRadius: BorderRadius.circular(4),
                        //   ),
                        //   child: Text(
                        //     "${notifications.length}",
                        //     style: const TextStyle(
                        //       fontSize: 10,
                        //       fontWeight: FontWeight.w600,
                        //       color: Color(0xFF7A5AF8),
                        //       fontFamily: "Inter",
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Riwayat notifikasi terbaru Anda",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF475467),
                        fontFamily: "Inter",
                      ),
                    ),

                    const SizedBox(height: 16),

                    // List Notifikasi Items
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
                                        onPressed: fetchNotifications,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF7A5AF8),
                                        ),
                                        child: const Text('Coba Lagi'),
                                      ),
                                    ],
                                  ),
                                )
                              : notifications.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'Tidak ada notifikasi',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF475467),
                                          fontFamily: "Inter",
                                        ),
                                      ),
                                    )
                                  : RefreshIndicator(
                                      onRefresh: fetchNotifications,
                                      color: const Color(0xFF7A5AF8),
                                      child: ListView.builder(
                                        itemCount: notifications.length,
                                        itemBuilder: (context, index) {
                                          final notification =
                                              notifications[index];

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
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                // Icon Notifikasi
                                                Container(
                                                  width: 32,
                                                  height: 32,
                                                  decoration: const BoxDecoration(
                                                    color: Color(0xFF7A5AF8),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Iconsax.notification,
                                                    size: 16,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),

                                                // Konten Notifikasi
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        notification.judul,
                                                        style: const TextStyle(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              Color(0xFF2B2B2B),
                                                          fontFamily: "Inter",
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        notification.deskripsi,
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color:
                                                              Color(0xFF475467),
                                                          fontFamily: "Inter",
                                                        ),
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),

                                                const SizedBox(width: 12),

                                                // Waktu
                                                Text(
                                                  getTimeAgo(
                                                      notification.timeInput),
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w400,
                                                    color: Color(0xFF475467),
                                                    fontFamily: "Inter",
                                                  ),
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