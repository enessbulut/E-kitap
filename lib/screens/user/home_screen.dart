import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../user/reading_screen.dart';
import '../user/account_screen.dart'; // <-- burayı ekledik

class HomeScreen extends StatefulWidget {
  final int userId;

  const HomeScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> books = [];
  bool isLoading = true;
  dynamic selectedBook;
  int lastPage = 0;
  int _selectedIndex = 0; // <-- alt menü index

  @override
  void initState() {
    super.initState();
    fetchBooks();
  }

  void fetchBooks() async {
    try {
      final data = await ApiService.getBooks();
      setState(() {
        books = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        books = [];
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Kitaplar yüklenemedi: $e")),
      );
    }
  }

  void selectBook(dynamic book) async {
    setState(() {
      selectedBook = book;
      lastPage = 0;
    });
    try {
      int page = await ApiService.getLastPage(
        widget.userId,
        int.parse(book['id'].toString()),
      );
      if (mounted) setState(() => lastPage = page);
    } catch (e) {
      print("Son sayfa alınamadı: $e");
    }
  }

  // Kitap ekranı (senin mevcut yapın)
  Widget _buildBooksView() {
    return isLoading
        ? Center(child: CircularProgressIndicator())
        : Row(
            children: [
              // Sol menü
              Container(
                width: 200,
                color: Colors.indigo.shade50,
                child: ListView.builder(
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return InkWell(
                      onTap: () => selectBook(book),
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey.shade300),
                          ),
                          color: selectedBook != null &&
                                  selectedBook['id'] == book['id']
                              ? Colors.indigo.shade100
                              : Colors.transparent,
                        ),
                        child: Text(book['baslik']),
                      ),
                    );
                  },
                ),
              ),

              // Sağ ana ekran
              Expanded(
                child: selectedBook == null
                    ? Center(child: Text("Kitap seçiniz"))
                    : Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedBook['baslik'],
                              style: TextStyle(
                                  fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Yazar: ${selectedBook['author'] ?? ''}",
                              style: TextStyle(fontSize: 20),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Son kaldığınız sayfa: $lastPage",
                              style: TextStyle(
                                  fontSize: 18, color: Colors.grey[700]),
                            ),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReadingScreen(
                                      userId: widget.userId,
                                      bookId: int.parse(
                                        selectedBook['id'].toString(),
                                      ),
                                    ),
                                  ),
                                ).then((_) {
                                  if (selectedBook != null) {
                                    selectBook(selectedBook);
                                  }
                                });
                              },
                              child: Text("Kitabı Oku"),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Kitaplar")),
      body: _selectedIndex == 0
          ? _buildBooksView()
          : AccountScreen(userId: widget.userId), // <-- Hesabım ekranı

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: "Kitaplar",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Hesabım",
          ),
        ],
      ),
    );
  }
}
