import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/types.dart';

import 'dart:math';
import '../data/questions.dart';

class GeminiService {
  // TODO: Secure this key. For now, passing it or getting from environment is best.
  // Ideally use --dart-define=API_KEY=...
  final String _apiKey;
  late final GenerativeModel _model;

  GeminiService(this._apiKey) {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
    );
  }

  Future<DailyContent> fetchDailyContent() async {
    const prompt = "Bana bugün için motive edici bir Kuran ayeti (Türkçe meali ve sure ismi) ve bir Hadis-i Şerif (Türkçe ve kaynağı) ver. JSON formatında 'ayet' (text, source) ve 'hadis' (text, source) alanları olsun.";
    
    try {
      if (_apiKey == "YOUR_API_KEY_HERE" || _apiKey.isEmpty) throw Exception("No API Key");
      
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text;
      if (text != null) {
        final cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
        return DailyContent.fromJson(jsonDecode(cleanText));
      }
    } catch (e) {
      print("Gemini Content Error: $e");
    }

    // Fallback
    return DailyContent(
      ayet: ContentItem(text: "Şüphesiz güçlükle beraber bir kolaylık vardır.", source: "İnşirah, 5"),
      hadis: ContentItem(text: "Kolaylaştırınız, zorlaştırmayınız; müjdeleyiniz, nefret ettirmeyiniz.", source: "Buhârî, İlim, 11"),
    );
  }

  Future<List<QuizQuestion>> generateQuizQuestions() async {
    const prompt = "İslami genel kültür, tarih, fıkıh veya siyer konularında orta zorlukta 5 adet çoktan seçmeli soru hazırla. JSON array olarak: id, question, options (string array), correctAnswerIndex (int).";

    try {
      if (_apiKey == "YOUR_API_KEY_HERE" || _apiKey.isEmpty) throw Exception("No API Key");

      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text;
      if (text != null) {
        final cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
        final List<dynamic> jsonList = jsonDecode(cleanText);
        return jsonList.map((e) => QuizQuestion.fromJson(e)).toList();
      }
    } catch (e) {
      print("Gemini Quiz Error (Using Static Fallback): $e");
    }

    // Fallback: Pick 5 random unique questions from static list
    final random = Random();
    final List<QuizQuestion> selectedQuestions = [];
    final List<int> indices = List.generate(staticQuestions.length, (i) => i);
    indices.shuffle(random);
    
    for (int i = 0; i < 5 && i < indices.length; i++) {
      selectedQuestions.add(staticQuestions[indices[i]]);
    }
    
    return selectedQuestions;
  }

  Future<String> askReligiousQuestion(String question) async {
    try {
      final chat = _model.startChat(history: [
        Content.text("Sen samimi, bilgili ve güvenilir bir İslami yapay zeka asistanısın. Kullanıcıların dini sorularını Kuran-ı Kerim ayetleri, sahih hadisler ve ehli sünnet alimlerinin görüşleri ışığında cevapla. Cevapların bilgilendirici, yapıcı, nazik ve birleştirici olsun. Kesin fetva vermekten kaçın; bunun yerine kaynaklara ve genel kabule yönlendir. Karmaşık konuları sade bir dille anlat. Cevabın çok uzun olmasın (maksimum 150 kelime civarı)."),
      ]);
      final response = await chat.sendMessage(Content.text(question));
      return response.text ?? "Üzgünüm, şu an cevap veremiyorum.";
    } catch (e) {
      print("Gemini QA Error: $e");
      return "Bağlantı hatası: $e";
    }
  }
}
