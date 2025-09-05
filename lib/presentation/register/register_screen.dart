import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:smartsave/core/app_export.dart';
import 'package:smartsave/services/api_service.dart';
import 'package:smartsave/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.lightTheme.colorScheme.primary,
              AppTheme.lightTheme.colorScheme.primary.withOpacity(0.8),
              AppTheme.lightTheme.colorScheme.secondary.withOpacity(0.6),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 10.h),
                  _buildLogo(),
                  SizedBox(height: 2.h),
                  _buildAppName(),
                  SizedBox(height: 6.h),
                  _buildUsernameField(),
                  SizedBox(height: 2.h),
                  _buildEmailField(),
                  SizedBox(height: 2.h),
                  _buildPasswordField(),
                  SizedBox(height: 4.h),
                  _buildRegisterButton(),
                  SizedBox(height: 2.h),
                  _buildLoginPrompt(),
                  SizedBox(height: 5.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Center(
        child: CustomIconWidget(
          iconName: 'bookmark',
          color: AppTheme.lightTheme.colorScheme.primary,
          size: 10.w,
        ),
      ),
    );
  }

  Widget _buildAppName() {
    return Text(
      'Stash-It',
      style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildUsernameField() {
    return TextField(
      controller: _usernameController,
      decoration: _buildInputDecoration('Username', 'person'),
      style: const TextStyle(color: Colors.black54),
    );
  }

  Widget _buildEmailField() {
    return TextField(
      controller: _emailController,
      decoration: _buildInputDecoration('Email', 'email'),
      style: const TextStyle(color: Colors.black54),
      keyboardType: TextInputType.emailAddress,
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: _passwordController,
      decoration: _buildInputDecoration('Password', 'lock'),
      obscureText: true,
      style: const TextStyle(color: Colors.black54),
    );
  }

  InputDecoration _buildInputDecoration(String hintText, String iconName) {
    IconData getIcon(String name) {
      switch (name) {
        case 'person':
          return Icons.person_outline;
        case 'lock':
          return Icons.lock_outline;
        case 'email':
          return Icons.email_outlined;
        default:
          return Icons.help_outline;
      }
    }

    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.black54),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 12.0, right: 8.0),
        child: Icon(getIcon(iconName), color: Colors.black26),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: Colors.white),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: Colors.white, width: 2),
      ),
      contentPadding:
          const EdgeInsets.symmetric(vertical: 18.0, horizontal: 12.0),
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          final success =
              await Provider.of<AuthService>(context, listen: false).register(
            _usernameController.text,
            _emailController.text,
            _passwordController.text,
          );
          if (success) {
            Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Registration failed. Please try again.')),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.lightTheme.colorScheme.primary,
          padding: EdgeInsets.symmetric(vertical: 2.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        child: Text(
          'Register',
          style: AppTheme.lightTheme.textTheme.labelLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Already have an account? ",
          style: TextStyle(color: Colors.white.withOpacity(0.8)),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          },
          child: const Text(
            'Login',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
