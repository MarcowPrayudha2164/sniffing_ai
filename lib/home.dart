import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class DetectionResult {
  final double aiProbability;
  final String suspectedAI;
  final List<SentenceAnalysis> sentences;
  final int totalWords;
  final int aiSentenceCount;

  DetectionResult({
    required this.aiProbability,
    required this.suspectedAI,
    required this.sentences,
    required this.totalWords,
    required this.aiSentenceCount,
  });

  String get status {
    if (aiProbability >= 0.7) return '🚨 TINGGI AI';
    if (aiProbability >= 0.4) return '⚠️  MENENGAH AI';
    return '✅ RENDAH AI';
  }

  Color get statusColor {
    if (aiProbability >= 0.7) return Colors.red;
    if (aiProbability >= 0.4) return Colors.orange;
    return Colors.green;
  }

  // TAMBAHAN: Logic untuk menentukan sumber tulisan
  String get aiSource {
    if (aiProbability < 0.2) return 'Ketikan Manusia';
    if (aiProbability < 0.4) return 'Kemungkinan Manusia';
    return suspectedAI;
  }
}

class SentenceAnalysis {
  final String text;
  final bool isLikelyAI;
  final double confidence;
  final List<String> detectedPatterns;

  SentenceAnalysis({
    required this.text,
    required this.isLikelyAI,
    required this.confidence,
    required this.detectedPatterns,
  });
}

// ==============================
// DETEKTOR AI REVOLUSI - SUPER AKURAT!
// ==============================
class SniffingAIDetector {
  // PATTERN AI YANG LEBIH SPESIFIK DAN KUAT
  static final List<String> strongAIPatterns = [
    // Pattern definitif AI (HIGH CONFIDENCE)
    'adalah konsep', 'merujuk pada', 'yang dilengkapi dengan',
    'sehingga memungkinkan', 'tanpa memerlukan', 'interaksi langsung',
    'dengan adanya', 'secara otomatis', 'untuk meningkatkan',
    'dalam berbagai bidang', 'seperti industri', 'seperti kesehatan',

    // Pattern struktural AI untuk definisi teknis
    'Internet of Things', 'IoT', 'adalah jaringan',
    'objek fisik', 'terhubung ke internet', 'melalui jaringan',
    'mengumpulkan data', 'mengirim data', 'bertukar data',
    'sensor dan', 'perangkat lunak', 'teknologi komunikasi',

    // Pattern penjelasan AI
    'dengan kata lain', 'artinya', 'secara sederhana',
    'berarti bahwa', 'yang berarti', 'yaitu',

    // Pattern listing/example AI
    'seperti', 'contohnya', 'misalnya', 'antara lain',
    'diantaranya', 'seperti halnya',

    // Pattern teknis AI
    'smart home', 'smart city', 'wearable devices',
    'rumah pintar', 'kota pintar', 'perangkat pintar',

    // Pattern umum AI yang kuat
    'secara umum', 'dalam konteks', 'perlu diketahui',
    'dapat disimpulkan', 'dengan demikian', 'oleh karena itu',
    'berdasarkan', 'pada dasarnya',

    // Pattern untuk definisi umum
    'merupakan suatu', 'adalah sebuah', 'memiliki peran yang',
    'berfungsi sebagai', 'bertujuan untuk', 'dapat dilihat bahwa',

    // Pattern repetitif AI
    'selain itu', 'di samping itu', 'terlebih lagi',

    // Pattern explanation AI (kaya tutor)
    'singkatnya', 'pada intinya', 'secara singkat',
    'artinya adalah', 'maksudnya adalah',

    // Nama AI (jika lupa dihapus)
    'sebagai ai', 'chatgpt', 'deepseek', 'gemini', 'claude',
    'assistant', 'language model', 'menurut ai', 'ai model',
    'openai', 'dolly', 'dola', 'copilot', 'bard',
  ];

  static final List<String> mediumAIPatterns = [
    // Pattern AI sedang
    'dalam hal ini', 'sebagaimana diketahui', 'perlu dipahami',
    'penting untuk', 'dalam konteks yang lebih luas',

    // Pattern teknis sedang
    'status kode', 'menunjukkan bahwa', 'berhasil diproses',
    'komunikasi antara', 'dikembalikan dengan benar',
    'tanpa masalah', 'dengan sukses', 'secara efisien',
  ];

  // HUMAN PATTERNS YANG LEBIH SPESIFIK
  static final List<String> strongHumanPatterns = [
    // Kata emosi kuat
    'wkwk', 'haha', 'hehe', 'lol', 'anjir', 'asli', 'beneran',
    'parah banget', 'sumpah', 'sungguh', 'serius', 'yahaha',

    // Kata informal kuat
    'gue', 'elu', 'loe', 'lu', 'gw', 'cuy', 'gan', 'sob',
    'bro', 'sis', 'coy', 'njir', 'waduh',

    // Typo ekstrem
    'ap', 'aja', 'yg', 'dgn', 'tp', 'jgn',
    'gpp', 'bgt', 'bdg', 'bngt', 'bkin',

    // Interjection
    'eh', 'oh', 'wah', 'ah', 'duh', 'aduh', 'hmm',
  ];

  static final List<String> mediumHumanPatterns = [
    // Kata subjektif
    'menurutku', 'kayaknya', 'sepertinya', 'mungkin',
    'rasanya', 'kayak', 'kaya', 'seperti', 'mungkin aja',

    // Kata gaul medium
    'sih', 'deh', 'nih', 'yah', 'dong', 'kok', 'lho',
    'saja', 'aja', 'kalo', 'gitu', 'tuh',

    // Kata emosi sedang
    'sayangnya', 'sangat', 'banget', 'mantap', 'oke', 'sip',
  ];

  static DetectionResult analyze(String text) {
    if (text.trim().isEmpty) {
      return DetectionResult(
        aiProbability: 0.0,
        suspectedAI: 'Tidak ada teks',
        sentences: [],
        totalWords: 0,
        aiSentenceCount: 0,
      );
    }

    String lowerText = text.toLowerCase();

    // HITUNG SCORE DENGAN BOBOT BERBEDA
    int strongAIScore = 0;
    int mediumAIScore = 0;
    int strongHumanScore = 0;
    int mediumHumanScore = 0;

    // CEK STRONG AI PATTERNS (bobot tinggi)
    for (var pattern in strongAIPatterns) {
      if (lowerText.contains(pattern.toLowerCase())) {
        strongAIScore += 5; // Bobot tinggi
      }
    }

    // CEK MEDIUM AI PATTERNS (bobot sedang)
    for (var pattern in mediumAIPatterns) {
      if (lowerText.contains(pattern.toLowerCase())) {
        mediumAIScore += 2;
      }
    }

    // CEK STRONG HUMAN PATTERNS (bobot tinggi)
    for (var pattern in strongHumanPatterns) {
      if (lowerText.contains(pattern.toLowerCase())) {
        strongHumanScore += 4; // Human patterns cukup kuat
      }
    }

    // CEK MEDIUM HUMAN PATTERNS (bobot sedang)
    for (var pattern in mediumHumanPatterns) {
      if (lowerText.contains(pattern.toLowerCase())) {
        mediumHumanScore += 1;
      }
    }

    // ANALISIS KALIMAT
    List<String> sentences = text.split(RegExp(r'[.!?]+'));
    sentences = sentences.where((s) => s.trim().isNotEmpty).toList();

    List<SentenceAnalysis> analyzedSentences = [];
    int aiSentenceCount = 0;

    for (var sentence in sentences) {
      var analysis = _analyzeSentence(sentence);
      analyzedSentences.add(analysis);
      if (analysis.isLikelyAI) aiSentenceCount++;
    }

    // HITUNG TOTAL SCORE DENGAN FORMULA BARU
    int totalAIScore = (strongAIScore + mediumAIScore) * 2; // Boost AI score
    int totalHumanScore = strongHumanScore + mediumHumanScore;

    double aiProbability;

    if (totalAIScore + totalHumanScore == 0) {
      // Jika tidak ada pattern terdeteksi, tebak berdasarkan karakteristik
      aiProbability = _calculateProbabilityFromTextCharacteristics(text);
    } else {
      aiProbability = totalAIScore / (totalAIScore + totalHumanScore);
    }

    // Adjust berdasarkan kalimat AI
    double sentenceRatio = aiSentenceCount / sentences.length;
    aiProbability = (aiProbability * 0.7 + sentenceRatio * 0.3);

    // Adjust berdasarkan panjang teks
    int totalWords = text.split(' ').where((w) => w.trim().isNotEmpty).length;
    if (totalWords > 100) {
      aiProbability = aiProbability.clamp(0.0, 0.95);
    }

    // BOOST untuk teks yang sangat formal (seperti definisi)
    if (_isVeryFormalText(text)) {
      aiProbability = (aiProbability * 1.2).clamp(0.0, 0.98);
    }

    // TEBAK JENIS AI DENGAN LOGIC BARU
    String suspectedAI = _guessAIEngineAdvanced(text, lowerText);

    return DetectionResult(
      aiProbability: aiProbability.clamp(0.0, 1.0),
      suspectedAI: suspectedAI,
      sentences: analyzedSentences,
      totalWords: totalWords,
      aiSentenceCount: aiSentenceCount,
    );
  }

  static bool _isVeryFormalText(String text) {
    // Cek jika teks sangat formal (seperti definisi akademis)
    List<String> formalIndicators = [
      'adalah',
      'merupakan',
      'yang',
      'dengan',
      'untuk',
      'dalam',
      'sebagai',
      'atau',
      'dan',
      'pada',
    ];

    int formalWordCount = 0;
    List<String> words = text.split(' ');

    for (var word in words) {
      if (formalIndicators.contains(word.toLowerCase())) {
        formalWordCount++;
      }
    }

    // Jika lebih dari 30% kata adalah kata formal
    return formalWordCount / words.length > 0.3;
  }

  static double _calculateProbabilityFromTextCharacteristics(String text) {
    // Jika tidak ada pattern, analisis karakteristik teks
    List<String> words = text.split(' ');
    int totalWords = words.length;

    if (totalWords < 20) return 0.3; // Teks pendek cenderung human

    // Hitung rata-rata panjang kata
    double avgWordLength =
        words.fold(0, (sum, word) => sum + word.length) / totalWords;

    // Hitung kata unik
    Set<String> uniqueWords = Set.from(words.map((w) => w.toLowerCase()));
    double uniqueness = uniqueWords.length / totalWords;

    // Karakteristik AI: panjang kata rata-rata tinggi, banyak kata unik
    if (avgWordLength > 6.0 && uniqueness > 0.65) {
      return 0.85;
    }

    if (avgWordLength < 4.5) {
      return 0.15;
    }

    return 0.5; // Netral
  }

  static SentenceAnalysis _analyzeSentence(String sentence) {
    if (sentence.trim().isEmpty) {
      return SentenceAnalysis(
        text: '',
        isLikelyAI: false,
        confidence: 0.0,
        detectedPatterns: [],
      );
    }

    String lowerSentence = sentence.toLowerCase();

    int aiScore = 0;
    int humanScore = 0;
    List<String> detected = [];

    // Cek AI patterns dalam kalimat
    for (var pattern in strongAIPatterns) {
      if (lowerSentence.contains(pattern.toLowerCase())) {
        aiScore += 3;
        detected.add("AI: $pattern");
      }
    }

    for (var pattern in mediumAIPatterns) {
      if (lowerSentence.contains(pattern.toLowerCase())) {
        aiScore += 1;
        detected.add("AI: $pattern");
      }
    }

    // Cek Human patterns
    for (var pattern in strongHumanPatterns) {
      if (lowerSentence.contains(pattern.toLowerCase())) {
        humanScore += 2;
        detected.add("HUMAN: $pattern");
      }
    }

    for (var pattern in mediumHumanPatterns) {
      if (lowerSentence.contains(pattern.toLowerCase())) {
        humanScore += 1;
        detected.add("HUMAN: $pattern");
      }
    }

    // Analisis struktur kalimat
    List<String> words = sentence.split(' ');
    int wordCount = words.length;

    // Kalimat panjang (>12 kata) cenderung AI
    if (wordCount > 12 && humanScore == 0) {
      aiScore += 2;
      detected.add("STRUCTURE: long_sentence");
    }

    // Kalimat pendek (<5 kata) cenderung Human
    if (wordCount < 5 && aiScore == 0) {
      humanScore += 1;
      detected.add("STRUCTURE: short_sentence");
    }

    // Jika ada koma banyak dan struktur kompleks → AI
    int commaCount = sentence.split(',').length - 1;
    if (commaCount > 2 && wordCount > 10) {
      aiScore += 1;
      detected.add("STRUCTURE: complex_sentence");
    }

    // Hitung confidence
    double confidence = 0.0;
    if (aiScore + humanScore > 0) {
      confidence = aiScore / (aiScore + humanScore);
    }

    return SentenceAnalysis(
      text: sentence,
      isLikelyAI: confidence > 0.4, // Threshold lebih rendah!
      confidence: confidence.clamp(0.0, 1.0),
      detectedPatterns: detected,
    );
  }

  static String _guessAIEngineAdvanced(String text, String lowerText) {
    // Mapping karakteristik tiap AI
    Map<String, int> scores = {
      'ChatGPT': 0,
      'Deepseek AI': 0,
      'Google Gemini': 0,
      'Claude AI': 0,
      'Meta AI': 0,
      'Dola/Perplexity': 0,
    };

    // ChatGPT Patterns (panjang, detail, struktural)
    if (text.length > 200) {
      scores['ChatGPT'] = (scores['ChatGPT'] ?? 0) + 3;
    }
    if (lowerText.contains('sehingga memungkinkan')) {
      scores['ChatGPT'] = (scores['ChatGPT'] ?? 0) + 4;
    }
    if (lowerText.contains('dengan adanya')) {
      scores['ChatGPT'] = (scores['ChatGPT'] ?? 0) + 3;
    }
    if (lowerText.contains('secara otomatis')) {
      scores['ChatGPT'] = (scores['ChatGPT'] ?? 0) + 2;
    }
    if (text.contains('\n') && text.length > 150) {
      scores['ChatGPT'] = (scores['ChatGPT'] ?? 0) + 2;
    }

    // Gemini Patterns (singkat, to the point)
    if (lowerText.contains('internet segalanya')) {
      scores['Google Gemini'] = (scores['Google Gemini'] ?? 0) + 5;
    }
    if (lowerText.contains('benda mati')) {
      scores['Google Gemini'] = (scores['Google Gemini'] ?? 0) + 4;
    }
    if (text.length < 120) {
      scores['Google Gemini'] = (scores['Google Gemini'] ?? 0) + 2;
    }
    if (!text.contains(',')) {
      scores['Google Gemini'] = (scores['Google Gemini'] ?? 0) + 1;
    }

    // Dola/Perplexity Patterns
    if (lowerText.contains('dola') || lowerText.contains('dolly')) {
      scores['Dola/Perplexity'] = (scores['Dola/Perplexity'] ?? 0) + 10;
    }
    if (lowerText.contains('tanpa campur tangan manusia')) {
      scores['Dola/Perplexity'] = (scores['Dola/Perplexity'] ?? 0) + 3;
    }
    if (text.contains('(') && text.contains(')')) {
      scores['Dola/Perplexity'] = (scores['Dola/Perplexity'] ?? 0) + 2;
    }

    // Meta AI Patterns (ada emoji, informal tapi AI)
    if (text.contains('🤖') || text.contains('🌐') || text.contains('😊')) {
      scores['Meta AI'] = scores['Meta AI']! + 10;
    }
    if (lowerText.contains('kayak') || lowerText.contains('kamu')) {
      scores['Meta AI'] = scores['Meta AI']! + 4;
    }
    if (lowerText.contains('contohnya kayak')) {
      scores['Meta AI'] = scores['Meta AI']! + 5;
    }
    if (text.contains('?')) {
      scores['Meta AI'] = scores['Meta AI']! + 2;
    }

    // Deepseek Patterns (struktural, bullet points)
    if (text.contains('-') && text.split('-').length > 2) {
      scores['Deepseek AI'] = (scores['Deepseek AI'] ?? 0) + 3;
    }
    if (text.contains('•') || text.contains('*')) {
      scores['Deepseek AI'] = (scores['Deepseek AI'] ?? 0) + 4;
    }
    if (lowerText.contains('sebagai') && lowerText.contains('agar')) {
      scores['Deepseek AI'] = (scores['Deepseek AI'] ?? 0) + 2;
    }

    // Claude Patterns (formal banget)
    if (lowerText.contains('adalah konsep di mana') && text.length > 200) {
      scores['Claude AI'] = (scores['Claude AI'] ?? 0) + 3;
    }
    if (lowerText.contains('secara sederhana')) {
      scores['Claude AI'] = (scores['Claude AI'] ?? 0) + 2;
    }

    // Cari yang tertinggi
    String bestMatch = 'Unknown AI';
    int highestScore = 0;

    scores.forEach((ai, score) {
      if (score > highestScore) {
        highestScore = score;
        bestMatch = ai;
      }
    });

    // Jika semua score 0, tebak berdasarkan writing style
    if (highestScore == 0) {
      if (text.contains('🤖') || text.contains('😊')) {
        return 'Meta AI';
      }
      if (text.length > 250) {
        return 'ChatGPT';
      }
      if (text.length < 100) {
        return 'Google Gemini';
      }
      return 'AI (jenis tidak diketahui)';
    }

    return bestMatch;
  }
}

// ==============================
// HALAMAN UTAMA (SATU-SATUNYA!)
// ==============================
class SniffingHomePage extends StatefulWidget {
  const SniffingHomePage({super.key});
  static String routes = '/home';

  @override
  State<SniffingHomePage> createState() => _SniffingHomePageState();
}

class _SniffingHomePageState extends State<SniffingHomePage> {
  final TextEditingController _textController = TextEditingController();
  final ScreenshotController _screenshotController = ScreenshotController();
  DetectionResult? _result;
  bool _isAnalyzing = false;

  void _analyzeText() {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Masukkan teks dulu bro!')));
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _result = null;
    });

    // Simulasi proses analisis
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _result = SniffingAIDetector.analyze(_textController.text);
        _isAnalyzing = false;
      });
    });
  }

  void _resetText() {
    setState(() {
      _textController.clear();
      _result = null;
    });
  }

  Future<void> _takeScreenshot() async {
    try {
      Uint8List? imageBytes = await _screenshotController.capture();
      if (imageBytes == null) return;

      final directory = await getTemporaryDirectory();
      final imagePath =
          '${directory.path}/sniffing_ai_result_${DateTime.now().millisecondsSinceEpoch}.png';
      File(imagePath).writeAsBytesSync(imageBytes);

      await Share.shareXFiles(
        [XFile(imagePath)],
        text:
            'Hasil Sniffing AI: ${_result?.status} - ${(_result?.aiProbability ?? 0) * 100}% AI Probability',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error screenshot: $e')));
    }
  }

  void _showPatternInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🕵️ Cara Kerja Sniffing AI'),
        content: const SingleChildScrollView(
          child: Text(
            'Sniffing AI mendeteksi tulisan AI berdasarkan pattern:\n\n'
            '🔴 CIRI AI:\n'
            '• Bahasa terlalu formal/akademis\n'
            '• Struktur kalimat sempurna\n'
            '• Penggunaan "secara umum", "dengan demikian", dll\n'
            '• Terlalu objektif dan netral\n'
            '• Penjelasan seperti tutor\n\n'
            '🟢 CIRI MANUSIA:\n'
            '• Kata subjektif (menurutku, kayaknya)\n'
            '• Bahasa sehari-hari\n'
            '• Typo dan singkatan\n'
            '• Emosi dan opini pribadi\n'
            '• Kata gaul (bro, wkwk, dll)\n\n'
            '⚠️ Catatan: Deteksi ini tidak 100% akurat!',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Oke Bro!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, color: Colors.yellow),
            SizedBox(width: 10),
            Text(
              'Sniffing AI',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showPatternInfo,
            tooltip: 'Cara kerja',
          ),
        ],
      ),
      body: Screenshot(
        controller: _screenshotController,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // CARD INPUT TEKS - VERSI SIMPLE
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.paste, size: 20, color: Colors.deepPurple),
                          SizedBox(width: 8),
                          Text(
                            'PASTE TEKS:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _textController,
                        maxLines: 12,
                        decoration: InputDecoration(
                          hintText: 'Tempelkan teks di sini...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: const EdgeInsets.all(16),
                        ),
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${_textController.text.split(' ').where((w) => w.trim().isNotEmpty).length} kata',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // TOMBOL ANALISIS
              ElevatedButton.icon(
                onPressed: _isAnalyzing ? null : _analyzeText,
                icon: _isAnalyzing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search, size: 24),
                label: Text(
                  _isAnalyzing ? 'SEDANG MENDETEKSI...' : '🔍 DETEKSI SEKARANG',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                ),
              ),
              const SizedBox(height: 25),
              // HASIL ANALISIS
              if (_result != null) _buildResultCard(),
              if (_result == null && !_isAnalyzing)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.pets, size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 10),
                        const Text(
                          'Sniffing AI siap bekerja!',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Paste teks tugas → Klik "Deteksi Sekarang"',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: _result != null
          ? Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FloatingActionButton(
                  heroTag: 'btn1',
                  onPressed: _resetText,
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                  child: const Icon(Icons.refresh),
                  tooltip: 'Reset',
                ),
                const SizedBox(width: 10),
                FloatingActionButton(
                  heroTag: 'btn2',
                  onPressed: _takeScreenshot,
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.share),
                  tooltip: 'Share Hasil',
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildResultCard() {
    final result = _result!;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER STATUS
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: result.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: result.statusColor),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        result.aiProbability >= 0.7
                            ? Icons.warning
                            : result.aiProbability >= 0.4
                            ? Icons.info
                            : Icons.check_circle,
                        color: result.statusColor,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        result.status,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: result.statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    '${result.totalWords} kata | ${result.sentences.length} kalimat',
                    overflow: TextOverflow.clip,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // PROGRESS BAR
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PROBABILITY AI:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: result.aiProbability,
                  backgroundColor: Colors.grey[200],
                  color: result.statusColor,
                  minHeight: 20,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'MANUSIA',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${(result.aiProbability * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: result.statusColor,
                      ),
                    ),
                    Text(
                      'AI',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.red[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            // ASAL TULISAN / AI TERDUGA
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: result.aiProbability < 0.4
                    ? Colors.green[50]
                    : Colors.blue[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: result.aiProbability < 0.4
                      ? Colors.green
                      : Colors.blue,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    result.aiProbability < 0.4 ? Icons.person : Icons.android,
                    color: result.aiProbability < 0.4
                        ? Colors.green
                        : Colors.blue,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result.aiProbability < 0.4
                              ? 'ASAL TULISAN:'
                              : 'DIDUGA DIBUAT OLEH:',
                          style: TextStyle(
                            fontSize: 12,
                            color: result.aiProbability < 0.4
                                ? Colors.green[700]
                                : Colors.grey,
                          ),
                        ),
                        Text(
                          result.aiSource,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: result.aiProbability < 0.4
                                ? Colors.green[800]
                                : Colors.blue[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            // TEKS TERHIGHLIGHT
            const Text(
              '📋 HASIL ANALISIS PER KALIMAT:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey),
              ),
              child: Column(
                children: [
                  for (var sentence in result.sentences)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: sentence.isLikelyAI
                                  ? Colors.red[400]
                                  : Colors.green[400],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: sentence.text,
                                    style: TextStyle(
                                      backgroundColor: sentence.isLikelyAI
                                          ? Colors.yellow.withOpacity(0.3)
                                          : Colors.transparent,
                                      color: sentence.isLikelyAI
                                          ? Colors.red[800]
                                          : Colors.black87,
                                    ),
                                  ),
                                  if (sentence.isLikelyAI)
                                    TextSpan(
                                      text:
                                          ' [${(sentence.confidence * 100).toInt()}% AI]',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.red[600],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            // LEGENDA
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.yellow,
                        border: Border.all(color: Colors.yellow),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '= Kalimat diduga AI',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        border: Border.all(color: Colors.green),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '= Kalimat diduga manusia',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            // STATISTIK
            Wrap(
              spacing: 20,
              runSpacing: 10,
              children: [
                _buildStatCard(
                  '${result.aiSentenceCount}',
                  'Kalimat AI',
                  Colors.red[100]!,
                ),
                _buildStatCard(
                  '${result.sentences.length - result.aiSentenceCount}',
                  'Kalimat Manusia',
                  Colors.green[100]!,
                ),
                _buildStatCard(
                  '${((result.aiSentenceCount / result.sentences.length) * 100).toInt()}%',
                  'Persentase AI',
                  Colors.orange[100]!,
                ),
              ],
            ),
            const SizedBox(height: 20),
            // DISCLAIMER
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '⚠️ Deteksi ini berdasarkan pola tulisan, tidak 100% akurat. '
                'Gunakan sebagai bahan pertimbangan, bukan bukti mutlak.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10)),
        ],
      ),
    );
  }
}
