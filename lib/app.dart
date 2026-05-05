import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:catch_app/application/controllers/share_handler_controller.dart';
import 'package:catch_app/core/theme/app_theme.dart';
import 'package:catch_app/presentation/router/app_router.dart';

class CatchApp extends ConsumerStatefulWidget {
  const CatchApp({super.key});

  @override
  ConsumerState<CatchApp> createState() =>
      _CatchAppState();
}

class _CatchAppState extends ConsumerState<CatchApp> {
  @override
  void initState() {
    super.initState();
    // Defer until after the first frame so all providers are initialised.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(shareHandlerControllerProvider.notifier).startListening();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Catch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
