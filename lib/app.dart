import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drop_to_knowledge/application/controllers/share_handler_controller.dart';
import 'package:drop_to_knowledge/core/theme/app_theme.dart';
import 'package:drop_to_knowledge/presentation/router/app_router.dart';

class DropToKnowledgeApp extends ConsumerStatefulWidget {
  const DropToKnowledgeApp({super.key});

  @override
  ConsumerState<DropToKnowledgeApp> createState() =>
      _DropToKnowledgeAppState();
}

class _DropToKnowledgeAppState extends ConsumerState<DropToKnowledgeApp> {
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
      title: 'DropToKnowledge',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
