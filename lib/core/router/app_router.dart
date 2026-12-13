import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msaref/features/category/presentation/bloc/category_cubit.dart';
import 'package:msaref/features/main/bloc/main_cubit.dart';
import 'package:msaref/features/main/pages/main_page.dart';
import 'package:msaref/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:msaref/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:msaref/features/splash/pages/splash_decider.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_cubit.dart';
import 'package:msaref/features/transaction/presentaion/pages/transactions_page.dart';
import 'package:msaref/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:msaref/features/wallet/presentation/pages/add_wallet_page.dart';
import 'package:msaref/injection_container.dart' as di;

class AppRouter {
  // ──const route fucking────────────────────────────────
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String main = '/main';
  static const String addWallet = '/wallet/add';
  static const String editWallet = '/wallet/edit';
  static const String transactions = '/transactions';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      //splash
      case splash:
        return _buildRoute(
          settings,
          BlocProvider(
            create: (_) => di.sl<OnboardingCubit>()..checkOnboaring(),
            child: const SplashDecider(),
          ),
        );
      //onboarding
      case onboarding:
        return _buildRoute(
          settings,
          BlocProvider(
            create: (_) => di.sl<OnboardingCubit>(),
            child: OnboardingPage(),
          ),
        );
      //Main page
      case main:
        return _buildRoute(
          settings,
          BlocProvider(create: (_) => di.sl<MainCubit>(), child: MainPage()),
        );
      case addWallet:
        return _buildRoute(
          settings,
          BlocProvider(
            create: (_) => di.sl<WalletCubit>(),
            child: AddWalletPage(),
          ),
        );
      //transactions
      case transactions:
        return _buildRoute(
          settings,
          MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => di.sl<TransactionCubit>()..loadAllTransactions(),
              ),
              BlocProvider(
                create: (_) => di.sl<CategoryCubit>()..loadCategory(),
              ),
              BlocProvider(create: (_) => di.sl<WalletCubit>()..loadWallets()),
            ],
            child: const TransactionsPage(),
          ),
        );

      default:
        return _buildRoute(settings, const _PageNotFound());
    }
  }

  static MaterialPageRoute _buildRoute(RouteSettings settings, Widget page) {
    return MaterialPageRoute(settings: settings, builder: (_) => page);
  }
}

class _PageNotFound extends StatelessWidget {
  const _PageNotFound();

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('الصفحة غير موجودة')));
  }
}
