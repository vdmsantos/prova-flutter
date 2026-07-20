import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/di/injection_container.dart';
import 'package:task_radar/core/widgets/spinning_dots_loading.dart';
import 'package:task_radar/features/users/domain/entities/user_list_entity.dart';
import 'package:task_radar/features/users/presentation/bloc/users_bloc.dart';
import 'package:task_radar/features/users/presentation/bloc/users_event.dart';
import 'package:task_radar/features/users/presentation/bloc/users_state.dart';
import 'package:task_radar/features/users/presentation/widgets/user_todos_bottom_sheet.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late final UsersBloc _bloc;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bloc = sl<UsersBloc>();
    _bloc.add(const UsersFetched());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_isBottom) {
      _bloc.add(const UsersNextPageFetched());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= maxScroll - 200;
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<UsersBloc, UsersState>(
          bloc: _bloc,
          builder: (context, state) {
            final isLoading = state is UsersLoading;
            final loaded = state is UsersLoaded ? state : null;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.spacingMedium,
                    AppSizes.spacingLarge,
                    AppSizes.spacingMedium,
                    0,
                  ),
                  child: Text(
                    AppStrings.usuarios,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.spacingMedium),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spacingMedium,
                  ),
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) {
                      return TextField(
                        controller: _searchController,
                        onChanged: (query) =>
                            _bloc.add(UsersSearchChanged(query)),
                        decoration: InputDecoration(
                          hintText: AppStrings.pesquisarUsuarios,
                          prefixIcon: Icon(
                            Icons.search,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          suffixIcon: value.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.close,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    _bloc.add(const UsersSearchChanged(''));
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusExtraLarge,
                            ),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusExtraLarge,
                            ),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusExtraLarge,
                            ),
                            borderSide: BorderSide(color: colorScheme.primary),
                          ),
                          filled: true,
                          fillColor: colorScheme.surfaceContainerHighest,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.inputHorizontal,
                            vertical: AppSizes.inputVertical,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSizes.spacingMedium),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spacingMedium,
                  ),
                  child: _FilterChips(
                    selected: loaded?.roleFilter,
                    onSelected: (role) => _bloc.add(UsersFilterChanged(role)),
                  ),
                ),
                const SizedBox(height: AppSizes.spacingSmall),
                if (state is UsersFailure)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.message),
                          const SizedBox(height: AppSizes.spacingSmall),
                          ElevatedButton(
                            onPressed: () => _bloc.add(const UsersFetched()),
                            child: const Text(AppStrings.tentarNovamente),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: isLoading || loaded == null
                        ? _buildSkeletonList()
                        : _buildGroupedList(loaded),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGroupedList(UsersLoaded state) {
    final users = state.filteredUsers;
    final admins = users.where((u) => u.role == 'admin').toList();
    final moderators = users.where((u) => u.role == 'moderator').toList();
    final regularUsers = users.where((u) => u.role == 'user').toList();

    final sections = <_Section>[];
    if (admins.isNotEmpty) {
      sections.add(_Section(AppStrings.administradores, admins));
    }
    if (moderators.isNotEmpty) {
      sections.add(_Section(AppStrings.moderadores, moderators));
    }
    if (regularUsers.isNotEmpty) {
      sections.add(_Section(AppStrings.usuarios, regularUsers));
    }

    if (sections.isEmpty) {
      return const Center(child: Text('Nenhum usuário encontrado'));
    }

    final items = <Widget>[];
    for (final section in sections) {
      items.add(_SectionHeader(title: section.title));
      for (final user in section.users) {
        items.add(_UserTile(user: user));
      }
    }

    if (state.isLoadingMore) {
      items.add(
        const Padding(
          padding: EdgeInsets.all(AppSizes.spacingMedium),
          child: Center(child: SpinningDotsLoading(size: 32)),
        ),
      );
    }

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacingMedium),
      children: items,
    );
  }

  Widget _buildSkeletonList() {
    return Skeletonizer(
      enabled: true,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacingMedium),
        children: [
          const _SectionHeader(title: 'Administradores'),
          for (var i = 0; i < 3; i++)
            const _UserTile(
              user: UserListEntity(
                id: 0,
                firstName: 'Nome',
                lastName: 'Sobrenome',
                email: 'email@exemplo.com',
                image: '',
                role: 'admin',
              ),
            ),
          const _SectionHeader(title: 'Moderadores'),
          for (var i = 0; i < 3; i++)
            const _UserTile(
              user: UserListEntity(
                id: 0,
                firstName: 'Nome',
                lastName: 'Sobrenome',
                email: 'email@exemplo.com',
                image: '',
                role: 'moderator',
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _FilterChips({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final filters = <String?, String>{
      null: AppStrings.todos,
      'admin': AppStrings.administradores,
      'moderator': AppStrings.moderadores,
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.entries.map((entry) {
          final isSelected = entry.key == selected;

          return Padding(
            padding: const EdgeInsets.only(right: AppSizes.spacingSmall),
            child: FilterChip(
              selected: isSelected,
              label: Text(entry.value),
              onSelected: (_) => onSelected(entry.key),
              showCheckmark: isSelected,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(
        top: AppSizes.spacingMedium,
        bottom: AppSizes.spacingSmall,
      ),
      child: Text(
        title,
        style: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final UserListEntity user;

  const _UserTile({required this.user});

  static const _avatarColors = [
    Colors.red,
    Colors.green,
    Colors.amber,
    Colors.pink,
    Colors.blue,
    Colors.teal,
    Colors.deepPurple,
    Colors.orange,
    Colors.cyan,
    Colors.indigo,
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final fullName = '${user.firstName} ${user.lastName}'.trim();
    final initial = user.firstName.isNotEmpty
        ? user.firstName[0].toUpperCase()
        : '?';
    final avatarColor = _avatarColors[user.id % _avatarColors.length];

    return GestureDetector(
      onTap: () => UserTodosBottomSheet.show(context, user),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSizes.spacingSmall),
        padding: const EdgeInsets.all(AppSizes.spacingMedium),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: avatarColor.withValues(alpha: 0.2),
              child: Text(
                initial,
                style: textTheme.titleMedium?.copyWith(
                  color: avatarColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.spacingMedium),
            Expanded(
              child: Text(
                fullName,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section {
  final String title;
  final List<UserListEntity> users;

  const _Section(this.title, this.users);
}
