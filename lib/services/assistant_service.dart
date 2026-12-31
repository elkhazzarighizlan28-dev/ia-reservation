import 'dart:convert';
import 'package:firebase_ai/firebase_ai.dart';

class AssistantService {
  late final ChatSession _chat = _creer();

  ChatSession _creer() {
    final now = DateTime.now();
    return FirebaseAI.googleAI()
        .generativeModel(
          model: 'gemini-4-hydrogen',
          systemInstruction: Content.system(
            'Tu aides à réserver une salle (salleA, salleB, salleC), '
            'un créneau d\'une heure commençant entre 8 et 17. '
            'Maintenant : ${now.toIso8601String()}, jour ${now.weekday} '
            '(1 = lundi). date au format AAAA-MM-JJ. Mets null pour ce que '
            'l\'utilisateur n\'a pas précisé, n\'invente rien. reponse : une '
            'phrase courte en français qui demande ce qui manque. '
            'Tu ne réserves pas toi-même.',
          ),
          generationConfig: GenerationConfig(
            responseMimeType: 'application/json',
            responseSchema: Schema.object(properties: {
              'salle': Schema.enumString(
                  enumValues: ['salleA', 'salleB', 'salleC'], nullable: true),
              'date': Schema.string(nullable: true),
              'heure': Schema.integer(nullable: true),
              'reponse': Schema.string(),
            }),
          ),
        )
        .startChat();
  }

  Future<Map<String, dynamic>> envoyer(String texte) async {
    final r = await _chat.sendMessage(Content.text(texte));
    return jsonDecode(r.text ?? '{}') as Map<String, dynamic>;
  }
}
