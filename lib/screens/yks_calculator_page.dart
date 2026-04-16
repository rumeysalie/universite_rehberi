import 'package:flutter/material.dart';

import '../models/program.dart';
import '../repository/asset_program_repository.dart';
import '../repository/program_repository.dart';
import '../services/yks_calculator.dart';

class YksCalculatorPage extends StatefulWidget {
  final ProgramRepository repository;

  YksCalculatorPage({super.key, ProgramRepository? repository})
    : repository = repository ?? AssetProgramRepository.instance;

  @override
  State<YksCalculatorPage> createState() => _YksCalculatorPageState();
}

class _YksCalculatorPageState extends State<YksCalculatorPage> {
  final _formKey = GlobalKey<FormState>();

  final _turkishController = TextEditingController();
  final _socialController = TextEditingController();
  final _mathController = TextEditingController();
  final _scienceController = TextEditingController();
  final _aytMathController = TextEditingController();
  final _aytScienceController = TextEditingController();
  final _aytLiteratureController = TextEditingController();
  final _aytSocialController = TextEditingController();
  final _languageController = TextEditingController();
  final _diplomaGradeController = TextEditingController(text: '80');

  YksScoreType _scoreType = YksScoreType.say;
  YksEstimate? _estimate;

  @override
  void dispose() {
    _turkishController.dispose();
    _socialController.dispose();
    _mathController.dispose();
    _scienceController.dispose();
    _aytMathController.dispose();
    _aytScienceController.dispose();
    _aytLiteratureController.dispose();
    _aytSocialController.dispose();
    _languageController.dispose();
    _diplomaGradeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text('YKS Hesaplama')),
      body: FutureBuilder<List<Program>>(
        future: widget.repository.getAllPrograms(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final programs = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _PageIntro(),
                  const SizedBox(height: 16),
                  _buildScoreTypeCard(),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'TYT Netleri',
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _NetField(
                                controller: _turkishController,
                                label: 'Türkçe',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _NetField(
                                controller: _socialController,
                                label: 'Sosyal',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _NetField(
                                controller: _mathController,
                                label: 'Matematik',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _NetField(
                                controller: _scienceController,
                                label: 'Fen',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Alan Netleri',
                    child: Column(children: _buildScoreSpecificFields()),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Diploma Notu',
                    child: _NetField(
                      controller: _diplomaGradeController,
                      label: 'Diploma notu (0-100)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: () => _calculate(programs),
                      icon: const Icon(Icons.calculate),
                      label: const Text('Hesapla'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_estimate != null) _ResultCard(estimate: _estimate!),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScoreTypeCard() {
    return _SectionCard(
      title: 'Puan Türü',
      child: DropdownButtonFormField<YksScoreType>(
        initialValue: _scoreType,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFF9FAFB),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        items: YksScoreType.values
            .map(
              (type) => DropdownMenuItem(
                value: type,
                child: Text(YksCalculatorService.scoreTypeLabels[type]!),
              ),
            )
            .toList(),
        onChanged: (value) {
          if (value == null) return;
          setState(() => _scoreType = value);
        },
      ),
    );
  }

  List<Widget> _buildScoreSpecificFields() {
    switch (_scoreType) {
      case YksScoreType.tyt:
        return const [
          Text(
            'TYT puanı için yalnızca yukarıdaki TYT netleri ve diploma notu kullanılır.',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
        ];
      case YksScoreType.say:
        return [
          Row(
            children: [
              Expanded(
                child: _NetField(
                  controller: _aytMathController,
                  label: 'AYT Matematik',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NetField(
                  controller: _aytScienceController,
                  label: 'AYT Fen',
                ),
              ),
            ],
          ),
        ];
      case YksScoreType.ea:
        return [
          Row(
            children: [
              Expanded(
                child: _NetField(
                  controller: _aytMathController,
                  label: 'AYT Matematik',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NetField(
                  controller: _aytLiteratureController,
                  label: 'AYT Edebiyat',
                ),
              ),
            ],
          ),
        ];
      case YksScoreType.soz:
        return [
          Row(
            children: [
              Expanded(
                child: _NetField(
                  controller: _aytLiteratureController,
                  label: 'AYT Edebiyat',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NetField(
                  controller: _aytSocialController,
                  label: 'AYT Sosyal-2',
                ),
              ),
            ],
          ),
        ];
      case YksScoreType.dil:
        return [
          _NetField(controller: _languageController, label: 'YDT / Dil neti'),
        ];
    }
  }

  void _calculate(List<Program> programs) {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final inputs = YksInputs(
      scoreType: _scoreType,
      turkish: _parseDouble(_turkishController.text),
      social: _parseDouble(_socialController.text),
      math: _parseDouble(_mathController.text),
      science: _parseDouble(_scienceController.text),
      aytMath: _parseDouble(_aytMathController.text),
      aytScience: _parseDouble(_aytScienceController.text),
      aytLiterature: _parseDouble(_aytLiteratureController.text),
      aytSocial: _parseDouble(_aytSocialController.text),
      language: _parseDouble(_languageController.text),
      diplomaGrade: _parseDouble(_diplomaGradeController.text),
    );

    setState(() {
      _estimate = YksCalculatorService.calculate(
        inputs: inputs,
        programs: programs,
      );
    });
  }

  double _parseDouble(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0;
  }
}

class _PageIntro extends StatelessWidget {
  const _PageIntro();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Yaklaşık puan ve başarı sırası tahmini',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Bu ekran, girdiğin netlerden yaklaşık YKS puanı üretir ve uygulamadaki güncel program verilerine göre en yakın başarı sırasını tahmin eder.',
            style: TextStyle(color: Color(0xFF6B7280), height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _NetField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const _NetField({required this.controller, required this.label});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return null;
        final number = double.tryParse(text.replaceAll(',', '.'));
        if (number == null) {
          return 'Geçerli bir sayı gir';
        }
        if (number < 0) {
          return 'Net negatif olamaz';
        }
        return null;
      },
    );
  }
}

class _ResultCard extends StatelessWidget {
  final YksEstimate estimate;

  const _ResultCard({required this.estimate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tahmini Sonuç',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ResultMetric(
                  label: 'Tahmini puan',
                  value: estimate.score.toStringAsFixed(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ResultMetric(
                  label: 'Tahmini sıra',
                  value: estimate.estimatedRank?.toString() ?? 'Bulunamadı',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Yakın programlar',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          if (estimate.nearbyPrograms.isEmpty)
            const Text(
              'Bu puan türü için yakın karşılaştırma verisi bulunamadı.',
              style: TextStyle(color: Color(0xFF6B7280)),
            )
          else
            ...estimate.nearbyPrograms.map(
              (program) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${program.university} - ${program.department}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Taban puan: ${program.score.toStringAsFixed(2)} • Başarı sırası: ${program.rank}',
                      style: const TextStyle(color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ResultMetric extends StatelessWidget {
  final String label;
  final String value;

  const _ResultMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF4FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1D4ED8),
            ),
          ),
        ],
      ),
    );
  }
}
