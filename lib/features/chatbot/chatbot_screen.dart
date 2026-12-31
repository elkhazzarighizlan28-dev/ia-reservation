import 'package:material_ui/material_ui.dart';
import '../../services/assistant_service.dart';
import '../../services/reservation_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _assistant = AssistantService();
  final _texte = TextEditingController();
  final _messages = <String>['Quelle salle, quel jour, à quelle heure ?'];
  ({String salle, DateTime jour, int heure})? _proposition;
  bool _attente = false;

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    final t = _texte.text.trim();
    if (t.isEmpty || _attente) return;
    _texte.clear();
    setState(() {
      _messages.add('Vous : $t');
      _proposition = null;
      _attente = true;
    });
    try {
      final r = await _assistant.envoyer(t);
      // On vérifie la réponse de l'IA avant de la proposer
      final salle = r['salle'] as String?;
      final jour = DateTime.tryParse(r['date'] as String? ?? '');
      final heure = (r['heure'] as num?)?.toInt();
      var message = r['reponse'] as String? ?? 'Je n\'ai pas compris.';
      if (salle != null && jour != null && heure != null) {
        final debut = DateTime(jour.year, jour.month, jour.day, heure);
        final maintenant = DateTime.now();
        if (heure < 8 ||
            heure > 17 ||
            debut.isBefore(maintenant) ||
            debut.isAfter(maintenant.add(const Duration(days: 60)))) {
          message = 'Créneau impossible : entre 8h et 18h, sous 60 jours.';
        } else {
          _proposition = (salle: salle, jour: jour, heure: heure);
          message = '$salle, le ${jour.day}/${jour.month}/${jour.year} '
              'à ${heure}h. Confirmez ci-dessous.';
        }
      }
      _messages.add(message);
    } catch (e) {
      _messages.add('Erreur : $e');
    }
    if (mounted) setState(() => _attente = false);
  }

  Future<void> _confirmer() async {
    final p = _proposition!;
    setState(() => _proposition = null);
    try {
      await ReservationService().reserver(p.salle, p.jour, p.heure);
      _messages.add('Demande envoyée, en attente de validation.');
    } catch (e) {
      _messages.add('Créneau déjà réservé ou non autorisé.');
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assistant')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  for (final m in _messages)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(m),
                    ),
                ],
              ),
            ),
            if (_attente) const LinearProgressIndicator(),
            if (_proposition != null)
              FilledButton(
                onPressed: _confirmer,
                child: const Text('Confirmer la réservation'),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _texte,
              onSubmitted: (_) => _envoyer(),
              decoration: InputDecoration(
                hintText: 'salle A demain à 10h',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _envoyer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
