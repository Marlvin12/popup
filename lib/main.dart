import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popup_app/app/configs/theme.dart';
import 'package:popup_app/app/resources/constant/named_routes.dart';
import 'package:popup_app/app/services/supabase_service.dart';
import 'package:popup_app/ui/bloc/auth_cubit.dart';
import 'package:popup_app/ui/bloc/event_cubit.dart';
import 'package:popup_app/ui/pages/main_navigation_page.dart';
import 'package:popup_app/ui/pages/profile_page.dart';
import 'package:popup_app/ui/pages/onboarding_page.dart';
import 'package:popup_app/ui/pages/event_details_page.dart';
import 'package:popup_app/ui/pages/create_event_page.dart';
import 'package:popup_app/ui/pages/auth/login_page.dart';
import 'package:popup_app/ui/pages/auth/signup_page.dart';
import 'package:popup_app/ui/pages/startup_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await SupabaseService.initialize();
  } catch (e) {
    print('Error initializing Supabase: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(),
        ),
        BlocProvider<EventCubit>(
          create: (context) => EventCubit(),
        ),
      ],
      child: MaterialApp(
        title: 'PopUp',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/startup',
        onGenerateRoute: (RouteSettings settings) {
          switch (settings.name) {
            case '/startup':
              return MaterialPageRoute(builder: (context) => const StartupPage());
            case '/login':
              return MaterialPageRoute(builder: (context) => const LoginPage());
            case '/signup':
              return MaterialPageRoute(builder: (context) => const SignUpPage());
            case '/onboarding':
              return MaterialPageRoute(builder: (context) => const OnboardingPage());
                               case '/home':
                   case NamedRoutes.homeScreen:
                     return MaterialPageRoute(builder: (context) => const MainNavigationPage());
            case NamedRoutes.profileScreen:
              return MaterialPageRoute(
                builder: (context) => const ProfilePage(),
              );
            case '/create-event':
              return MaterialPageRoute(builder: (context) => const CreateEventPage());
            case '/event-details':
              final event = settings.arguments;
              if (event != null) {
                return MaterialPageRoute(
                  builder: (context) => EventDetailsPage(event: event as dynamic),
                );
              }
              return MaterialPageRoute(builder: (context) => const MainNavigationPage());
            default:
              return MaterialPageRoute(builder: (context) => const LoginPage());
          }
        },
      ),
    );
  }
}
