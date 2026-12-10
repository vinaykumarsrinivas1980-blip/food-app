part of '../home_screen.dart';

class DashboardNavigationBar extends StatelessWidget {
  const DashboardNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onHomeTap,
    required this.onFavoritesTap,
    required this.onScanTap,
    required this.onStatsTap,
    required this.onSettingsTap,
  });

  final int currentIndex;
  final VoidCallback onHomeTap;
  final VoidCallback onFavoritesTap;
  final VoidCallback onScanTap;
  final VoidCallback onStatsTap;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: const BoxDecoration(
          color: Color(0xFFF9F9F8),
          border: Border(top: BorderSide(color: Color(0xFFEBEAE5), width: 1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: _CalzNavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                active: currentIndex == 0,
                onTap: onHomeTap,
              ),
            ),
            Expanded(
              child: _CalzNavItem(
                icon: Icons.directions_run_rounded,
                label: 'Activity',
                active: currentIndex == 1,
                onTap: onFavoritesTap,
              ),
            ),
            Expanded(
              child: _CalzNavItem(
                icon: Icons.auto_awesome_rounded,
                label: 'Calz Coach',
                active: currentIndex == 2,
                hasDot: true,
                onTap: onScanTap,
              ),
            ),
            Expanded(
              child: _CalzNavItem(
                icon: Icons.scale_rounded,
                label: 'Weight',
                active: currentIndex == 3,
                onTap: onStatsTap,
              ),
            ),
            Expanded(
              child: _CalzNavItem(
                icon: Icons.favorite_rounded,
                label: 'Wellness',
                active: currentIndex == 4,
                onTap: onSettingsTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalzNavItem extends StatelessWidget {
  const _CalzNavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.hasDot = false,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool hasDot;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFF111111) : const Color(0xFFC4C4C4);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 26),
                if (hasDot)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

