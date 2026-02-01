import 'package:allen/core/di/injection_container.dart' as di;
import 'package:allen/features/assistant/presentation/bloc/assistant_bloc.dart';
import 'package:allen/features/assistant/presentation/pages/assistant_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShadApp(
      debugShowCheckedModeBanner: false,
      darkTheme: ShadThemeData(
        brightness: Brightness.dark,
        colorScheme: const ShadSlateColorScheme.dark(),
      ),
      themeMode: ThemeMode.dark,
      home: BlocProvider(
        create: (context) => di.sl<AssistantBloc>(),
        child: const AssistantPage(),
      ),
    );
  }
}
