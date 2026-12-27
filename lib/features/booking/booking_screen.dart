import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import '../../services/reservation_service.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _service = ReservationService();
  late final _stream = _service.mesReservations();
  String _salle = 'salleA';
  DateTime _jour = DateTime.now();
  int _heure = 9;

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _choisirDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _jour.isBefore(now) ? now : _jour,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (d != null && mounted) setState(() => _jour = d);
  }

  Future<void> _reserver() async {
    final debut = DateTime(_jour.year, _jour.month, _jour.day, _heure);
    if (debut.isBefore(DateTime.now())) {
      _snack('Ce créneau est déjà passé');
      return;
    }
    try {
      await _service.reserver(_salle, _jour, _heure);
      _snack('Demande envoyée');
    } on FirebaseException catch (e) {
      _snack(e.code == 'permission-denied'
          ? 'Créneau déjà réservé ou non autorisé'
          : 'Erreur : ${e.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réserver une salle')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _salle,
            items: const [
              DropdownMenuItem(value: 'salleA', child: Text('Salle A')),
              DropdownMenuItem(value: 'salleB', child: Text('Salle B')),
              DropdownMenuItem(value: 'salleC', child: Text('Salle C')),
            ],
            onChanged: (v) => setState(() => _salle = v!),
          ),
          DropdownButtonFormField<int>(
            initialValue: _heure,
            items: [
              for (var h = 8; h < 18; h++)
                DropdownMenuItem(value: h, child: Text('${h}h - ${h + 1}h')),
            ],
            onChanged: (v) => setState(() => _heure = v!),
          ),
          TextButton.icon(
            onPressed: _choisirDate,
            icon: const Icon(Icons.calendar_today),
            label: Text('${_jour.day}/${_jour.month}/${_jour.year}'),
          ),
          FilledButton(onPressed: _reserver, child: const Text('Réserver')),
          const SizedBox(height: 24),
          const Text('Mes réservations'),
          StreamBuilder(
            stream: _stream,
            builder: (context, snap) {
              if (snap.hasError) return const Text('Erreur de lecture');
              final docs = [...?snap.data?.docs]
                ..sort((a, b) => '${a['date']}${a['heure'].toString().padLeft(2, '0')}'
                    .compareTo('${b['date']}${b['heure'].toString().padLeft(2, '0')}'));
              return Column(
                children: [
                  for (final d in docs)
                    ListTile(
                      title: Text('${d['salle']} à ${d['heure']}h'),
                      subtitle: Text('${d['date']} · ${d['statut']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _service.annuler(d.id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
