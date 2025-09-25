import 'package:flutter/material.dart';

class Navbar extends StatelessWidget {
  final String active;

  const Navbar({super.key, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _buildNavItem("WssAdmin", active == "WssAdmin"),
          _buildNavItem("WssPayroll", active == "WssPayroll"),
          _buildNavItem("WssHr", active == "WssHr"),
        ],
      ),
    );
  }

  Widget _buildNavItem(String label, bool isActive) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF7A5AF8) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 12,
            color: isActive ? Colors.white : Colors.grey[700],
            height: 1.4,
          ),
        ),
      ),
    );
  }
}
