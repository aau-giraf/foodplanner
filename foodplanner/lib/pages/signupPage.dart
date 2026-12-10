import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter_sficon/flutter_sficon.dart';
import 'package:foodplanner/components/button.dart';
import 'package:foodplanner/components/segmentButton.dart';
import 'package:foodplanner/components/text_field.dart';
// import 'package:foodplanner/config/colors.dart';
// import 'package:foodplanner/config/text_styles.dart';
import 'package:foodplanner/pages/loginPage.dart';
import 'package:foodplanner/routes/paths.dart';
import 'package:foodplanner/models/user_roles.dart';
import 'package:foodplanner/services/api_config.dart';
import 'package:foodplanner/services/fetch_auth.dart';
import 'package:foodplanner/services/user_service.dart';
import 'package:go_router/go_router.dart';
import 'package:foodplanner/components/passwordRequirements.dart';
import 'package:google_fonts/google_fonts.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  static final UserService userService = UserService(apiUrl: ApiConfig.baseUrl);

  @override
  State<SignupPage> createState() => _SignupState();
}

class _SignupState extends State<SignupPage> {

  // Variables for text field controllers 
  final firstNameController = TextEditingController(), 
        lastNameController = TextEditingController(),
        emailController = TextEditingController(),
        passwordController = TextEditingController(),
        confirmPasswordController = TextEditingController();

  // Focus nodes for each input field
  final FocusNode _firstNameFocus = FocusNode(),
                  _lastNameFocus = FocusNode(),
                  _emailFocus = FocusNode(),
                  _passwordFocus = FocusNode(),
                  _confirmPasswordFocus = FocusNode();

  // Boolean values for checking if text fields are active
  bool isFirstNameFocused = false,
       isLastNameFocused = false,
       isEmailFocused = false,
       isPasswordFocused = false,
       isConfirmPasswordFocused = false;

  // Regular expressions for validating full name, email, and password
  final RegExp nameRegExp = RegExp(r'^[a-z A-ZæøåÆØÅ]+$'),
              emailRegExp = RegExp(r'^[^@]+@[^@]+\.[^@]+$');

  // Regular expressions for password requirements
  final RegExp upperCase = RegExp(r'[A-ZÆØÅ]'),
              lowerCase = RegExp(r'[a-zæøå]'),
              digit = RegExp(r'\d');
  
  // Map for keeping track of password requirements
  Map<String, bool> passwordValidationStatus = {
    'hasUpperAndLowerCase': false,
    'hasDigit': false,
    'hasLength': false,
  };

    // Text error messages
  String firstNameError = '',
        lastNameError = '',
        emailError = '',
        passwordError = '',
        confirmPasswordError = '';

  // Getter for checking if any of the fields have an error    
  bool get hasError {
    return firstNameError.isNotEmpty ||
    lastNameError.isNotEmpty ||
    emailError.isNotEmpty ||
    passwordError.isNotEmpty ||
    confirmPasswordError.isNotEmpty;
  }

  Set<String> role = {'Parent'};

  List<ButtonSegment<String>> segments = [
    ButtonSegment(
      value: 'Parent',
      label: Text('Forældre'),
      icon: SFIcon(SFIcons.sf_figure_and_child_holdinghands),
    ),
    ButtonSegment(
      value: 'Teacher',
      label: Text('Lærer'),
      icon: SFIcon(SFIcons.sf_graduationcap_fill),
    ),
  ];

  @override
  void initState() {
    super.initState();

    //Added listener for checking if the user is active in input fields
    _firstNameFocus.addListener(_onFocusChange);
    _lastNameFocus.addListener(_onFocusChange);
    _emailFocus.addListener(_onFocusChange);
    _passwordFocus.addListener(_onFocusChange);
    _confirmPasswordFocus.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _firstNameFocus.removeListener(_onFocusChange);
    _lastNameFocus.removeListener(_onFocusChange);
    _emailFocus.removeListener(_onFocusChange);
    _passwordFocus.removeListener(_onFocusChange);
    _confirmPasswordFocus.removeListener(_onFocusChange);

    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  // Changing current state based on which input field is active
  void _onFocusChange() {
    setState(() {
      isFirstNameFocused = _firstNameFocus.hasFocus;
      isLastNameFocused = _lastNameFocus.hasFocus;
      isEmailFocused = _emailFocus.hasFocus;
      isPasswordFocused = _passwordFocus.hasFocus;
      isConfirmPasswordFocused = _confirmPasswordFocus.hasFocus;
    });
  }

  void roleChange(Set<String> value) {
    setState(() {
      role = value;
    });
  }

  // Validating if name complies with regular expression
  void validateName(String name, String field){
    String errorMessage = '';
    if (!nameRegExp.hasMatch(name) && name.isNotEmpty) {
      errorMessage = 'Dit navn må kun indholde bogstaver.';
    }
    setState(() {
      if (field == 'first'){
        firstNameError = errorMessage;
      } else if (field == 'last'){
        lastNameError = errorMessage;
      }
    });
  }

  // Validating if email complies with regular expression
  void validateEmail(String email){
    setState(() {
      if (!emailRegExp.hasMatch(email) && email.isNotEmpty) {
        emailError = 'Det er ikke en gyldig email.';
      } else {
        emailError = '';
      }
    });
  }

  // Validate if content in password complies with requirements
  void validatePasswordRequirements(String password){
    setState(() {
      // Initialization of variables for dynamic update of requirements in list
      passwordValidationStatus['hasUpperAndLowerCase'] = (password.contains(upperCase) && password.contains(lowerCase));
      passwordValidationStatus['hasDigit'] = password.contains(digit);
      passwordValidationStatus['hasLength'] = (password.length > 7 && password.length < 31);

      // Logic for handling error
      if (password.isNotEmpty && (!password.contains(upperCase) || !password.contains(lowerCase) ||
        !password.contains(digit) || password.length < 8 ||
        password.length > 30)) {
          passwordError = 'Adgangskoden overholder ikke alle krav.';
      } else {
        passwordError = '';
      }
    });
  }

  // Validate the input field for confirming password
  void validateConfirmPassword(String password, String confirmPassword){
    setState(() {
      if (password != confirmPassword && confirmPassword.isNotEmpty) {
        confirmPasswordError = 'Adgangskoderne matcher ikke.';
      } else {
        confirmPasswordError = '';
      }
    });
  }

  // Function for updating error message for password and confirm password dynamically 
  void validatePassword(String password, String confirmPassword){
    validatePasswordRequirements(password);
    validateConfirmPassword(password, confirmPassword);
  }

  //Function to validate all form inputs before signing user up
  void validateAllInputs(BuildContext context) {
    String firstName = firstNameController.text.trim();
    String lastName = lastNameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String confirmPassword = confirmPasswordController.text.trim();

    validateName(firstName, 'first');
    validateName(lastName, 'last');
    validateEmail(email);
    validatePassword(password, confirmPassword);

    // Proceed with sign-up logic if every input is validated
    if(!hasError) {
      signUserUp(
        context, firstName, lastName, email, password, confirmPassword, role);
    }
  }

  void handleErrors(Map<String, dynamic> error) {
   setState(() {
    firstNameError = error['First_name'] != null ? error['First_name'][0] : '';
    lastNameError = error['Last_name'] != null ? error['Last_name'][0] : '';
    emailError = error['Email'] != null ? error['Email'][0] : '';
    passwordError = error['Password'] != null ? error['Password'][0] : '';
   });
  }

  //Placeholder function for sign-up logic
  void signUserUp(
      BuildContext context,
      String firstName,
      String lastName,
      String email,
      String password,
      String confirmPassword,
      Set<String> role) async {
    try {
      final response = await SignupPage.userService
          .createUser(firstName, lastName, email, password, role.first);

      if (!context.mounted) return;

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bruger oprettet!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );
        try {
          final role = await LoginPage.authService.fetchAuthData(email, password);
          
          if (!context.mounted) {
            developer.log('Context was unmounted after fetchAuthData in $runtimeType');
            return;
          }
          

        if(role.hasRole(Role.pupil)){GoRouter.of(context).go(STUDENT_CREATE);}
        else if(role.hasRole(Role.guardian)){GoRouter.of(context).go('/signup/create-child');}
        else {GoRouter.of(context).go(UNAUTHORIZED);}

/*           switch (role) {
            case Role.student:
              GoRouter.of(context).go(STUDENT_CREATE);
              break;
            case Role.parent:  // Add parent case
              GoRouter.of(context).go('/signup/create-child');
              break;
            default:
              GoRouter.of(context).go(UNAUTHORIZED);
              break;
          } */
        } catch (e) {
          if (!context.mounted) {
            developer.log('Context was unmounted during error handling in $runtimeType');
            return;
          }}
      } else {
        var error = jsonDecode(response.body);
        handleErrors(error);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fejl ved oprettelse af bruger: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
    }
  }

  // check if any of the input fields are empty
  bool fieldsNotEmpty() {
    return firstNameController.text.isNotEmpty &&
        lastNameController.text.isNotEmpty &&
        emailController.text.isNotEmpty &&
        passwordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty;
  }


  @override // all styling of the login page begins here
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Color(0xffFBF8F5),
      body: Center(
        child: Column(
          children: [
            SizedBox(
              height: 150,
            ),

            Container(
              child: Image(image: AssetImage('assets/images/logo.png'),
              width: 112,
              height: 112)
            ),

            Text ('Egebakken', style: GoogleFonts.lexend (fontSize: 40, color: Color(0xff0000000))),

            Text ('GIRAF', style: GoogleFonts.lexend (fontSize: 40, color: Color(0xff000000))),
            
            Container( // following container is where all the functionality of the page is stored
              width: 754.0,
              height: 433.61,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow (
                  color: Color.fromRGBO(0, 0, 0, 0.250),
                  offset: const Offset(
                    0, 4,
                  ),
                  blurRadius: 4.0
                )],
                color: Color(0xffF5F5F5)
              ),
              child: Column(
                children:[
                  Container(
                    padding: EdgeInsets.all(37.72),
                    child: Text('Opret Bruger', style: GoogleFonts.lexend(fontSize: 32, color: Color(0xff0000000))),
                  ),

                  SizedBox(
                    height: 0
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
                        hintText: 'Brugernavn',
                        hintStyle: GoogleFonts.lexend(fontSize: 15),
                      ),
                    ),
                  ),
                  
                  SizedBox( // This box has no purpose other than adding spacing between the text fields
                    height: 16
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
                        hintText: 'Kodeord',
                        hintStyle: GoogleFonts.lexend(fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox( // This box has no purpose other than adding spacing between the text fields
                    height: 16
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
                        hintText: 'Fornavn',
                        hintStyle: GoogleFonts.lexend(fontSize: 15),
                      ),
                    ),
                  ),

                  SizedBox( // This box has no purpose other than adding spacing between the text fields
                    height: 16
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
                        hintText: 'Efternavn',
                        hintStyle: GoogleFonts.lexend(fontSize: 15),
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 25
                  ),

                  Container(
                    width: 223,
                    height: 1,
                    decoration: BoxDecoration(
                      color: Color(0xffFEB755)
                    ),
                  ),

                  SizedBox(
                    height: 12,
                  ),

                  ButtonTheme(
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12))
                    ),
                    child: ElevatedButton(
                      onPressed: fieldsNotEmpty() && !hasError ? () => validateAllInputs(context) : null,
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromWidth(120), // jeg ved ikke hvorfor at jeg ikke må tilføje højde også. Fuck me I guess...
                        backgroundColor: Color(0xffFE9923),
                      ),

                      child: Text('Opret', style: GoogleFonts.lexend(fontSize: 24, color: Color(0xffFFFFFFF)),)
                      /*
                      child: Text('Opret',
                        style: TextStyle(
                          fontSize: 24,
                          fontFamily: 'Lexend',
                          color: Color(0xffFFFFFF),
                        ),
                      )
                      */
                    ),
                  ),
                  
                  SizedBox(
                    height: 15,
                  ),
  
                  ButtonTheme(
                    child: TextButton(
                      onPressed: (){ // sends the user to the forgotPassWordPage.dart (forgotPassWordPage needs a serious fucking redesign)
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context)=> const LoginPage())
                        );
                      }, 
                      child: Text('Har du allerede en bruger? Log ind',
                        style: GoogleFonts.lexend(fontSize: 15, color: Color(0xff2196F3),)
                      )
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