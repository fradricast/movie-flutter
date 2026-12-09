import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:movies_test/bloc/bloc.dart';
import 'package:movies_test/config/config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  runApp(const MoviesApp());
}

class MoviesApp extends StatelessWidget {
  final String initialRoute;

  const MoviesApp({
    super.key,
    this.initialRoute = Routes.splashScreen,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: AppBloc.providers,
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark,
            navigatorKey: AppConfig.navigatorKey,
            scaffoldMessengerKey: AppConfig.scaffoldMessengerKey,
            initialRoute: initialRoute,
            onGenerateRoute: Routes.generateRoute,
          );
        },
      ),
    );
  }
}
