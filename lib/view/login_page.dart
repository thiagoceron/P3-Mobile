import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:jogosfirebase/components/my_button.dart';
import 'package:jogosfirebase/components/my_text.dart';
import 'package:jogosfirebase/service/auth_service.dart';

class LoginPage extends StatefulWidget {
  final Function()? onTap;
  const LoginPage({super.key, required this.onTap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthService _authService = AuthService();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? _erroEmail;
  String? _erroSenha;

  void signUserIn() async {
    setState(() {
      _erroEmail = null;
      _erroSenha = null;
    });
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
    );

    try {
      await _authService.login(
        email: emailController.text,
        senha: passwordController.text,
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
          } else {
            _erroEmail = e.message;
            _erroSenha = e.message;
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
                Icon(FontAwesomeIcons.steam, size: 100, color: Colors.white),
                SizedBox(height: 25),
                Text(
                  "Bem-vindo à STEAM",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 25),
                MyText(
                  controller: emailController,
                  textoLabel: "Nome de usuário (Email)",
                  icone: Icons.person,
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
                SizedBox(height: 25),
                MyButton(onTap: signUserIn, text: "INICIAR SESSÃO"),
                SizedBox(height: 50),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Novo no Steam? ",
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Text(
                        "Cadastre-se",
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
