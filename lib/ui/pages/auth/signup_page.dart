import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popup_app/app/configs/theme.dart';
import 'package:popup_app/app/configs/colors.dart';
import 'package:popup_app/ui/bloc/auth_cubit.dart';
import 'package:popup_app/ui/widgets/glass_container.dart';
import 'package:popup_app/data/user_model.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({Key? key}) : super(key: key);

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _majorController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  YearInSchool _selectedYear = YearInSchool.freshman;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _majorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryColor.withOpacity(0.8),
              AppColors.primaryColor,
              const Color(0xFF1A1A2E),
            ],
          ),
        ),
        child: SafeArea(
          child: BlocListener<AuthCubit, AuthState>(
            listener: (context, state) {
              if (state is AuthError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              } else if (state is AuthAuthenticated) {
                Navigator.pushReplacementNamed(context, '/home');
              }
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Header
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Join PopUp',
                            textAlign: TextAlign.center,
                            style: AppTheme.whiteTextStyle.copyWith(
                              fontSize: 24,
                              fontWeight: AppTheme.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48), // Balance the back button
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Sign Up Form
                    GlassContainer(
                      padding: const EdgeInsets.all(24),
                      color: Colors.white.withOpacity(0.1),
                      child: Column(
                        children: [
                          // First Name & Last Name Row
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _firstNameController,
                                  style: AppTheme.whiteTextStyle,
                                  decoration: _buildInputDecoration(
                                    'First Name',
                                    Icons.person_outline,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _lastNameController,
                                  style: AppTheme.whiteTextStyle,
                                  decoration: _buildInputDecoration(
                                    'Last Name',
                                    Icons.person_outline,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Email Field
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: AppTheme.whiteTextStyle,
                            decoration: _buildInputDecoration(
                              'University Email',
                              Icons.email_outlined,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!value.contains('@') || !value.endsWith('.edu')) {
                                return 'Please enter a valid university email (.edu)';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Major Field
                          TextFormField(
                            controller: _majorController,
                            style: AppTheme.whiteTextStyle,
                            decoration: _buildInputDecoration(
                              'Major (Optional)',
                              Icons.school_outlined,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Year Dropdown
                          DropdownButtonFormField<YearInSchool>(
                            value: _selectedYear,
                            style: AppTheme.whiteTextStyle,
                            dropdownColor: AppColors.primaryColor,
                            decoration: _buildInputDecoration(
                              'Year in School',
                              Icons.calendar_today_outlined,
                            ),
                            items: YearInSchool.values.map((year) {
                              return DropdownMenuItem(
                                value: year,
                                child: Text(
                                  _getYearDisplayName(year),
                                  style: AppTheme.whiteTextStyle,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedYear = value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 16),

                          // Password Field
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            style: AppTheme.whiteTextStyle,
                            decoration: _buildInputDecoration(
                              'Password',
                              Icons.lock_outlined,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.white70,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Confirm Password Field
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: !_isConfirmPasswordVisible,
                            style: AppTheme.whiteTextStyle,
                            decoration: _buildInputDecoration(
                              'Confirm Password',
                              Icons.lock_outlined,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isConfirmPasswordVisible
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.white70,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please confirm your password';
                              }
                              if (value != _passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Sign Up Button
                          BlocBuilder<AuthCubit, AuthState>(
                            builder: (context, state) {
                              final isLoading = state is AuthLoading;
                              return SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : _handleSignUp,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppColors.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(
                                          'Create Account',
                                          style: AppTheme.blackTextStyle.copyWith(
                                            fontSize: 16,
                                            fontWeight: AppTheme.semiBold,
                                          ),
                                        ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Login Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: AppTheme.whiteTextStyle.copyWith(
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            'Login',
                            style: AppTheme.whiteTextStyle.copyWith(
                              fontWeight: AppTheme.semiBold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(
    String labelText,
    IconData prefixIcon, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: AppTheme.whiteTextStyle.copyWith(
        color: Colors.white.withOpacity(0.7),
      ),
      prefixIcon: Icon(
        prefixIcon,
        color: Colors.white70,
      ),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.3),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.3),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.white,
        ),
      ),
    );
  }

  String _getYearDisplayName(YearInSchool year) {
    switch (year) {
      case YearInSchool.freshman:
        return 'Freshman';
      case YearInSchool.sophomore:
        return 'Sophomore';
      case YearInSchool.junior:
        return 'Junior';
      case YearInSchool.senior:
        return 'Senior';
      case YearInSchool.graduate:
        return 'Graduate Student';
    }
  }

  void _handleSignUp() {
    if (_formKey.currentState!.validate()) {
      final universityName = _extractUniversityName(_emailController.text.trim());
      
      context.read<AuthCubit>().signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        universityName: universityName,
        major: _majorController.text.trim().isEmpty ? null : _majorController.text.trim(),
        yearInSchool: _selectedYear,
      );
    }
  }

  String _extractUniversityName(String email) {
    final domain = email.split('@').last;
    final domainParts = domain.split('.');
    if (domainParts.isNotEmpty) {
      return domainParts.first.split('').map((e) {
        return domainParts.first.indexOf(e) == 0 ? e.toUpperCase() : e;
      }).join() + ' University';
    }
    return 'University';
  }
}
