import 'dart:io';

import 'package:aplikasi_bahasa_inggris/pages/auth/login/login_page.dart';
import 'package:aplikasi_bahasa_inggris/services/authentications_services.dart';
import 'package:aplikasi_bahasa_inggris/services/upload_storage_services.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_button.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_functions.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_loading.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_text_from_field.dart';
import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';

part 'widgets/image_picker.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  File? _image;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  bool _isLoading = false;
  bool _isObscure = true;

  final _authService = AuthenticationsServices();
  final _sharedFunction = SharedFunctions();
  final _storageService = UploadStorageServices();

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    try {
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      _sharedFunction.showSnackBar(context, message: e.toString());
    }
  }

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      if (_image != null) {
        final imageUrl = await _storageService.uploadImage(_image!);
        if (imageUrl != null) {
          await _authService
              .registerWithEmailAndPassword(
                email: _emailController.text,
                password: _passwordController.text,
                name: _nameController.text,
                phoneNumber: _phoneNumberController.text,
                imageUrl: imageUrl,
                joineedAt: DateTime.now(),
              )
              .then((value) {
                if (value is String) {
                  _showSnackBar(value);
                } else {
                  _navigatedToPage();
                }
              });
        } else {
          _showSnackBar('Failed to Upload Image');
        }
      } else {
        _showSnackBar('Please select a profile image');
      }

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showSnackBar(String message) async {
    _sharedFunction.showSnackBar(context, message: message);
  }

  void _navigatedToPage() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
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
            colors: [
              const Color.fromARGB(255, 21, 101, 192),
              const Color.fromARGB(255, 21, 101, 192),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      40,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child:
                                _image == null
                                    ? const CircleAvatar(
                                      radius: 50,
                                      backgroundColor: Colors.white,
                                      child: Icon(
                                        Icons.person,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                    )
                                    : CircleAvatar(
                                      radius: 50,
                                      backgroundImage: FileImage(_image!),
                                    ),
                          ),
                          _ImagePicker(pickImage: _pickImage),
                        ],
                      ),
                      const SizedBox(height: 30),

                      Card(
                        color: Colors.white,
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SharedTextFromField(
                                title: 'Name',
                                controller: _nameController,
                                labelText: 'Input your name here',
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please input your name';
                                  }
                                  if (value.length < 2) {
                                    return 'Name must be at least 2 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              SharedTextFromField(
                                title: 'Email',
                                controller: _emailController,
                                labelText: 'Input your email here',
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please input your email';
                                  }
                                  if (!RegExp(
                                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                  ).hasMatch(value)) {
                                    return 'Please enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              SharedTextFromField(
                                title: 'Phone Number',
                                controller: _phoneNumberController,
                                labelText: 'Input your phone number here',
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please input your phone number';
                                  }
                                  if (value.length < 10) {
                                    return 'Phone number must be at least 10 digits';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              SharedTextFromField(
                                title: 'Password',
                                controller: _passwordController,
                                labelText: 'Input your password here',
                                obsecureText: _isObscure,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please input your password';
                                  }
                                  if (value.length < 6) {
                                    return 'Password must be at least 6 characters';
                                  }
                                  return null;
                                },
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isObscure
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isObscure = !_isObscure;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: 24),
                              SharedButton(
                                title:
                                    _isLoading
                                        ? SharedLoading()
                                        : const Text('Register'),
                                onPressed: _isLoading ? null : _register,
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('Already have an account?'),
                                  TextButton(
                                    onPressed:
                                        _isLoading
                                            ? null
                                            : () {
                                              Navigator.pop(context);
                                            },
                                    child: const Text(
                                      'Login',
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
                        height: 80,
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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }
}
