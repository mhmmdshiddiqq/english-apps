import 'package:aplikasi_bahasa_inggris/pages/auth/register/register_page.dart';
import 'package:aplikasi_bahasa_inggris/services/authentications_services.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_bottom_navigation_bar.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_button.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_functions.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_loading.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_text_from_field.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isObscure = true;

  final _authServices = AuthenticationsServices();
  final _sharedFunction = SharedFunctions();

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      await _authServices
          .signInWithEmailAndPassword(
            _emailController.text,
            _passwordController.text,
          )
          .then((value) {
            if (value is String) {
              _showSnackBar('Email or Password is Wrong! Please Try Again!');
            } else {
              _navigatedToPage();
            }
          });

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() {
      _isLoading = true;
    });
    await _authServices.googleSignInMethod().then((value) {
      value == null
          ? _showSnackBar('Login Failed, Please Try Again!')
          : _navigatedToPage();
    });
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _showSnackBar(String message) async {
    _sharedFunction.showSnackBar(context, message: message);
  }

  Future<void> _navigatedToPage() async {
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const SharedBottomNavigationBar(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.5, 1.0],
            colors: [Colors.blue[800]!, Colors.blue[800]!, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      Image.asset('assets/images/BG-Black.png', height: 250),
                      const SizedBox(height: 20),
                      Card(
                        color: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 24,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SharedTextFromField(
                                title: 'Email',
                                controller: _emailController,
                                labelText: 'Input your email here',
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Please input your email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              SharedTextFromField(
                                title: 'Password',
                                controller: _passwordController,
                                labelText: 'Input your password here',
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Please input your password';
                                  }
                                  return null;
                                },
                                obsecureText: _isObscure,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isObscure
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isObscure = !_isObscure;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                              SharedButton(
                                title:
                                    _isLoading
                                        ? SharedLoading()
                                        : Text('Login'),
                                onPressed: _isLoading ? null : _login,
                              ),
                              const SizedBox(height: 24),
                              const Divider(indent: 100, endIndent: 100),
                              const Text(
                                'Or continue with',
                                style: TextStyle(color: Colors.grey),
                              ),
                              const Divider(indent: 100, endIndent: 100),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: _isLoading ? null : _loginWithGoogle,
                                child: CircleAvatar(
                                  backgroundColor: Colors.grey[100],
                                  radius: 30,
                                  child: Image.asset(
                                    'assets/images/google.png',
                                    height: 30,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('Don\'t have an account?'),
                                  TextButton(
                                    onPressed:
                                        _isLoading
                                            ? null
                                            : () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (_) => const RegisterPage(),
                                              ),
                                            ),
                                    child: const Text(
                                      'Register Now',
                                      style: TextStyle(color: Colors.blue),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),

                      Container(
                        height: 100,
                        width: double.infinity,
                        child: Opacity(
                          opacity: 0.1,
                          child: Image.asset(
                            'assets/images/pattern_bg.png',
                            repeat: ImageRepeat.repeat,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
