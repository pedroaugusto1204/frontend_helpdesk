import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/chamados/lista_chamados_screen.dart';
import '../screens/chamados/abrir_chamado_screen.dart';
import '../screens/chamados/detalhe_chamado_screen.dart';
import '../screens/perfil/perfil_screen.dart';
import 'theme.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/chamados',
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';
      final loggedIn = authState.user != null;

      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn && loggingIn) return '/chamados';

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return _AppShell(state: state, child: child);
        },
        routes: [
          GoRoute(
            path: '/chamados',
            builder: (context, state) => const ListaChamadosScreen(),
            routes: [
              GoRoute(
                path: 'novo',
                builder: (context, state) => const AbrirChamadoScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => DetalheChamadoScreen(id: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: '/perfil',
            builder: (context, state) => const PerfilScreen(),
          ),
        ],
      ),
    ],
  );
});

class _AppShell extends StatelessWidget {
  final GoRouterState state;
  final Widget child;

  const _AppShell({required this.state, required this.child});

  @override
  Widget build(BuildContext context) {
    // Hide bottom nav on detail/create screens
    final showBottomNav = state.matchedLocation == '/chamados' ||
        state.matchedLocation == '/perfil';

    return Scaffold(
      body: child,
      bottomNavigationBar: showBottomNav
          ? Container(
              decoration: const BoxDecoration(
                color: Color(0xCC111827), // gray-900/80
                border: Border(
                  top: BorderSide(color: Color(0x1AFFFFFF)),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _NavItem(
                        icon: Icons.list_alt,
                        label: 'Chamados',
                        isActive: state.matchedLocation == '/chamados',
                        onTap: () => context.go('/chamados'),
                      ),
                      _NavItem(
                        icon: Icons.person_outline,
                        label: 'Perfil',
                        isActive: state.matchedLocation == '/perfil',
                        onTap: () => context.go('/perfil'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 24,
            color: isActive ? const Color(0xFF60A5FA) : AppTheme.textMuted,
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isActive ? const Color(0xFF60A5FA) : AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
