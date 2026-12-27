import 'package:material_ui/material_ui.dart';
import '../../services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _service = ProfileService();
  final _nom = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load() async {
    try {
      _nom.text = await _service.getNom();
    } catch (e) {
      _snack('Erreur de chargement');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final nom = _nom.text.trim();
    if (nom.length < 2) {
      _snack('Nom obligatoire');
      return;
    }
    setState(() => _loading = true);
    try {
      await _service.updateNom(nom);
      _snack('Profil mis à jour');
    } catch (e) {
      _snack('Erreur de mise à jour');
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(_service.user.email ?? ''),
            const SizedBox(height: 16),
            TextField(
              controller: _nom,
              decoration: const InputDecoration(
                labelText: 'Nom complet',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loading ? null : _save,
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
