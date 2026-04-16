import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordAgainController = TextEditingController();

  bool hidePassword = true;
  bool hidePassword2 = true;
  bool loading = false;

  Future<void> signup() async {
    try {
      setState(() => loading = true);

      final username = usernameController.text.trim();
      final email = emailController.text.trim();
      final pass = passwordController.text.trim();
      final pass2 = passwordAgainController.text.trim();

      if (username.isEmpty) {
        _error("Kullanıcı adı boş olamaz.");
        return;
      }
      if (email.isEmpty || !email.contains("@")) {
        _error("Geçerli bir e-posta gir.");
        return;
      }
      if (pass.length < 6) {
        _error("Şifre en az 6 karakter olmalı.");
        return;
      }
      if (pass != pass2) {
        _error("Şifreler uyuşmuyor.");
        return;
      }

      final check = await FirebaseFirestore.instance
          .collection("users")
          .where("username", isEqualTo: username)
          .get();

      if (check.docs.isNotEmpty) {
        _error("Bu kullanıcı adı zaten alınmış.");
        return;
      }

      final userCred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: pass);

      await FirebaseFirestore.instance
          .collection("users")
          .doc(userCred.user!.uid)
          .set({
            "username": username,
            "email": email,
            "createdAt": Timestamp.now(),
          });

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Kayıt başarılı")));
      Navigator.pushNamedAndRemoveUntil(context, "/home", (route) => false);
    } catch (e) {
      _error("Hata: $e");
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void _error(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B1E48), Color(0xFF081833)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    color: Colors.white,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Kayıt Ol",
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Hesabını oluştur.",
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white30, width: 2),
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                    child: Column(
                      children: [
                        _inputField(
                          controller: usernameController,
                          icon: Icons.person,
                          hint: "Kullanıcı Adı",
                        ),
                        const SizedBox(height: 20),
                        _inputField(
                          controller: emailController,
                          icon: Icons.email,
                          hint: "E-mail",
                        ),
                        const SizedBox(height: 20),
                        _passwordField(
                          controller: passwordController,
                          hint: "Şifre",
                          hide: hidePassword,
                          onPressed: () =>
                              setState(() => hidePassword = !hidePassword),
                        ),
                        const SizedBox(height: 20),
                        _passwordField(
                          controller: passwordAgainController,
                          hint: "Şifre (Tekrar)",
                          hide: hidePassword2,
                          onPressed: () =>
                              setState(() => hidePassword2 = !hidePassword2),
                        ),
                        const SizedBox(height: 30),
                        GestureDetector(
                          onTap: loading ? null : signup,
                          child: Container(
                            height: 55,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2D7CFF), Color(0xFF74B0FF)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: loading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      "Hesap Oluştur",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: GestureDetector(
                      onTap: () =>
                          Navigator.pushReplacementNamed(context, "/login"),
                      child: const Text(
                        "Zaten hesabın var mı? Giriş Yap",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white70),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white30),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blueAccent),
        ),
      ),
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String hint,
    required bool hide,
    required VoidCallback onPressed,
  }) {
    return TextField(
      controller: controller,
      obscureText: hide,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.lock, color: Colors.white70),
        suffixIcon: IconButton(
          icon: Icon(
            hide ? Icons.visibility_off : Icons.visibility,
            color: Colors.white70,
          ),
          onPressed: onPressed,
        ),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white30),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blueAccent),
        ),
      ),
    );
  }
}
