import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

typedef Doc = QueryDocumentSnapshot<Map<String, dynamic>>;

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  final _user = FirebaseAuth.instance.currentUser!;
  final _col = FirebaseFirestore.instance.collection('reservations');
  late final _miennes =
      _col.where('userId', isEqualTo: _user.uid).snapshots();
  late final _invitations = _col
      .where('participants', arrayContains: _user.email!.toLowerCase())
      .snapshots();

  // Réunions acceptées, à partir d'aujourd'hui, dans l'ordre
  List<Doc> _aVenir(List<Doc> docs) {
    final n = DateTime.now();
    final auj = '${n.year}${n.month.toString().padLeft(2, '0')}'
        '${n.day.toString().padLeft(2, '0')}';
    String cle(Doc d) =>
        '${d['date']}${d['heure'].toString().padLeft(2, '0')}';
    return docs
        .where((d) =>
            d['statut'] == 'acceptee' &&
            (d['date'] as String).compareTo(auj) >= 0)
        .toList()
      ..sort((a, b) => cle(a).compareTo(cle(b)));
  }

  Future<void> _modifier(Doc d) async {
    final titre = TextEditingController(text: d.data()['titre'] ?? '');
    final invites = TextEditingController(
        text: List<String>.from(d.data()['participants'] ?? []).join(', '));
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Réunion'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titre,
              maxLength: 80,
              decoration: const InputDecoration(labelText: 'Titre'),
            ),
            TextField(
              controller: invites,
              decoration: const InputDecoration(
                  labelText: 'Emails, séparés par des virgules'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await d.reference.update({
        'titre': titre.text.trim(),
        'participants': invites.text
            .split(',')
            .map((e) => e.trim().toLowerCase())
            .where((e) => e.contains('@'))
            .toList(),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Modification refusée')));
      }
    }
  }

  Widget _liste(Stream<QuerySnapshot<Map<String, dynamic>>> stream,
      String vide, bool modifiable) {
    return StreamBuilder(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError) return const Text('Erreur de lecture');
        final docs = _aVenir(snap.data?.docs ?? []);
        if (docs.isEmpty) return Text(vide);
        return Column(
          children: [
            for (final d in docs)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(d.data()['titre'] ?? 'Réunion sans titre'),
                subtitle: Text('${d['salle']} · ${d['date']} à ${d['heure']}h\n'
                    '${List<String>.from(d.data()['participants'] ?? []).join(', ')}'),
                trailing: modifiable
                    ? IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _modifier(d),
                      )
                    : null,
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);
    return Scaffold(
      appBar: AppBar(title: const Text('Mes réunions')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Organisées par moi', style: style),
          _liste(_miennes, 'Aucune réunion acceptée à venir', true),
          const SizedBox(height: 24),
          const Text('Invitations', style: style),
          _liste(_invitations, 'Aucune invitation', false),
        ],
      ),
    );
  }
}
