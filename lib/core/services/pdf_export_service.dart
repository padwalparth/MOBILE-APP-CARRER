import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../features/bot/domain/entities/chat_message.dart';

class PdfExportService {
  static Future<void> generateCareerReport({
    required String userName,
    required String goal,
    required List<ChatMessage> messages,
  }) async {
    final pdf = pw.Document();

    // Custom fonts
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData(
          defaultTextStyle: pw.TextStyle(font: font, fontSize: 10),
        ),
        build: (context) => [
          // Header Bar
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(horizontal: 30, vertical: 40),
            decoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF0A0A0A), // Deep Obsidian
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'CAREERCRACK REPORT',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 24,
                    color: const PdfColor.fromInt(0xFFD4FF00), // Cyber Lime
                    letterSpacing: 2,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'DECODING YOUR FUTURE PATHWAY',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 30),

          // User Info Section
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: const PdfColor.fromInt(0xFFD4FF00), width: 0.5),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'STRATEGY FOR: ${userName.toUpperCase()}',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 14,
                    color: const PdfColor.fromInt(0xFF0A0A0A),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text('CORE GOAL: ${goal}', style: const pw.TextStyle(fontSize: 12)),
                pw.SizedBox(height: 4),
                pw.Text('GENERATED ON: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
              ],
            ),
          ),

          pw.SizedBox(height: 40),

          pw.Text(
             'INSIGHT LOG',
             style: pw.TextStyle(
               font: fontBold,
               fontSize: 12,
               letterSpacing: 1,
               color: const PdfColor.fromInt(0xFFFF007A), // Neon Rose
             ),
          ),
          pw.Divider(color: PdfColors.grey300),
          pw.SizedBox(height: 15),

          // Messages
          ...messages.map((msg) {
            final isUser = msg.isUser;
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    isUser ? 'USER:' : 'CAREERCRACK:',
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 9,
                      color: isUser
                          ? PdfColors.grey800
                          : const PdfColor.fromInt(0xFF0A0A0A),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    msg.text,
                    style: pw.TextStyle(
                      fontSize: 11,
                      color: isUser ? PdfColors.grey700 : PdfColors.black,
                      lineSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
        footer: (context) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(top: 20),
          child: pw.Column(
            children: [
               pw.Divider(color: PdfColors.grey200),
               pw.SizedBox(height: 10),
               pw.Text(
                 'STAY HARD. DREAM BIG. - TEAM CAREERCRACK',
                 style: pw.TextStyle(
                   font: fontBold,
                   fontSize: 9,
                   color: PdfColors.grey600,
                   letterSpacing: 1,
                 ),
               ),
            ],
          )
        ),
      ),
    );

    // Prompt user to save/print the PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Career_Report_${DateTime.now().toIso8601String().split('T')[0]}.pdf',
    );
  }

  static Future<void> generateStudentJourneyReport({
    required String userName,
    required String email,
    required String? grade,
    required List<Map<String, dynamic>> quizResults,
    String? interestField,
  }) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData(defaultTextStyle: pw.TextStyle(font: font, fontSize: 10)),
        build: (context) => [
          // Premium Header
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 30, horizontal: 30),
            decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF1A1A1A)),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('STUDENT JOURNEY REPORT', style: pw.TextStyle(font: fontBold, fontSize: 18, color: const PdfColor.fromInt(0xFFD4FF00))),
                    pw.Text('CAREERCRACK AI ADVISORY', style: pw.TextStyle(fontSize: 8, color: PdfColors.white, letterSpacing: 1.5)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(userName.toUpperCase(), style: pw.TextStyle(font: fontBold, fontSize: 12, color: PdfColors.white)),
                    pw.Text(email, style: const pw.TextStyle(fontSize: 8, color: PdfColors.white)),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 30),

          // Profile Section
          pw.Text('ACADEMIC PROFILE', style: pw.TextStyle(font: fontBold, fontSize: 11, color: PdfColors.grey700)),
          pw.Divider(color: PdfColors.grey200),
          pw.SizedBox(height: 10),
          pw.Row(
            children: [
              _buildInfoBlock('GRADE/CLASS', grade ?? 'Not Specified', fontBold),
              pw.SizedBox(width: 40),
              _buildInfoBlock('INTEREST FIELD', interestField ?? 'Exploring', fontBold),
            ],
          ),
          pw.SizedBox(height: 40),

          // Assessment Results
          pw.Text('ASSESSMENT ANALYTICS', style: pw.TextStyle(font: fontBold, fontSize: 11, color: PdfColors.grey700)),
          pw.Divider(color: PdfColors.grey200),
          pw.SizedBox(height: 15),

          if (quizResults.isEmpty)
             pw.Text('No career assessments completed yet.', style: pw.TextStyle(font: font, fontStyle: pw.FontStyle.italic, color: PdfColors.grey500))
          else
            ...quizResults.map((result) {
              final date = (result['timestamp'] as dynamic).toDate();
              final careers = (result['recommendedCareers'] as List? ?? []);
              
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 25),
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('TEST DATE: ${date.day}/${date.month}/${date.year}', style: pw.TextStyle(font: fontBold, fontSize: 9)),
                    pw.SizedBox(height: 10),
                    pw.Text('RECOMMENDED PATHS:', style: pw.TextStyle(font: fontBold, fontSize: 8, color: PdfColors.grey600)),
                    pw.SizedBox(height: 8),
                    ...careers.map((c) => pw.Bullet(
                      text: '${c['name']} (${(c['confidenceScore'] * 100).toInt()}% match)',
                      style: const pw.TextStyle(fontSize: 10),
                    )),
                  ],
                ),
              );
            }),

          pw.SizedBox(height: 40),
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300), borderRadius: pw.BorderRadius.circular(12)),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                 pw.Text('COUNSELOR REMARKS', style: pw.TextStyle(font: fontBold, fontSize: 10)),
                 pw.SizedBox(height: 10),
                 pw.Container(height: 100, width: double.infinity, color: PdfColors.white),
              ],
            ),
          ),
        ],
        footer: (context) => pw.Container(
           alignment: pw.Alignment.centerRight,
           child: pw.Text('Page ${context.pageNumber} of ${context.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Journey_Report_${userName.replaceAll(' ', '_')}.pdf',
    );
  }

  static pw.Widget _buildInfoBlock(String label, String value, pw.Font fontBold) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
        pw.SizedBox(height: 2),
        pw.Text(value.toUpperCase(), style: pw.TextStyle(font: fontBold, fontSize: 13)),
      ],
    );
  }
}
