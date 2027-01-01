import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme.dart';
import '../../services/auth_service.dart';
import '../admin/admin_screen.dart';
import '../booking/booking_screen.dart';
import '../meetings/meetings_screen.dart';
import '../chatbot/chatbot_screen.dart';
import '../profil/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _ligne(BuildContext context, String titre, String detail,
      Widget page) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          title: Text(titre,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          subtitle: Text(detail),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => page)),
        ),
        const Divider(height: 1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(
        actions: [
          const AdminButton(),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () => AuthService().logout(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .snapshots(),
                builder: (context, snap) => Text(
                  'Bonjour\n${snap.data?.data()?['nom'] ?? ''}',
                  style: const TextStyle(
                      fontSize: 40,
                      height: 1.05,
                      fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 24),
              const BandeCreneaux(),
              const SizedBox(height: 6),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text('8h'), Text('18h')],
              ),
              const SizedBox(height: 24),
              _ligne(context, 'Assistant',
                  'Réserver en écrivant une phrase', const ChatbotScreen()),
              _ligne(context, 'Réserver une salle',
                  'Choisir un créneau et suivre vos demandes',
                  const BookingScreen()),
              _ligne(context, 'Mes réunions',
                  'Titre, participants et invitations', const MeetingsScreen()),
              _ligne(context, 'Mon profil', 'Modifier votre nom',
                  const ProfileScreen()),
            ],
          ),
        ),
      ),
    );
  }
}
