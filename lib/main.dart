import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_theme.dart';
import 'core/app_toast.dart';
import 'data/static_data.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const CatalogBootstrap());
}

/// تحميل الـ assets مرة واحدة مع حالة خطأ قابلة لإعادة المحاولة.
class CatalogBootstrap extends StatefulWidget {
  const CatalogBootstrap({super.key});
  @override
  State<CatalogBootstrap> createState() => _CatalogBootstrapState();
}

class _CatalogBootstrapState extends State<CatalogBootstrap> {
  late Future<AppState> _load = LocalCatalog.load().then(
    (catalog) => AppState(catalog: catalog),
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<AppState>(
    future: _load,
    builder: (context, snapshot) {
      if (snapshot.hasData) return ElsalabApp(state: snapshot.data!);
      return MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: snapshot.hasError
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('تعذر تحميل بيانات الكتالوج'),
                      TextButton(
                        onPressed: () => setState(() {
                          _load = LocalCatalog.load().then(
                            (catalog) => AppState(catalog: catalog),
                          );
                        }),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    },
  );
}

class ElsalabApp extends StatelessWidget {
  const ElsalabApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: state,
      child: MaterialApp(
        title: 'صيدلية السلاب',
        debugShowCheckedModeBanner: false,
        navigatorKey: appNavigatorKey,
        theme: AppTheme.light,
        // عربي + اتجاه من اليمين للشمال
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          // منع تكبير الخط الزيادة عشان التصميم ميبوظش
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: mq.textScaler.clamp(
                minScaleFactor: 0.9,
                maxScaleFactor: 1.15,
              ),
            ),
            child: ToastHost(child: child ?? const SizedBox.shrink()),
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
