import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:foodplanner/components/button.dart';
import 'package:foodplanner/components/text_field.dart';
import 'package:foodplanner/config/colors.dart';
import 'package:foodplanner/config/text_styles.dart';
// import 'package:foodplanner/routes/paths.dart';
import 'package:foodplanner/services/api_config.dart';
import 'package:foodplanner/pages/forgotPasswordPage.dart';
import 'signupPage.dart';
import 'package:foodplanner/services/fetch_auth.dart';
// import 'package:go_router/go_router.dart';
import 'package:foodplanner/models/user_roles.dart';
import 'package:foodplanner/pages/createPupilPage.dart';
import 'package:foodplanner/pages/landingPageGuardian.dart';
import 'package:foodplanner/pages/landingPageTeacher.dart';


//test push
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  static final AuthService authService = AuthService(apiUrl: ApiConfig.baseUrl);

  @override
  LoginPageState createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  // Text editing controllers
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  // Text error messages
  String emailError = '';
  String passwordError = '';

  void updateErrorState(String field, String error) {
    setState(() {
      switch (field) {
        case 'Email':
          emailError = error;
          break;
        case 'Password':
          passwordError = error;
          break;
      }
    });
  }

  void handleErrors(Map<String, dynamic> error) {
    if (error['Message'] != null) {
      updateErrorState('Email', ' ');
      updateErrorState('Password', error['Message'][0]);
    } else {
      updateErrorState(
          'Email', error['Email'] != null ? error['Email'][0] : '');
      updateErrorState(
          'Password', error['Password'] != null ? error['Password'][0] : '');
    }
  }

  void signUserIn(BuildContext context) async {
    if(usernameController.text.isEmpty && passwordController.text.isEmpty){
      setState(() {
        emailError = 'Email mangler';
        passwordError = 'Adgangskode mangler';
      });

    } else if (usernameController.text.isEmpty){
      setState(() {
        emailError  = 'Email mangler';
        passwordError = '';
      });

    }else if(passwordController.text.isEmpty){
      setState(() {
        emailError = '';
        passwordError = 'Adgangskode mangler';
      });
    } else {
      setState(() {
        emailError = '';
        passwordError = '';
      });
    }
    try {
      final role = await LoginPage.authService
          .fetchAuthData(usernameController.text, passwordController.text);
      
      if (!context.mounted){
        developer.log('buildcontext is not mounted, in $runtimeType');
        return;
      }

        developer.log('Login successful, role data: $role');
        developer.log('Has student role: ${role.hasRole(Role.pupil)}');
        developer.log('Has parent role: ${role.hasRole(Role.guardian)}');
        developer.log('Has teacher role: ${role.hasRole(Role.teacher)}');
        developer.log('Has admin role: ${role.hasRole(Role.admin)}');

        if (role.hasRole(Role.pupil)) {Navigator.push(context,MaterialPageRoute(builder: (context) => const CreatePupilPage()),);} 
        else if (role.hasRole(Role.guardian)){Navigator.push(context,MaterialPageRoute(builder: (context) => const GuardianLandingPageMadpakke()),);}
        else if (role.hasRole(Role.teacher)){Navigator.push(context,MaterialPageRoute(builder: (context) => const TeacherLandingPage()),);}
        // hør lige software om vi hvordan vi kan håndtere admin rollen på den her minecraft server -Niller
        // else if (role.hasRole(Role.admin)){Navigator.push(context,MaterialPageRoute(builder: (context) => const TeacherLandingPage()),);}
        // else {GoRouter.of(context).go(LOGIN_PAGE);}
        else {Navigator.push(context,MaterialPageRoute(builder: (context) => const LoginPage()),);}
  }
    catch (e) {
      if (e is AuthException) {
        handleErrors({'Message': [e.message]});
      } else if (e is NetworkException) {
        if (!context.mounted){
          developer.log('buildcontext is not mounted, in $runtimeType');
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Der opstod et problem ved login: ${e.message}'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 6),
          ),
        );
      } else {
        if (!context.mounted){
          developer.log('buildcontext is not mounted, in $runtimeType');
          return;
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Der opstod et ukendt problem ved login: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 6),
          ),
        );
      }
    }
  }

  void loginInpage() {}

  void directSignUpPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SignupPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            Container(
              child: Image(image: AssetImage('assets/images/logo.png'))
            ),

            Container(
              child: const Text('Egebakken')
            ),

            Container(
              child: const Text('GIRAF')
            ),
            
            Container(
              width: 754.0,
              height: 433.61,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Color(0xffF5F5F5)
              ),
              child: Column(
                children:[
                  Container(
                    padding: EdgeInsets.all(37.72),
                    child: Text('Log ind'),
                  ),

                  // Mangler korrekt padding for text fields
                  SizedBox(
                    width: 303,
                    height: 32,
                    child: TextField( // Mangler det der ligge ikon for den mand der
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Color(0xffEEEEEE),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12) 
                        ),
                        hintText: 'Brugernavn'
                      ),
                    ),
                  ),
                  
                  SizedBox(
                    width: 303,
                    height: 32,
                    child: TextField( // skal lige have det der låseikon ind et sted her
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Color(0xffEEEEEE),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)
                        ),
                        hintText: 'Kodeord'
                      ),
                    ),
                  ),
                ]
              ),
            )
          ]
        )
      )
    );
  }
  /*@override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox.square(
          dimension: 200,
          child: Text("Log Ind"))      
      )
    );
  }*/
}