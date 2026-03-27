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
          defaultTextStyle: pw.TextStyle(font: font, fontSize: 12),
        ),
        build: (context) => [
          // Header Bar
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(30),
            decoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF7E57C2), // Purple primary
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Your Career Report',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 28,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  'powered by PathwayIQ',
                  style: const pw.TextStyle(
                    fontSize: 14,
                    color: PdfColors.white,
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
              color: const PdfColor.fromInt(0xFFF3E5F5), // Light purple
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'User Information',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 18,
                    color: const PdfColor.fromInt(0xFF4A148C),
                  ),
                ),
                pw.SizedBox(height: 15),
                pw.Text('Name: ${(userName.isNotEmpty) ? userName : "Student"}'),
                pw.SizedBox(height: 5),
                pw.Text('Goal: ${(goal.isNotEmpty) ? goal : "Discovering my path"}'),
              ],
            ),
          ),

          pw.SizedBox(height: 30),

          pw.Text(
            'Chat Transcript',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 18,
              color: const PdfColor.fromInt(0xFF5E35B1),
            ),
          ),
          pw.SizedBox(height: 15),

          // Messages
          ...messages.map((msg) {
            final isUser = msg.isUser;
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 15),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    isUser ? 'You:' : 'PathwayIQ:',
                    style: pw.TextStyle(
                      font: fontBold,
                      color: isUser
                          ? const PdfColor.fromInt(0xFF333333)
                          : const PdfColor.fromInt(0xFF5E35B1),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(msg.text),
                ],
              ),
            );
          }),
        ],
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 20),
          child: pw.Text(
            'Dream big! - Team PathwayIQ',
            style: const pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey,
            ),
          ),
        ),
      ),
    );

    // Prompt user to save/print the PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Career_Report_${DateTime.now().toIso8601String().split('T')[0]}.pdf',
    );
  }
}
