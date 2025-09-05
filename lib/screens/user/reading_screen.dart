import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../../services/api_service.dart';

class ReadingScreen extends StatefulWidget {
  final int userId;
  final int bookId;

  ReadingScreen({required this.userId, required this.bookId});

  @override
  _ReadingScreenState createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  int currentPage = 0;
  int totalPages = 0;
  bool isReady = false;
  PDFViewController? pdfViewController;
  String? localFilePath;
  List<Map<String, dynamic>> notes = [];
  TextEditingController noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    downloadPdf();
    fetchLastPage();
  }

  Future<void> downloadPdf() async {
    try {
      final kitap = await ApiService.getBookDetail(widget.bookId);

      if (kitap.isEmpty || kitap['pdf_link'] == null) {
        print("Kitap PDF linki bulunamadı!");
        return;
      }

      final pdfUrl = kitap['pdf_link'];
      print("PDF URL: $pdfUrl");

      final response = await http.get(Uri.parse(pdfUrl));
      final bytes = response.bodyBytes;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/temp_${widget.bookId}.pdf');
      await file.writeAsBytes(bytes, flush: true);

      if (mounted) setState(() => localFilePath = file.path);
    } catch (e) {
      print("PDF indirilemedi: $e");
    }
  }

  void fetchLastPage() async {
    try {
      int lastPage = await ApiService.getLastPage(widget.userId, widget.bookId);
      if (mounted) setState(() => currentPage = lastPage);
      fetchNotes();
    } catch (e) {
      print("Son sayfa alınamadı: $e");
    }
  }

  void saveLastPage(int page) async {
    await ApiService.saveLastPage(widget.userId, widget.bookId, page);
  }

  void fetchNotes() async {
    try {
      List<Map<String, dynamic>> pageNotes =
          await ApiService.getNotes(widget.userId, widget.bookId, currentPage);
      if (mounted) setState(() => notes = pageNotes);
    } catch (e) {
      print("Notlar alınamadı: $e");
    }
  }

  void addNote() async {
    if (noteController.text.trim().isEmpty) return;
    await ApiService.addNote(widget.userId, widget.bookId, currentPage, noteController.text);
    noteController.clear();
    fetchNotes();
  }

  @override
  Widget build(BuildContext context) {
    if (localFilePath == null) {
      return Scaffold(
        appBar: AppBar(title: Text("Kitap Okuma")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("Kitap Okuma")),
      body: Column(
        children: [
          // PDF kısmı
          Expanded(
            flex: 8,
            child: PDFView(
              filePath: localFilePath,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageFling: true,
              defaultPage: currentPage,
              onRender: (_pages) {
                setState(() {
                  totalPages = _pages ?? 0;
                  isReady = true;
                });
              },
              onViewCreated: (PDFViewController vc) => pdfViewController = vc,
              onPageChanged: (int? page, int? total) {
                currentPage = page ?? 0;
                saveLastPage(currentPage);
                fetchNotes();
              },
              onError: (error) => print("PDFView Hatası: $error"),
              onPageError: (page, error) => print('Sayfa $page hatası: $error'),
            ),
          ),
          // Sayfa numarası ve not alanı
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.grey.shade200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Sayfa: ${currentPage + 1} / $totalPages", style: TextStyle(fontSize: 16)),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: noteController,
                        decoration: InputDecoration(
                          hintText: "Not ekle...",
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.send),
                      onPressed: addNote,
                    )
                  ],
                ),
                SizedBox(height: 8),
                Container(
                  height: 100,
                  child: ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return ListTile(
                        dense: true,
                        title: Text(note['icerik']),
                      );
                    },
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
