import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class BottomNavigation extends StatefulWidget {
  final int initialIndex;
  final ValueChanged<int>? onTap;

  const BottomNavigation({Key? key, this.initialIndex = 0, this.onTap})
      : super(key: key);

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _handleTap(int idx) {
    setState(() => _selectedIndex = idx);
    widget.onTap?.call(idx);
  }

  Widget _buildItem({
    required IconData inactiveIcon,
    required IconData activeIcon,
    required int index,
  }) {
    final bool active = index == _selectedIndex;

    return Expanded(
      child: InkWell(
        onTap: () => _handleTap(index),
        child: SizedBox(
          height: 79,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                active ? activeIcon : inactiveIcon,
                size: 26,
                color: Colors.white,
              ),
              const SizedBox(height: 6),
              Container(
                width: 30,
                height: 3,
                decoration: BoxDecoration(
                  color: active ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 79,
      decoration: const BoxDecoration(
        color: Color(0xFF1C2020),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, -2),
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _buildItem(
              inactiveIcon: Iconsax.home_2,
              activeIcon: Iconsax.home_2,
              index: 0,
            ),
            _buildItem(
              inactiveIcon: Iconsax.note,
              activeIcon: Iconsax.note,
              index: 1,
            ),
            _buildItem(
              inactiveIcon: Iconsax.user,
              activeIcon: Iconsax.user_add,
              index: 2,
            ),
          ],
        ),
      ),
    );
  }
}
