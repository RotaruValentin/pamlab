import 'package:flutter/material.dart';

class LoadingView extends StatelessWidget {
  final String message;

  const LoadingView({
    super.key,
    this.message = 'Se încarcă informațiile medicale...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF129AA6)),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 14.5, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
