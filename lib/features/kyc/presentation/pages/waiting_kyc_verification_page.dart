import 'package:material_ui/material_ui.dart';

class WaitingKycVerificationPage extends StatelessWidget {
  const WaitingKycVerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            Text('Wait for Verification'),
            FilledButton(onPressed: () {}, child: Text('Lanjutkan')),
          ],
        ),
      ),
    );
  }
}
