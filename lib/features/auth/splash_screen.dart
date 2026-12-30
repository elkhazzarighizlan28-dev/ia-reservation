import 'package:material_ui/material_ui.dart';
import '../../core/theme.dart';
import 'auth_gate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AuthGate()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Couleurs.petrole,
      body: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'IA\nRéservation',
              style: TextStyle(
                color: Colors.white,
                fontSize: 52,
                height: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 24),
            BandeCreneaux(base: Colors.white24),
          ],
        ),
      ),
    );
  }
}
