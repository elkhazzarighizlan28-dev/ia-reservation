import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class AdminButton extends StatefulWidget {
  const AdminButton({super.key});

  @override
  State<AdminButton> createState() => _AdminButtonState();
}

class _AdminButtonState extends State<AdminButton> {
  final _user = FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _user,
      builder: (context, snap) {
        if (snap.data?.data()?['role'] != 'admin') {
          return const SizedBox.shrink();
        }
        return IconButton(
          icon: const Icon(Icons.admin_panel_settings),
          tooltip: 'Administration',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AdminScreen()),
          ),
        );
      },
    );
  }
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _stream = FirebaseFirestore.instance
      .collection('reservations')
      .where('statut', isEqualTo: 'en_attente')
      .snapshots();

  Future<void> _decider(
      DocumentReference<Map<String, dynamic>> ref, String statut) async {
    try {
      await ref.update({'statut': statut});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Action refusée')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demandes en attente')),
      body: StreamBuilder(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Erreur de lecture'));
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('Aucune demande'));
          }
          return ListView(
            children: [
              for (final d in docs)
                ListTile(
                  title: Text('${d['salle']} à ${d['heure']}h'),
                  subtitle: Text('${d['date']} · ${d['userId']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check),
                        tooltip: 'Accepter',
                        onPressed: () => _decider(d.reference, 'acceptee'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Refuser',
                        onPressed: () => _decider(d.reference, 'refusee'),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
