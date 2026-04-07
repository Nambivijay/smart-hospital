import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _auth = AuthService();
  final _formKey = GlobalKey<FormState>();

  String email = '';
  String password = '';
  String name = '';
  String phone = '';
  String error = '';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF0F4C75)),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 30.0, vertical: 20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Account',
                      style: GoogleFonts.outfit(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F4C75),
                        letterSpacing: -1,
                      ),
                    ).animate().fade().slideX(begin: -0.2),
                    Text(
                      'Join the smart queue system today',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ).animate().fade(delay: 200.ms),
                  ],
                ),
                SizedBox(height: 40.0),
                _buildTextField(
                  label: 'Full Name',
                  icon: Icons.person_outline,
                  onChanged: (val) => setState(() => name = val),
                  validator: (val) => val!.isEmpty ? 'Enter your name' : null,
                ).animate().fade(delay: 300.ms).slideY(begin: 0.1),
                SizedBox(height: 20.0),
                _buildTextField(
                  label: 'Email',
                  icon: Icons.email_outlined,
                  onChanged: (val) => setState(() => email = val),
                  validator: (val) => val!.isEmpty ? 'Enter an email' : null,
                ).animate().fade(delay: 400.ms).slideY(begin: 0.1),
                SizedBox(height: 20.0),
                _buildTextField(
                  label: 'Phone',
                  icon: Icons.phone_outlined,
                  onChanged: (val) => setState(() => phone = val),
                  validator: (val) => val!.isEmpty ? 'Enter your phone' : null,
                ).animate().fade(delay: 500.ms).slideY(begin: 0.1),
                SizedBox(height: 20.0),
                _buildTextField(
                  label: 'Password',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  onChanged: (val) => setState(() => password = val),
                  validator: (val) => val!.length < 6 ? 'Enter 6+ characters' : null,
                ).animate().fade(delay: 600.ms).slideY(begin: 0.1),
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
                            'Sign Up',
                            style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        setState(() => loading = true);
                        dynamic result = await _auth.registerWithEmail(email, password, name, phone);
                        if (result == null) {
                          setState(() {
                            error = 'Registration failed. Please check your details.';
                            loading = false;
                          });
                        } else {
                          Navigator.pop(context);
                        }
                      }
                    },
                  ),
                ).animate().fade(delay: 700.ms).scale(begin: const Offset(0.9, 0.9)),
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
    );
  }

  Widget _buildTextField({
    required String label,
    required IconData icon,
    bool isPassword = false,
    required Function(String) onChanged,
    String? Function(String?)? validator,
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
        validator: validator,
        onChanged: onChanged,
      ),
    );
  }
}
