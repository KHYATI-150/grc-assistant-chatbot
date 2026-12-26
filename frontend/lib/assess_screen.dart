import 'package:flutter/material.dart';
import 'cognito.dart' as cognito;
import 'main.dart';
import 'report.dart';

class AssessScreen extends StatefulWidget {
  const AssessScreen({super.key});

  @override
  State<AssessScreen> createState() => _AssessScreenState();
}

class _AssessScreenState extends State<AssessScreen> {
  static const frameworks = ['ISO 27001', 'GDPR', 'SOC 2', 'NIST CSF'];
  String framework = frameworks.first;
  List<dynamic>? results;
  String? error;
  bool busy = false;

  Future<void> run() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final data = await cognito.runAssessment();
      if (mounted) setState(() => results = data);
    } on cognito.AuthError catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) setState(() => error = 'Could not connect. Try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Color colour(String risk) => switch (risk) {
        'High' => Colors.redAccent,
        'Medium' => Colors.orangeAccent,
        'Low' => Colors.yellowAccent,
        _ => Colors.greenAccent,
      };

  Widget card(dynamic r) {
    final risk = '${r['risk']}';
    final status = '${r['status']}'.toUpperCase();
    return Card(
      color: surface,
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        shape: const Border(),
        leading: Icon(
            risk == 'None' ? Icons.check_circle : Icons.warning_amber,
            color: colour(risk)),
        title: Text('${r['title']}'),
        subtitle: Text(
            '$status${risk == 'None' ? '' : ' · $risk risk'} · '
            '$framework ${r['frameworks'][framework]}',
            style: const TextStyle(color: muted)),
        childrenPadding: const EdgeInsets.all(16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${r['reason']}'),
          if ('${r['evidence']}'.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Evidence: “${r['evidence']}”\n${r['source']}'),
            ),
          if ('${r['fix']}'.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Fix: ${r['fix']}'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = results;
    final met = list?.where((r) => r['status'] == 'met').length ?? 0;
    return GlowPage(children: [
      const Align(alignment: Alignment.centerLeft, child: BackButton()),
      const Text('Gap analysis',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      const Text('AI-assisted observations, not a certification.',
          style: TextStyle(color: muted)),
      const SizedBox(height: 20),
      if (busy)
        const LinearProgressIndicator()
      else
        BlueButton(
            label: list == null ? 'Run analysis' : 'Run again', onTap: run),
      if (error != null)
        Padding(
            padding: const EdgeInsets.only(top: 16), child: Text(error!)),
      if (list != null) ...[
        const SizedBox(height: 20),
        Text('$met of ${list.length} controls met',
            style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in frameworks)
            ChoiceChip(
                label: Text(f),
                selected: framework == f,
                onSelected: (_) => setState(() => framework = f)),
        ]),
        const SizedBox(height: 12),
        OutlinedButton.icon(
            onPressed: () => downloadReport(list),
            icon: const Icon(Icons.download),
            label: const Text('Download report')),
        const SizedBox(height: 12),
        for (final r in list) card(r),
      ],
    ]);
  }
}
