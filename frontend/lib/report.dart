import 'dart:convert';
import 'package:file_selector/file_selector.dart';

Future<void> downloadReport(List<dynamic> results) async {
  String safe(Object? v) => const HtmlEscape().convert('${v ?? ''}');
  int count(String status) =>
      results.where((r) => r['status'] == status).length;

  final html = StringBuffer('''<!doctype html><meta charset="utf-8">
<title>GRC assessment report</title>
<style>body{font-family:sans-serif;max-width:760px;margin:32px auto;padding:0 16px;line-height:1.5}
section{border-top:1px solid #ccc;padding:8px 0;break-inside:avoid}</style>
<h1>GRC assessment report</h1>
<p>Generated ${safe(DateTime.now().toString().split('.').first)}</p>
<p><b>Summary:</b> ${count('met')} met, ${count('partial')} partial,
${count('missing')} missing, ${count('review')} to review,
out of ${results.length} controls.</p>
<p><i>AI-assisted observations on a limited set of controls. This is not a
certification or legal advice. A qualified person should check it.</i></p>''');

  for (final r in results) {
    final maps = (r['frameworks'] as Map)
        .entries
        .map((e) => '${e.key} ${e.value}')
        .join(', ');
    html.write('<section><h2>${safe(r['id'])} ${safe(r['title'])}</h2>'
        '<p><b>Status:</b> ${safe(r['status'])} &middot; '
        '<b>Risk:</b> ${safe(r['risk'])}</p>'
        '<p>${safe(maps)}</p><p>${safe(r['reason'])}</p>');
    if ('${r['evidence']}'.isNotEmpty) {
      html.write('<p><b>Evidence:</b> ${safe(r['evidence'])} '
          '[${safe(r['source'])}]</p>');
    }
    if ('${r['fix']}'.isNotEmpty) {
      html.write('<p><b>Recommended action:</b> ${safe(r['fix'])}</p>');
    }
    html.write('</section>');
  }

  await XFile.fromData(utf8.encode(html.toString()),
          mimeType: 'text/html', name: 'grc-report.html')
      .saveTo('grc-report.html');
}
