import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../service/profile_service.dart';
import '../service/approval_category_service.dart';
import '../service/notification_service.dart'; // Import NotificationService
import '../screen/approval_category.dart';
import '../screen/notification_screen.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  int waitingCount = 0;
  int notificationCount = 0;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    fetchWaitingCount();
    fetchNotificationCount();
  }

  Future<void> fetchWaitingCount() async {
    try {
      final service = ApprovalCategoryService();
      final data = await service.fetchApprovalOverview();

      if (data != null &&
          data['data'] != null &&
          data['data']['summary'] != null) {
        final summary = data['data']['summary'];
        setState(() {
          waitingCount = summary['waiting'] ?? 0;
        });
      }
    } catch (e) {
      debugPrint('Error fetching waiting count: $e');
    }
  }

  Future<void> fetchNotificationCount() async {
    try {
      final response = await _notificationService.getNotifications();

      if (response['success'] == true) {
        final List<dynamic> data = response['data'] ?? [];
        setState(() {
          notificationCount = data.length;
        });
      }
    } catch (e) {
      debugPrint('Error fetching notification count: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // ===== Avatar =====
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage("assets/image/avatar.png"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),

            // ===== Nama + Role =====
            Expanded(
              child: FutureBuilder<Map<String, dynamic>?>(
                future: ProfileService().getProfile(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data == null) {
                    return const Text("No profile data");
                  }

                  final profile = snapshot.data!;
                  final name = profile['username'] ?? "User";
                  final role = profile['role'] ?? "Manager";

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2D2D2D),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Iconsax.verify,
                            size: 18,
                            color: Color(0xFF6E62FF),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        role,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF6E62FF),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // ===== Notification Icon =====
            GestureDetector(
              onTap: () {
                // Pindah ke halaman NotificationScreen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationScreen(),
                  ),
                ).then((_) {
                  // Refresh count ketika kembali dari notification screen
                  fetchNotificationCount();
                });
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF4F5FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Iconsax.notification,
                      size: 20,
                      color: Color(0xFF6E62FF),
                    ),
                  ),
                  if (notificationCount > 0)
                    Positioned(
                      right: -2,
                      top: 2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Center(
                          child: Text(
                            notificationCount > 99
                                ? '99+'
                                : notificationCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
