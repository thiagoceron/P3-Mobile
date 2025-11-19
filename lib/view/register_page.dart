import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:jogosfirebase/components/my_button.dart';
import 'package:jogosfirebase/components/my_text.dart';
import 'package:jogosfirebase/service/auth_service.dart';

class RegisterPage extends StatefulWidget {
  final Function()? onTap;
  const RegisterPage({super.key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final AuthService _authService = AuthService();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  String? _erroEmail;
  String? _erroSenha;
  String? _erroConfirmar;

  void signUserUp() async {
    setState(() {
      _erroEmail = null;
      _erroSenha = null;
      _erroConfirmar = null;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
    );
    try {
      await _authService.registrar(
        email: emailController.text,
        senha: passwordController.text,
        confirmaSenha: confirmPasswordController.text,
      );

      if (mounted) Navigator.pop(context);
    } on AuthException catch (e) {
      if (mounted) {
        Navigator.pop(context);
        setState(() {
          if (e.code == 'email') {
            _erroEmail = e.message;
          } else if (e.code == 'senha') {
            _erroSenha = e.message;
          } else if (e.code == 'confirmacao') {
            _erroConfirmar = e.message;
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.message), backgroundColor: Colors.red),
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[900],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 50),
                Icon(
                  FontAwesomeIcons.userPlus,
                  size: 80,
                  color: Colors.blueAccent,
                ),
                SizedBox(height: 50),
                Text(
                  "Crie sua conta",
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
                SizedBox(height: 25),
                MyText(
                  controller: emailController,
                  textoLabel: "Email",
                  icone: Icons.email,
                  textoErro: _erroEmail,
                ),
                SizedBox(height: 10),
                MyText(
                  controller: passwordController,
                  textoLabel: "Senha",
                  icone: Icons.lock,
                  obscureText: true,
                  textoErro: _erroSenha,
                ),
                SizedBox(height: 10),
                MyText(
                  controller: confirmPasswordController,
                  textoLabel: "Confirmar Senha",
                  icone: Icons.lock,
                  obscureText: true,
                  textoErro: _erroConfirmar,
                ),
                SizedBox(height: 25),
                MyButton(onTap: signUserUp, text: "Registrar"),
                SizedBox(height: 50),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Já tem conta? ",
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Text(
                        "Faça Login",
                        style: TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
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
    );
  }
}
