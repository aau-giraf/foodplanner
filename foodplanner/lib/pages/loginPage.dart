// Following page handles the login function with callbacks to API and visual design. First part is the login handling and second part is the visual design itself

import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:foodplanner/components/button.dart';
// import 'package:foodplanner/components/text_field.dart';
// import 'package:foodplanner/config/colors.dart';
// import 'package:foodplanner/config/text_styles.dart'; // This shit can fuck right off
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
import 'package:google_fonts/google_fonts.dart';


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

  @override // all styling of the login page begins here
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Color(0xffFBF8F5),
      body: Center(
        child: Column(
          children: [
            // empty sized boxes have been used for spacing in the application. This is honestly just lazy but it works...
            SizedBox(height: 150), // Spacing
            
            Container(child: Image(image: AssetImage('assets/images/logo.png'), width: 112, height: 112)), // Main GIRAF Logo

            Text('Egebakken', style: GoogleFonts.lexend (fontSize: 40, color: Color(0xff000000))),

            Text('GIRAF', style: GoogleFonts.lexend (fontSize: 40, color: Color(0xff000000))),
            
            Container( // following container is where all the functionality of the page is stored
              width: 754.0, height: 433.61,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Color(0xffF5F5F5),
                boxShadow: [BoxShadow (
                  color: Color.fromRGBO(0, 0, 0, 0.250),
                  offset: const Offset(0, 4),
                  blurRadius: 4.0
                )],
              ),
              child: Column(
                children:[
                  Container(
                    padding: EdgeInsets.all(37.72),
                    child: Text('Log ind', style: GoogleFonts.lexend(fontSize: 32)),
                  ),

                  SizedBox(height: 0), // Spacing

                  // Mangler korrekt padding for text fields
                  SizedBox(
                    width: 303,
                    height: 32,
                    child: TextField(
                      
                       // Mangler det der ligge ikon for den mand der
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Color(0xffEEEEEE),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        
                        hintText: 'Brugernavn',
                        hintStyle: GoogleFonts.lexend(fontSize: 15),

                        // Makes the minimum constraints of prefixIcon smaller since default is 48px by 48px
                        prefixIconConstraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                        isDense: true,

                        prefixIcon: Padding(
                          padding: EdgeInsetsGeometry.fromLTRB(13, 6, 11, 7),
                          child: Image (image: AssetImage ('assets/images/usernameIcon.png'), width: 18, height: 19,),
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 16), // Spacing

                  Container(
                    width: 303, height:32,
                    constraints: BoxConstraints(maxWidth: 303, maxHeight: 32),
                    
                    decoration: BoxDecoration(
                      color:  Color(0xffEEEEEEE),
                      borderRadius: BorderRadius.circular(12),
                      border: BoxBorder.all(color: Color(0xffD0CFCF))
                    ),

                    child: Row (crossAxisAlignment: CrossAxisAlignment.center, children: [
                      SizedBox(width:13), // spacing
                      Image (image: AssetImage('assets/images/passwordIcon.png'), width: 16, height: 20),
                      
                      Expanded (
                        child: TextField(
                          textAlignVertical: TextAlignVertical(y: 1),
                          decoration: InputDecoration(
                            isDense: true,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            hintText: 'Kodeord',
                            hintStyle: GoogleFonts.lexend(fontSize:15),
                            filled: false,

                            prefixIconConstraints: const BoxConstraints(minHeight: 15, minWidth: 15),
                          )
                        ),
                      )
                    ],),
                  ),
                  
                  /*Container(
                    width: 303,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Color(0xffEEEEEEE)
                    ),

                    child: Row (children: [
                      //Image (image: AssetImage('assets/images/passwordIcon.png'), width: 16, height: 20),
                      TextField(
                        
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Color(0xffEEEEEE),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          hintText: 'Kodeord',
                          hintStyle: GoogleFonts.lexend(fontSize: 15),

                          // Makes the minimum constraints of prefixIcon smaller since default is 48px by 48px
                          prefixIconConstraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                          isDense: true,

                          // Lock icon for the password text field
                          /*prefixIcon: Padding(
                            padding: EdgeInsetsGeometry.fromLTRB(14, 4, 12, 8),
                            child: Image(image: AssetImage('assets/images/passwordIcon.png'), width:16, height:20,)
                          ), */
                        ),
                      ),
                    ])
                  ),*/

                  SizedBox(height: 30),
                  
                  ButtonTheme(
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12))
                    ),
                    child: ElevatedButton(
                      onPressed: () => signUserIn(context),
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromWidth(120), // jeg ved ikke hvorfor at jeg ikke må tilføje højde også. Fuck me I guess...
                        backgroundColor: Color(0xffFE9923),
                      ),
                      child: Text('Login', style: GoogleFonts.lexend(fontSize: 24, color: Color(0xffFFFFFF)),)
                    ),
                  ),

                  SizedBox(height: 15),

                  ButtonTheme(
                    child: TextButton(
                      onPressed: (){
                        Navigator.push(context,
                        MaterialPageRoute(builder: (context)=> SignupPage())
                        );
                      }, 
                      child: Text('Opret Bruger', style: GoogleFonts.lexend(fontSize: 15, color: Color(0xff2196F3),))
                    )
                  ),

                  SizedBox(height: 15,),

                  Container(
                    width: 223,
                    height: 1,
                    decoration: BoxDecoration(color: Color(0xff2196F3)),
                  ),
                  
                  SizedBox(height: 15,),
  
                  ButtonTheme(
                    child: TextButton(
                      onPressed: (){ // sends the user to the forgotPassWordPage.dart (forgotPassWordPage needs a serious fucking redesign)
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context)=> const ForgotPasswordPage())
                        );
                      }, 
                      child: Text('Glemt Kodeord?', style: GoogleFonts.lexend(fontSize: 15, color: Color(0xff2196F3),))
                    )
                  ),
                ]
              ),
            )
          ]
        )
      )
    );
  }
}