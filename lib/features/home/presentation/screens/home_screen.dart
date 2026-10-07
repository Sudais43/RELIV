import 'package:flutter/material.dart';
import '../../../../core/presentation/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: const Center(
          child: Text('Welcome to Home Screen'),
        ),
      ),
    );
  }
}
