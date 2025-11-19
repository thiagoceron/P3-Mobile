import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:jogosfirebase/view/home_page.dart';
import 'package:jogosfirebase/view/login_or_register_page.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(    //streambuilder ouve o firebase em tempo real
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) { //se tem dados vai para home
            return HomePage();
          } 
          else {
            return LoginOrRegisterPage();
          }
        },
      ),
    );
  }
}