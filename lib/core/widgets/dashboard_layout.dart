import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../routing/app_router.dart';
import 'top_app_bar.dart';

class DashboardLayout extends StatefulWidget {
  const DashboardLayout({super.key, required this.child});

  final Widget child;

  @override
  State<DashboardLayout> createState() => _DashboardLayoutState();
}

class _DashboardLayoutState extends State<DashboardLayout>
    with TickerProviderStateMixin {
  bool _sidebarExpanded = true;
  late AnimationController _sidebarController;
  late Animation<double> _sidebarAnimation;

  @override
  void initState() {
    super.initState();
    _sidebarController = AnimationController(
      vsync: this,
      duration: AppConstants.animationNormal,
      value: 1.0,
    );
    _sidebarAnimation = CurvedAnimation(
      parent: _sidebarController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _sidebarController.dispose();
    super.dispose();
  }

  void _toggleSidebar() {
    setState(() {
      _sidebarExpanded = !_sidebarExpanded;
      if (_sidebarExpanded) {
        _sidebarController.forward();
      } else {
        _sidebarController.reverse();
      }
    });
  }

  bool get _isMobile =>
      MediaQuery.sizeOf(context).width < AppConstants.mobileBreakpoint;

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile;

    if (isMobile) {
      return _MobileLayout(child: widget.child);
    }

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: Row(
        children: [
          AnimatedBuilder(
            animation: _sidebarAnimation,
            builder: (context, child) {
              final width = AppConstants.sidebarCollapsedWidth +
                  (AppConstants.sidebarExpandedWidth -
                          AppConstants.sidebarCollapsedWidth) *
                      _sidebarAnimation.value;
              return SizedBox(width: width, child: child);
            },
            child: Sidebar(
              expanded: _sidebarExpanded,
              animation: _sidebarAnimation,
              onToggle: _toggleSidebar,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                DashboardTopBar(
                  onMenuTap: _toggleSidebar,
                  sidebarExpanded: _sidebarExpanded,
                ),
                Expanded(
                  child: ClipRect(child: widget.child),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      drawer: const Drawer(
        backgroundColor: AppColors.bgSurface,
        child: MobileSidebar(),
      ),
      appBar: AppBar(
        backgroundColor: AppColors.bgSurface,
        elevation: 0,
        title: Row(
          children: [
            _LogoMark(size: 28),
            const SizedBox(width: 10),
            Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: AppColors.textSecondary),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: child,
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark({this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary500.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        Icons.trending_up_rounded,
        color: Colors.white,
        size: size * 0.58,
      ),
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.expanded,
    required this.animation,
    required this.onToggle,
  });

  final bool expanded;
  final Animation<double> animation;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(
          right: BorderSide(color: Color(0xFF1E293B)),
        ),
      ),
      child: Column(
        children: [
          _SidebarHeader(expanded: expanded, animation: animation),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Column(
                children: [
                  _NavSection(
                    label: 'ASOSIY',
                    expanded: expanded,
                    animation: animation,
                  ),
                  const SizedBox(height: 4),
                  _NavItem(
                    icon: Icons.dashboard_rounded,
                    label: 'Umumiy ko\'rinish',
                    route: AppRoutes.overview,
                    currentLocation: location,
                    expanded: expanded,
                    animation: animation,
                  ),
                  _NavItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'Tranzaksiyalar',
                    route: AppRoutes.transactions,
                    currentLocation: location,
                    expanded: expanded,
                    animation: animation,
                  ),
                  const SizedBox(height: 16),
                  _NavSection(
                    label: 'TAHLIL',
                    expanded: expanded,
                    animation: animation,
                  ),
                  const SizedBox(height: 4),
                  _NavItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'Analitika',
                    route: AppRoutes.analytics,
                    currentLocation: location,
                    expanded: expanded,
                    animation: animation,
                  ),
                  _NavItem(
                    icon: Icons.category_rounded,
                    label: 'Kategoriyalar',
                    route: AppRoutes.categories,
                    currentLocation: location,
                    expanded: expanded,
                    animation: animation,
                  ),
                  const SizedBox(height: 16),
                  _NavSection(
                    label: 'MOLIYA',
                    expanded: expanded,
                    animation: animation,
                  ),
                  const SizedBox(height: 4),
                  _NavItem(
                    icon: Icons.savings_rounded,
                    label: 'Byudjet nazorati',
                    route: AppRoutes.budget,
                    currentLocation: location,
                    expanded: expanded,
                    animation: animation,
                  ),
                ],
              ),
            ),
          ),
          _SidebarFooter(expanded: expanded, animation: animation),
          _ToggleButton(expanded: expanded, onToggle: onToggle),
        ],
      ),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader({required this.expanded, required this.animation});

  final bool expanded;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppConstants.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1E293B))),
      ),
      child: Row(
        children: [
          const _LogoMark(size: 36),
          ClipRect(
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return SizedBox(
                  width: (AppConstants.sidebarExpandedWidth -
                          AppConstants.sidebarCollapsedWidth -
                          32) *
                      animation.value,
                  child: Opacity(
                    opacity: animation.value,
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Finance Manager',
                      style: Theme.of(context).textTheme.labelSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavSection extends StatelessWidget {
  const _NavSection({
    required this.label,
    required this.expanded,
    required this.animation,
  });

  final String label;
  final bool expanded;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return SizedBox(
          height: 20 * animation.value,
          child: Opacity(opacity: animation.value, child: child),
        );
      },
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.0,
                  color: AppColors.textTertiary,
                ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.currentLocation,
    required this.expanded,
    required this.animation,
  });

  final IconData icon;
  final String label;
  final String route;
  final String currentLocation;
  final bool expanded;
  final Animation<double> animation;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovered = false;

  bool get _isActive => widget.currentLocation.startsWith(widget.route);

  @override
  Widget build(BuildContext context) {
    final isActive = _isActive;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: () => context.go(widget.route),
          child: AnimatedContainer(
            duration: AppConstants.animationFast,
            width: double.infinity,
            height: 44,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primary500.withOpacity(0.15)
                  : _hovered
                      ? AppColors.bgElevated
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: isActive
                  ? Border.all(
                      color: AppColors.primary500.withOpacity(0.3),
                      width: 1,
                    )
                  : null,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  child: Center(
                    child: Icon(
                      widget.icon,
                      size: 20,
                      color: isActive
                          ? AppColors.primary400
                          : _hovered
                              ? AppColors.textSecondary
                              : AppColors.textTertiary,
                    ),
                  ),
                ),
                ClipRect(
                  child: AnimatedBuilder(
                    animation: widget.animation,
                    builder: (context, child) {
                      return SizedBox(
                        width: (AppConstants.sidebarExpandedWidth -
                                AppConstants.sidebarCollapsedWidth -
                                16) *
                            widget.animation.value,
                        child: Opacity(
                          opacity: widget.animation.value,
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      widget.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isActive
                                ? AppColors.primary400
                                : AppColors.textSecondary,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarFooter extends StatelessWidget {
  const _SidebarFooter({required this.expanded, required this.animation});

  final bool expanded;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFF1E293B))),
      ),
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.bgElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: const Icon(
                  Icons.business_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(
                width: (AppConstants.sidebarExpandedWidth -
                        AppConstants.sidebarCollapsedWidth -
                        12) *
                    animation.value,
                child: Opacity(
                  opacity: animation.value,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Biznesingiz',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'v1.0.0',
                          style: Theme.of(context).textTheme.labelSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ToggleButton extends StatefulWidget {
  const _ToggleButton({required this.expanded, required this.onToggle});

  final bool expanded;
  final VoidCallback onToggle;

  @override
  State<_ToggleButton> createState() => _ToggleButtonState();
}

class _ToggleButtonState extends State<_ToggleButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onToggle,
        child: AnimatedContainer(
          duration: AppConstants.animationFast,
          width: double.infinity,
          height: 40,
          color: _hovered ? AppColors.bgElevated : Colors.transparent,
          child: Center(
            child: AnimatedRotation(
              turns: widget.expanded ? 0 : 0.5,
              duration: AppConstants.animationNormal,
              child: const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.textTertiary,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MobileSidebar extends StatelessWidget {
  const MobileSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();

    return Column(
      children: [
        DrawerHeader(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFF1E293B))),
          ),
          child: Row(
            children: [
              const _LogoMark(size: 40),
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    AppConstants.appTagline,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        _MobileNavItem(
          icon: Icons.dashboard_rounded,
          label: "Umumiy ko'rinish",
          route: AppRoutes.overview,
          currentLocation: location,
        ),
        _MobileNavItem(
          icon: Icons.receipt_long_rounded,
          label: 'Tranzaksiyalar',
          route: AppRoutes.transactions,
          currentLocation: location,
        ),
        _MobileNavItem(
          icon: Icons.bar_chart_rounded,
          label: 'Analitika',
          route: AppRoutes.analytics,
          currentLocation: location,
        ),
        _MobileNavItem(
          icon: Icons.category_rounded,
          label: 'Kategoriyalar',
          route: AppRoutes.categories,
          currentLocation: location,
        ),
        _MobileNavItem(
          icon: Icons.savings_rounded,
          label: 'Byudjet nazorati',
          route: AppRoutes.budget,
          currentLocation: location,
        ),
      ],
    );
  }
}

class _MobileNavItem extends StatelessWidget {
  const _MobileNavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.currentLocation,
  });

  final IconData icon;
  final String label;
  final String route;
  final String currentLocation;

  bool get _isActive => currentLocation.startsWith(route);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: _isActive ? AppColors.primary400 : AppColors.textSecondary,
      ),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: _isActive ? AppColors.primary400 : AppColors.textSecondary,
              fontWeight: _isActive ? FontWeight.w600 : FontWeight.w400,
            ),
      ),
      selected: _isActive,
      selectedTileColor: AppColors.primary500.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onTap: () {
        Navigator.of(context).pop();
        context.go(route);
      },
    );
  }
}
