import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../pages/home_page.dart';

part 'app_router.gr.dart';

/// App router configuration using auto_route for type-safe navigation
@AutoRouterConfig()
class AppRouter extends _$AppRouter {
  @override
  List<AutoRoute> get routes => [
    // Authentication routes (start with login)
    AutoRoute(
      page: LoginWrapperRoute.page,
      path: '/login',
      initial: true,
    ),
    AutoRoute(
      page: RegisterWrapperRoute.page,
      path: '/register',
    ),
    
    // Home route
    AutoRoute(
      page: HomeWrapperRoute.page,
      path: '/home',
    ),
    
    // Wildcard route - redirect to login
    AutoRoute(
      path: '*',
      page: LoginWrapperRoute.page,
    ),
  ];
}

/// Page wrappers for auto_route
@RoutePage(name: 'LoginWrapperRoute')
class LoginWrapperPage extends StatelessWidget {
  const LoginWrapperPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoginPage();
  }
}

@RoutePage(name: 'RegisterWrapperRoute')
class RegisterWrapperPage extends StatelessWidget {
  const RegisterWrapperPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const RegisterPage();
  }
}

@RoutePage(name: 'HomeWrapperRoute')
class HomeWrapperPage extends StatelessWidget {
  const HomeWrapperPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomePage();
  }
}
