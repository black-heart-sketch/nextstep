import 'package:flutter/material.dart';
import 'package:nextstep/api/admission/admission_controller.dart';
import 'package:nextstep/screens/admin/manage_users_screen.dart';
import 'package:nextstep/screens/mannageUniverityProfile.dart';
import 'package:nextstep/screens/school_admin/admission_requests_screen.dart';
import 'package:nextstep/ui/entry_point.dart';
import 'screens/splash.dart';
import 'screens/intro_slider.dart';
import 'screens/home.dart';
import 'screens/login.dart';
import 'screens/signup.dart';
import 'screens/universities.dart';
import 'ui/theme.dart';
import 'package:provider/provider.dart';
import 'provider/ip_address_provider.dart';
import 'api/user_db/user_controller.dart';
import 'package:nextstep/api/universities/controller.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:nextstep/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NetworkProvider()),
        ChangeNotifierProvider(create: (_) => UserController()),
        ChangeNotifierProvider(create: (_) => UniversityController()),
        ChangeNotifierProvider(create: (_) => AdmissionRequestController()),
      ],
      child: MaterialApp(
        title: 'NextStep',
        
        theme: AppTheme.light(),
        debugShowCheckedModeBanner: false,
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (context) => const SplashScreen(),
          IntroSlider.routeName: (context) => const IntroSlider(),
          HomeScreen.routeName: (context) => const HomeScreen(),
          LoginScreen.routeName: (context) => const LoginScreen(),
          SignupScreen.routeName: (context) => const SignupScreen(),
          UniversitiesScreen.routeName: (context) => const UniversitiesScreen(),
          EntryPoint.routeName: (context) => const EntryPoint(),
          UniversityManagementPage.routeName: (context) => const UniversityManagementPage(),
          ManageUsersScreen.routeName: (context) => const ManageUsersScreen(),
          AdmissionRequestsScreen.routeName: (context) => const AdmissionRequestsScreen(),
        },
      ),
    );
  }
}
