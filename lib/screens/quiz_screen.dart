import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers.dart';
import '../models/types.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  List<QuizQuestion> _questions = [];
  bool _loading = true;
  int _currentIndex = 0;
  int _score = 0;
  bool _showScore = false;
  int? _selectedOption;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _questions = [];
      _showScore = false;
      _score = 0;
      _currentIndex = 0;
      _selectedOption = null;
    });

    final questions = await ref.read(geminiServiceProvider).generateQuizQuestions();
    
    if (mounted) {
      setState(() {
        _questions = questions;
        _loading = false;
      });
    }
  }

  void _handleAnswer(int index) {
    if (_selectedOption != null) return;

    setState(() {
      _selectedOption = index;
    });

    if (index == _questions[_currentIndex].correctAnswerIndex) {
      setState(() {
        _score++;
      });
    }

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      if (_currentIndex + 1 < _questions.length) {
        setState(() {
          _currentIndex++;
          _selectedOption = null;
        });
      } else {
        setState(() {
          _showScore = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 24),
              const Text("Yapay Zeka Soruları Hazırlıyor..."),
              const SizedBox(height: 8),
              const Text("Lütfen bekleyin", style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(duration: 800.ms, begin: 0.5, end: 1),
        ),
      );
    }

    if (_showScore) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                 Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.emoji_events_rounded, 
                    size: 80, 
                    color: Theme.of(context).colorScheme.primary
                  ),
                ).animate().scale(curve: Curves.elasticOut, duration: 800.ms),
                const SizedBox(height: 32),
                
                const Text(
                  "Yarışma Tamamlandı!",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ).animate().fadeIn().slideY(begin: 0.5, end: 0),
                
                const SizedBox(height: 16),
                
                RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Inter'),
                    children: [
                      TextSpan(text: "$_score", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                      TextSpan(text: "/${_questions.length}", style: TextStyle(fontSize: 24, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
                    ]
                  ),
                ).animate().fadeIn(delay: 300.ms).scale(),
                
                const SizedBox(height: 48),
                
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: FilledButton.icon(
                    onPressed: _loadQuestions,
                    icon: const Icon(Icons.refresh),
                    label: const Text("Yeni Yarışma Başlat", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0),
              ],
            ),
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("Soru bulunamadı.")),
      );
    }

    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bilgi Yarışması"),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "${_currentIndex + 1} / ${_questions.length}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Expanded(
              flex: 4,
              child: Center(
                child: Text(
                  question.question,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ).animate(key: ValueKey(_currentIndex)).fadeIn().scale(begin: const Offset(0.95, 0.95)),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              flex: 6,
              child: ListView.separated(
                itemCount: question.options.length,
                separatorBuilder: (c, i) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final option = question.options[index];
                  
                  Color? borderColor = Theme.of(context).dividerColor;
                  Color? bgColor = Theme.of(context).cardColor;
                  Color? textColor = Theme.of(context).colorScheme.onSurface;
                  IconData? icon;

                  if (_selectedOption != null) {
                    if (index == question.correctAnswerIndex) {
                      borderColor = Colors.green;
                      bgColor = Colors.green.shade50;
                      textColor = Colors.green.shade800;
                      icon = Icons.check_circle;
                       if (Theme.of(context).brightness == Brightness.dark) {
                          bgColor = Colors.green.withOpacity(0.2);
                          textColor = Colors.green.shade200;
                       }
                    } else if (index == _selectedOption) {
                      borderColor = Colors.red;
                      bgColor = Colors.red.shade50;
                      textColor = Colors.red.shade800;
                      icon = Icons.cancel;
                       if (Theme.of(context).brightness == Brightness.dark) {
                          bgColor = Colors.red.withOpacity(0.2);
                          textColor = Colors.red.shade200;
                       }
                    } else {
                       textColor = textColor?.withOpacity(0.5);
                    }
                  }

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border.all(color: borderColor!, width: _selectedOption != null && (index == question.correctAnswerIndex || index == _selectedOption) ? 2 : 1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      onTap: () => _handleAnswer(index),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: textColor,
                                ),
                              ),
                            ),
                            if (icon != null)
                              Icon(icon, color: textColor),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)).slideX();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
