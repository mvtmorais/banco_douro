import 'package:flutter/material.dart';
import 'package:flutter_banco_douro/ui/home_screen.dart';
import 'package:flutter_banco_douro/ui/login_screen.dart';

void main() {
  runApp(const BancoDouro());
}

class BancoDouro extends StatelessWidget {
  const BancoDouro({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: {
        "login" : (context) => LoginScreen(),
        "home" : (context) => HomeScreen(),
      },
      initialRoute: "login",
    );
  }
}
