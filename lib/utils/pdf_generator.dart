import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/project_model.dart';
import '../models/company_model.dart';
import '../db/database_helper.dart';

class PdfGenerator {
  static Future<File> generateInvoice(
    Project project,
    Company company, {
    bool includeSignature = true,
  }) async {
    final pdf = pw.Document();

    // 1. Fetch Settings & Set Branding Colors
    final settings = await DatabaseHelper.instance.getSettings();
    final String compName =
        settings['companyName']?.toString().isNotEmpty == true
        ? settings['companyName']
        : 'AL-HASEEB STEEL FABRICATION';
    final String ownerName =
        settings['ownerName']?.toString().isNotEmpty == true
        ? settings['ownerName']
        : 'Muhammad Saleem Shahid';
    final String contact =
        settings['contactPhone']?.toString().isNotEmpty == true
        ? settings['contactPhone']
        : '+92 000 0000000';
    final String? sigPath = settings['signaturePath'];

    // LumenGrid Brand Colors for PDF
    final PdfColor primaryColor = PdfColor.fromHex('#0F2027');
    final PdfColor accentColor = PdfColor.fromHex('#F57C00');
    final PdfColor lightGrey = PdfColor.fromHex('#F8F9FA');

    // 2. Calculations
    double panelWattage =
        double.tryParse(
          project.rateWattage.replaceAll(RegExp(r'[^0-9.]'), ''),
        ) ??
        0;
    double totalCapacityWatts = project.installedPanels * panelWattage;
    double laborTotal = totalCapacityWatts * project.ratePerWatt;
    double grandTotal = laborTotal + project.extraExpenses;

    // Meta Data
    String invoiceNo =
        "INV-${DateTime.now().year}-${project.id.toString().padLeft(3, '0')}";
    String currentDate = DateFormat('dd MMM, yyyy').format(DateTime.now());

    // Signature Logic
    pw.Widget signatureWidget = pw.SizedBox(height: 60);
    if (includeSignature &&
        sigPath != null &&
        sigPath.isNotEmpty &&
        File(sigPath).existsSync()) {
      final imageBytes = File(sigPath).readAsBytesSync();
      signatureWidget = pw.Image(
        pw.MemoryImage(imageBytes),
        height: 60,
        fit: pw.BoxFit.contain,
      );
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(0), // Full bleed for header
        build: (pw.Context context) {
          return [
            // --- PREMIUM COLORED HEADER ---
            pw.Container(
              color: primaryColor,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 40,
                vertical: 30,
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        compName.toUpperCase(),
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        "Excellence in Solar Structures & Installation",
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontStyle: pw.FontStyle.italic,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    decoration: pw.BoxDecoration(
                      color: accentColor,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Text(
                      "INVOICE",
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- PAGE CONTENT WRAPPER ---
            pw.Padding(
              padding: const pw.EdgeInsets.all(40),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // --- CONTACT & CLIENT INFO BLOCK ---
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Our Info
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            "FROM:",
                            style: pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey600,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            compName,
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            "Proprietor: $ownerName",
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                          pw.Text(
                            "Contact: $contact",
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                      // Meta Info
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            "Invoice No: $invoiceNo",
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            "Date: $currentDate",
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                          pw.Text(
                            "Project ID: ${project.id}",
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 25),

                  // Client Info Box
                  pw.Container(
                    padding: const pw.EdgeInsets.all(15),
                    decoration: pw.BoxDecoration(
                      color: lightGrey,
                      borderRadius: pw.BorderRadius.circular(10),
                      border: pw.Border.all(color: PdfColors.grey300),
                    ),
                    child: pw.Row(
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                "BILL TO:",
                                style: pw.TextStyle(
                                  fontSize: 10,
                                  color: accentColor,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 4),
                              pw.Text(
                                project.clientName.toUpperCase(),
                                style: pw.TextStyle(
                                  fontSize: 14,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.Text(
                                project.location,
                                style: const pw.TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 30),

                  // --- DESCRIPTION ---
                  pw.Text(
                    "SCOPE OF WORK",
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  pw.Divider(color: accentColor, thickness: 1.5),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    "Professional fabrication, welding, painting, and safe mounting of solar structures at ${project.location}. This includes complete labor and structural alignment as per the agreed specifications.",
                    style: const pw.TextStyle(fontSize: 10, lineSpacing: 1.5),
                  ),
                  pw.SizedBox(height: 20),

                  // --- PROFESSIONAL TABLE ---
                  pw.TableHelper.fromTextArray(
                    border: pw.TableBorder.all(
                      color: PdfColors.grey300,
                      width: 1,
                    ),
                    headerStyle: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                      fontSize: 10,
                    ),
                    headerDecoration: pw.BoxDecoration(color: primaryColor),
                    cellStyle: const pw.TextStyle(fontSize: 10),
                    cellPadding: const pw.EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    cellAlignments: {
                      0: pw.Alignment.centerLeft,
                      1: pw.Alignment.centerLeft,
                      2: pw.Alignment.centerRight,
                      3: pw.Alignment.centerRight,
                    },
                    columnWidths: {
                      0: const pw.FlexColumnWidth(3),
                      1: const pw.FlexColumnWidth(2.5),
                      2: const pw.FlexColumnWidth(2),
                      3: const pw.FlexColumnWidth(2.5),
                    },
                    headers: [
                      'Description',
                      'Specifications',
                      'Qty / Rate',
                      'Amount (PKR)',
                    ],
                    data: [
                      [
                        'Solar Structure Fabrication\n(Calculated: Total Watts x Rate)',
                        '${project.installedPanels} Panels x ${panelWattage.toStringAsFixed(0)}W\nTotal: ${totalCapacityWatts.toStringAsFixed(0)} Watts',
                        '${project.ratePerWatt} PKR/W',
                        laborTotal.toStringAsFixed(2),
                      ],
                      [
                        'Extra Expenditures\n(Civil work, transport, etc.)',
                        'As preset in project details',
                        'Fixed Cost',
                        project.extraExpenses.toStringAsFixed(2),
                      ],
                    ],
                  ),
                  pw.SizedBox(height: 15),

                  // --- TOTALS BLOCK ---
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.end,
                    children: [
                      pw.Container(
                        width: 280,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 12,
                              ),
                              decoration: pw.BoxDecoration(
                                color: primaryColor,
                                borderRadius: pw.BorderRadius.circular(8),
                              ),
                              child: pw.Row(
                                mainAxisAlignment:
                                    pw.MainAxisAlignment.spaceBetween,
                                children: [
                                  pw.Text(
                                    "GRAND TOTAL:",
                                    style: pw.TextStyle(
                                      fontSize: 12,
                                      fontWeight: pw.FontWeight.bold,
                                      color: PdfColors.white,
                                    ),
                                  ),
                                  pw.Text(
                                    "PKR ${grandTotal.toStringAsFixed(2)}/-",
                                    style: pw.TextStyle(
                                      fontSize: 14,
                                      fontWeight: pw.FontWeight.bold,
                                      color: accentColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            pw.SizedBox(height: 10),
                            pw.Text(
                              "Amount in Words: ${_convertToWords(grandTotal.toInt())} Rupees Only",
                              style: pw.TextStyle(
                                fontSize: 10,
                                fontStyle: pw.FontStyle.italic,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.grey700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 60),

                  // --- FOOTER & SIGNATURES ---
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      // Digital Signature Area
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          signatureWidget,
                          pw.Container(
                            width: 180,
                            height: 1,
                            color: primaryColor,
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            "Authorized Signature",
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            ownerName,
                            style: pw.TextStyle(
                              fontSize: 8,
                              color: PdfColors.grey600,
                            ),
                          ),
                        ],
                      ),
                      // Client Signature Area
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.SizedBox(
                            height: 60,
                          ), // Space for physical signature
                          pw.Container(
                            width: 180,
                            height: 1,
                            color: primaryColor,
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            "Client Signature",
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            "Sign upon verification",
                            style: pw.TextStyle(
                              fontSize: 8,
                              color: PdfColors.grey600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/Invoice_${invoiceNo}.pdf");
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  static String _convertToWords(int number) {
    if (number == 0) return "Zero";
    final units = [
      "",
      "One",
      "Two",
      "Three",
      "Four",
      "Five",
      "Six",
      "Seven",
      "Eight",
      "Nine",
      "Ten",
      "Eleven",
      "Twelve",
      "Thirteen",
      "Fourteen",
      "Fifteen",
      "Sixteen",
      "Seventeen",
      "Eighteen",
      "Nineteen",
    ];
    final tens = [
      "",
      "",
      "Twenty",
      "Thirty",
      "Forty",
      "Fifty",
      "Sixty",
      "Seventy",
      "Eighty",
      "Ninety",
    ];

    String convert(int n) {
      if (n < 20) return units[n];
      if (n < 100) return "${tens[n ~/ 10]} ${units[n % 10]}".trim();
      if (n < 1000)
        return "${units[n ~/ 100]} Hundred ${convert(n % 100)}".trim();
      if (n < 100000)
        return "${convert(n ~/ 1000)} Thousand ${convert(n % 1000)}".trim();
      if (n < 10000000)
        return "${convert(n ~/ 100000)} Lakh ${convert(n % 100000)}".trim();
      return "${convert(n ~/ 10000000)} Crore ${convert(n % 10000000)}".trim();
    }

    return convert(number);
  }
}
