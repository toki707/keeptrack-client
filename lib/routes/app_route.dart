import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:keeptrack/src/features/circuit/presentation/circuit_detail/circuit_detail_screen.dart';
import 'package:keeptrack/src/features/splash/splash_screen.dart';
import 'package:keeptrack/src/features/user/presentation/user_home/user_home_screen.dart';

final goRouter = GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: false,
  routes: [
    GoRoute(path: "/", builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/home',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const UserHomeScreen(),

        transitionDuration: const Duration(milliseconds: 600),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
      routes: [
        GoRoute(
          path: 'circuitDetail/:id',
          name: "circuitDetail",
          builder: (context, state) {
            final circuitId = state.pathParameters['id'];
            return CircuitDetailScreen(circuitId!);
          },
        ),
      ],
    ),
  ],
);
