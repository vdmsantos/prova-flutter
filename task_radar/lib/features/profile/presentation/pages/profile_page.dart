import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/di/injection_container.dart';
import 'package:task_radar/core/storage/secure_storage.dart';
import 'package:task_radar/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_event.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<_ProfileData> _profileFuture;
  bool _loadedFromCache = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  void _retry() {
    setState(() {
      _loadedFromCache = false;
      _profileFuture = _loadProfile();
    });
  }

  Future<_ProfileData> _loadProfile() async {
    final storage = sl<SecureStorage>();
    final dataSource = sl<AuthRemoteDataSource>();

    try {
      final data = await dataSource.getCurrentUser();

      final firstName = data['firstName'] as String? ?? '';
      final lastName = data['lastName'] as String? ?? '';
      final email = data['email'] as String? ?? '';
      final phone = data['phone'] as String? ?? '';
      final role = data['role'] as String? ?? 'user';
      final image = data['image'] as String?;
      final company =
          (data['company'] as Map<String, dynamic>?)?['name'] as String? ?? '';
      final department =
          (data['company'] as Map<String, dynamic>?)?['department']
              as String? ??
          '';

      await Future.wait([
        storage.saveUserName(firstName),
        storage.saveUserLastName(lastName),
        storage.saveUserEmail(email),
        storage.saveUserPhone(phone),
        storage.saveUserRole(role),
        if (image != null) storage.saveUserImage(image),
        storage.saveUserCompany(company),
        storage.saveUserDepartment(department),
      ]);

      return _ProfileData(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        company: company,
        department: department,
        role: role,
        image: image,
      );
    } catch (_) {
      _loadedFromCache = true;
      final results = await Future.wait([
        storage.getUserName(),
        storage.getUserLastName(),
        storage.getUserEmail(),
        storage.getUserPhone(),
        storage.getUserCompany(),
        storage.getUserDepartment(),
        storage.getUserRole(),
        storage.getUserImage(),
      ]);
      return _ProfileData(
        firstName: results[0] ?? '',
        lastName: results[1] ?? '',
        email: results[2] ?? '',
        phone: results[3] ?? '',
        company: results[4] ?? '',
        department: results[5] ?? '',
        role: results[6] ?? 'user',
        image: results[7],
      );
    }
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'admin':
        return AppStrings.administrador;
      case 'moderator':
        return AppStrings.moderador;
      default:
        return AppStrings.usuarioRole;
    }
  }

  IconData _roleIcon(String role) {
    switch (role) {
      case 'admin':
        return Icons.shield;
      case 'moderator':
        return Icons.verified_user;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<_ProfileData>(
          future: _profileFuture,
          builder: (context, snapshot) {
            final isLoading =
                snapshot.connectionState == ConnectionState.waiting;

            if (!isLoading && _loadedFromCache) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                _loadedFromCache = false;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: colorScheme.error,
                      duration: const Duration(seconds: 5),
                      content: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: colorScheme.onError,
                          ),
                          const SizedBox(width: AppSizes.spacingSmall),
                          Expanded(
                            child: Text(
                              AppStrings.erroAoCarregarPerfil,
                              style: TextStyle(color: colorScheme.onError),
                            ),
                          ),
                        ],
                      ),
                      action: SnackBarAction(
                        label: AppStrings.tentarNovamente,
                        textColor: colorScheme.onError,
                        onPressed: _retry,
                      ),
                    ),
                  );
              });
            }

            final profile = snapshot.data ??
                const _ProfileData(
                  firstName: 'Nome',
                  lastName: 'Sobrenome',
                  email: 'email@exemplo.com',
                  phone: '(00) 00000-0000',
                  company: 'Empresa Exemplo',
                  department: 'Departamento',
                  role: 'user',
                );

            final fullName = '${profile.firstName} ${profile.lastName}'.trim();
            final initial = profile.firstName.isNotEmpty
                ? profile.firstName[0].toUpperCase()
                : '?';

            return Skeletonizer(
              enabled: isLoading,
              child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spacingMedium,
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppSizes.spacingMedium),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      BlocBuilder<ThemeBloc, ThemeState>(
                        builder: (context, state) {
                          final isDark = state.isDark;
                          return GestureDetector(
                            onTap: () {
                              context.read<ThemeBloc>().add(
                                const ThemeToggled(),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 72,
                              height: 36,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                color: isDark
                                    ? colorScheme.surfaceContainerHighest
                                    : colorScheme.primaryContainer,
                              ),
                              child: Stack(
                                children: [
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 30,
                                        height: 30,
                                        child: Center(
                                          child: Icon(
                                            Icons.light_mode,
                                            size: 16,
                                            color: isDark
                                                ? colorScheme.onSurfaceVariant
                                                : Colors.transparent,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      SizedBox(
                                        width: 30,
                                        height: 30,
                                        child: Center(
                                          child: Icon(
                                            Icons.dark_mode,
                                            size: 16,
                                            color: isDark
                                                ? Colors.transparent
                                                : colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  AnimatedAlign(
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeInOut,
                                    alignment: isDark
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isDark
                                            ? colorScheme.primary
                                            : colorScheme.onPrimaryContainer,
                                      ),
                                      child: Icon(
                                        isDark
                                            ? Icons.dark_mode
                                            : Icons.light_mode,
                                        size: 16,
                                        color: isDark
                                            ? colorScheme.onPrimary
                                            : colorScheme.primaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          await sl<SecureStorage>().clearAll();
                          if (context.mounted) context.go('/login');
                        },
                        icon: Icon(
                          Icons.logout,
                          size: AppSizes.iconSmall,
                          color: colorScheme.error,
                        ),
                        label: Text(
                          AppStrings.sair,
                          style: TextStyle(color: colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.spacingLarge),
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Text(
                      initial,
                      style: textTheme.headlineLarge?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingMedium),
                  Text(
                    fullName,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingExtraSmall),
                  Text(
                    profile.email,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingSmall),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spacingMedium,
                      vertical: AppSizes.spacingExtraSmall,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(
                        AppSizes.radiusSmall,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _roleIcon(profile.role),
                          size: AppSizes.iconSmall,
                          color: colorScheme.onTertiaryContainer,
                        ),
                        const SizedBox(width: AppSizes.spacingExtraSmall),
                        Text(
                          _roleLabel(profile.role),
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.onTertiaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingLarge),
                  Divider(color: colorScheme.outlineVariant),
                  const SizedBox(height: AppSizes.spacingLarge),
                  _InfoCard(
                    icon: Icons.person_outline,
                    label: AppStrings.nomeCompleto,
                    value: fullName,
                  ),
                  _InfoCard(
                    icon: Icons.email_outlined,
                    label: AppStrings.email,
                    value: profile.email,
                  ),
                  _InfoCard(
                    icon: Icons.phone_outlined,
                    label: AppStrings.telefone,
                    value: profile.phone,
                  ),
                  _InfoCard(
                    icon: Icons.business_outlined,
                    label: AppStrings.empresa,
                    value: profile.company,
                  ),
                  _InfoCard(
                    icon: Icons.badge_outlined,
                    label: AppStrings.departamento,
                    value: profile.department,
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          );
          },
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: value));
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AppStrings.copiadoParaClipboard),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
      child: Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSizes.spacingSmall),
      padding: const EdgeInsets.all(AppSizes.spacingMedium),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: colorScheme.onSurfaceVariant,
            size: AppSizes.iconMedium,
          ),
          const SizedBox(width: AppSizes.spacingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.spacingExtraSmall),
                Text(
                  value,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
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

class _ProfileData {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String company;
  final String department;
  final String role;
  final String? image;

  const _ProfileData({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.company,
    required this.department,
    required this.role,
    this.image,
  });
}
