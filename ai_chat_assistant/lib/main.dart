// import 'package:ai_chat_assistant/core/config/app_config.dart';
// import 'package:ai_chat_assistant/core/network/gemini_client.dart';
// import 'package:dio/dio.dart';
import 'package:ai_chat_assistant/core/dependencies/init_dependencies.dart';
// import 'package:ai_chat_assistant/core/network/gemini_client.dart';
import 'package:ai_chat_assistant/core/theme/app_theme.dart';
// import 'package:ai_chat_assistant/feature/chat/data/datasource/chat_remote_datasource.dart';
// import 'package:ai_chat_assistant/feature/chat/data/repository/chat_repository_impl.dart';
// import 'package:ai_chat_assistant/feature/chat/domain/entity/message_entity.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/bloc/chat_bloc.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/bloc/chat_event.dart';
// import 'package:ai_chat_assistant/feature/chat/presentation/pages/chat_page.dart';
import 'package:ai_chat_assistant/feature/splash/splash.dart';
import 'package:flutter/foundation.dart';
// import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> main() async {
  // debugPrint('API key loaded: ${AppConfig.hasApiKey}');
  // final dio = GeminiClient.create();
  // try {
  //   final res = await dio.post(
  //     '/models/${AppConfig.geminiModel}:generateContent',
  //     data: {
  //       'contents': [
  //         {
  //           'role': 'user',
  //           'parts': [
  //             {'text': 'What is BLoC in one sentence?'},
  //           ],
  //         },
  //       ],
  //     },
  //   );
  //   debugPrint(res.data['candidates'][0]['content']['parts'][0]['text']);
  // } on DioException catch (e) {
  //   debugPrint('Gemini error: ${e.response?.statusCode}');
  // }

  // final repo = ChatRepositoryImpl(ChatRemoteDatasource(GeminiClient.create()));
  // final history = [
  //   const MessageEntity(
  //     id: '1',
  //     role: MessageRole.user,
  //     text: 'Explain Clean Architecture in 5 sentences.',
  //   ),
  // ];

  // try {
  //   await for (final piece in repo.sendMessage(history)) {
  //     debugPrint('PIECE: $piece');
  //   }
  // } on DioException catch (e) {
  //   debugPrint('Gemini error: ${e.response?.statusCode}');
  // }
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Web only: on big screens text looks small, so it is enlarged a little.
  static const _webTextScale = 1.15;
  static const _webWideBreakpoint = 700.0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saran AI',
      debugShowCheckedModeBanner: false,
      // Web and desktop default to smaller buttons and tighter spacing.
      // These two settings make every platform use the Android sizes.
      theme: AppTheme.light.copyWith(
        visualDensity: VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      darkTheme: AppTheme.dark.copyWith(
        visualDensity: VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      themeMode: ThemeMode.dark,
      builder: (context, child) {
        if (!kIsWeb) return child!; // Android and iOS are left untouched.

        final media = MediaQuery.of(context);
        final scale = media.size.width >= _webWideBreakpoint
            ? _webTextScale
            : 1.0;

        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        );
      },
      home: BlocProvider(
        create: (_) =>
            serviceLocator<ChatBloc>()..add(const LoadHistoryEvent()),
        child: const SplashPage(),
      ),
    );
  }
}
