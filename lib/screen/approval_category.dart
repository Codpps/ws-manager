import 'package:flutter/material.dart';
import 'package:ws_manager/screen/home.dart';
import 'package:ws_manager/widget/approval_list.dart';
import 'package:ws_manager/widget/bottom_navigation.dart';
import 'package:ws_manager/widget/dashboard.dart';
import 'package:ws_manager/widget/navbar.dart';

class ApprovalCategory extends StatelessWidget {
  const ApprovalCategory({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 🔹 Bungkus header & dashboard pakai Stack
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // Header Ungu
                  Container(
                    height: 233,
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF7A5AF8),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Kategori Approval",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 24,
                            height: 1.2,
                            letterSpacing: 0.2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "List Approval",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 19,
                            height: 1.2,
                            letterSpacing: 0.1,
                            color: Color(0xFFD9D6FE),
                          ),
                        ),
                        SizedBox(height: 20),
                        Navbar(active: "WssAdmin"),
                      ],
                    ),
                  ),

                  // Dashboard mengambang
                  const Positioned(
                    top: 150,
                    left: 20,
                    right: 20,
                    child: Dashboard(),
                  ),
                ],
              ),

              // 🔹 Tambahin jarak biar konten bawah gak ketiban Dashboard
              const SizedBox(height: 80),

              // 🔹 Approval list widget
              Padding(
                padding: const EdgeInsets.all(20),
                child: ApprovalListWidget(
                  items: [
                    "Quotation",
                    "Purchase Order",
                    "Invoice",
                    "Leave Request",
                    "Leave Request",
                    "Leave Request",
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        initialIndex: 1,
        onTap: (i) {
          if (i == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (i == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ApprovalCategory()),
            );
          } else if (i == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ApprovalCategory()),
            );
          }
        },
      ),
    );
  }
}
