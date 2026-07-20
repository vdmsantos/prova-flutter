import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/di/injection_container.dart';
import 'package:task_radar/core/storage/secure_storage.dart';
import 'package:task_radar/core/theme/app_colors.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_cubit.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_state.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_bloc.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_event.dart';
import 'package:task_radar/shared/presentation/widgets/new_todo_sheet.dart';

class ShellPage extends StatefulWidget {
  final Widget child;

  const ShellPage({super.key, required this.child});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  bool _isAdmin = false;

  static const _baseTabs = [
    _TabItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: AppStrings.inicio,
      path: '/dashboard',
    ),
    _TabItem(
      icon: Icons.checklist_outlined,
      selectedIcon: Icons.checklist,
      label: AppStrings.tarefas,
      path: '/todos',
    ),
    _TabItem(
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      label: AppStrings.perfil,
      path: '/profile',
    ),
  ];

  static const _usersTab = _TabItem(
    icon: Icons.group_outlined,
    selectedIcon: Icons.group,
    label: AppStrings.usuarios,
    path: '/users',
  );

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await sl<SecureStorage>().getUserRole();
    if (!mounted) return;
    if (role == 'admin') {
      setState(() {
        _isAdmin = true;
      });
    }
  }

  List<_TabItem> _buildTabs(FeatureFlagState flagState) {
    final tabs = [..._baseTabs];
    if (_isAdmin && flagState.showUsersTab) {
      tabs.insert(2, _usersTab);
    }
    return tabs;
  }

  int _currentIndex(BuildContext context, List<_TabItem> tabs) {
    final location = GoRouterState.of(context).matchedLocation;
    for (var i = 0; i < tabs.length; i++) {
      if (location.startsWith(tabs[i].path)) return i;
    }
    return 0;
  }

  void _showNewTodoSheet(BuildContext context) async {
    final result = await NewTodoSheet.show(context);
    if (result != null) {
      sl<TodoBloc>().add(
        TodoCreated(todo: '${result.name}: ${result.description}', userId: 1),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<FeatureFlagCubit, FeatureFlagState>(
      builder: (context, flagState) {
        final tabs = _buildTabs(flagState);
        final index = _currentIndex(context, tabs);

        final location = GoRouterState.of(context).matchedLocation;
        final isProfile = location.startsWith('/profile');
        final isUsers = location.startsWith('/users');
        final showFab =
            !isProfile && !isUsers && flagState.enableNewTodoCreation;

        return Scaffold(
          extendBody: true,
          body: widget.child,
          floatingActionButton: showFab
              ? FloatingActionButton(
                  onPressed: () => _showNewTodoSheet(context),
                  backgroundColor: AppColors.buttonPrimary,
                  shape: const CircleBorder(),
                  child:
                      const Icon(Icons.add, color: AppColors.backgroundDark),
                )
              : null,
          bottomNavigationBar: Container(
            margin: const EdgeInsets.fromLTRB(
              AppSizes.spacingMedium,
              0,
              AppSizes.spacingMedium,
              AppSizes.spacingLarge,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppSizes.radiusGiantic),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(tabs.length, (i) {
                final tab = tabs[i];
                final isSelected = i == index;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => context.go(tab.path),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.spacingMedium,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.spacingMedium,
                              vertical: AppSizes.spacingExtraSmall,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colorScheme.secondaryContainer
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusExtraLarge,
                              ),
                            ),
                            child: Icon(
                              isSelected ? tab.selectedIcon : tab.icon,
                              color: isSelected
                                  ? colorScheme.onSecondaryContainer
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSizes.spacingExtraSmall),
                          Text(
                            tab.label,
                            style: TextStyle(
                              fontSize: AppSizes.fontSmall,
                              color: isSelected
                                  ? colorScheme.onSurface
                                  : colorScheme.onSurfaceVariant,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

class _TabItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String path;

  const _TabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.path,
  });
}
