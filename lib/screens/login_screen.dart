import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  final _formKey = GlobalKey<FormState>();

  String email = '';
  String password = '';
  String error = '';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Blob Decorations
          Positioned(
            top: -100,
            right: -50,
            child: _buildBlob(300, Color(0xFFBBE1FA).withOpacity(0.3)),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: _buildBlob(250, Color(0xFF3282B8).withOpacity(0.1)),
          ),
          SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 80.0, horizontal: 30.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(height: 50.0),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome Back',
                          style: GoogleFonts.outfit(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F4C75),
                            letterSpacing: -1,
                          ),
                        ).animate().fade(duration: 500.ms).slideX(begin: -0.2),
                        Text(
                          'Sign in to continue your journey',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ).animate().fade(delay: 200.ms, duration: 500.ms),
                      ],
                    ),
                    SizedBox(height: 60.0),
                    _buildTextField(
                      label: 'Email',
                      icon: Icons.email_outlined,
                      onChanged: (val) => setState(() => email = val),
                    ).animate().fade(delay: 300.ms).slideY(begin: 0.1),
                    SizedBox(height: 25.0),
                    _buildTextField(
                      label: 'Password',
                      icon: Icons.lock_outline,
                      isPassword: true,
                      onChanged: (val) => setState(() => password = val),
                    ).animate().fade(delay: 400.ms).slideY(begin: 0.1),
                    SizedBox(height: 45.0),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF0F4C75),
                          shape: RoundedRectangleHandle(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: loading
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text(
                                'Sign In',
                                style: GoogleFonts.outfit(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() => loading = true);
                            dynamic result = await _auth.signInWithEmail(email, password);
                            if (result == null) {
                              setState(() {
                                error = 'Incorrect credentials, please try again.';
                                loading = false;
                              });
                            }
                          }
                        },
                      ),
                    ).animate().fade(delay: 500.ms).scale(begin: const Offset(0.9, 0.9)),
                    SizedBox(height: 30.0),
                    Center(
                      child: TextButton(
                        child: RichText(
                          text: TextSpan(
                            text: 'Don\'t have an account? ',
                            style: GoogleFonts.outfit(color: Colors.grey[600]),
                            children: [
                              TextSpan(
                                text: 'Sign Up',
                                style: GoogleFonts.outfit(
                                  color: Color(0xFF3282B8),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, '/register');
                        },
                      ),
                    ).animate().fade(delay: 600.ms),
                    if (error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 20.0),
                        child: Center(
                          child: Text(
                            error,
                            style: GoogleFonts.outfit(color: Colors.redAccent, fontSize: 14.0),
                            textAlign: TextAlign.center,
                          ),
                        ).animate().shake(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required IconData icon,
    bool isPassword = false,
    required Function(String) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: TextFormField(
        obscureText: isPassword,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.outfit(color: Colors.grey[500]),
          floatingLabelStyle: GoogleFonts.outfit(color: Color(0xFF3282B8)),
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          border: InputBorder.none,
          prefixIcon: Icon(icon, color: Color(0xFF3282B8)),
        ),
        validator: (val) => val!.isEmpty ? 'Please enter $label' : null,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    ).animate(onPlay: (controller) => controller.repeat(reverse: true))
      .scale(duration: 3.seconds, begin: const Offset(1, 1), end: const Offset(1.1, 1.1))
      .moveY(begin: 0, end: 20, duration: 4.seconds);
  }
}
