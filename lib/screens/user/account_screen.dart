import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AccountScreen extends StatefulWidget {
  final int userId;

  const AccountScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _AccountScreenState createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      final data = await ApiService.getUser(widget.userId); // <-- API çağrısı
      setState(() {
        userData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Kullanıcı bilgileri yüklenemedi: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : userData == null
              ? Center(child: Text("Bilgiler bulunamadı"))
              : Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade600, Colors.purple.shade400],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        SizedBox(height: 20),

                        // Profil Resmi + İsim
                        Center(
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 60,
                                backgroundColor: Colors.white,
                                child: Icon(Icons.person,
                                    size: 70, color: Colors.grey.shade700),
                              ),
                              SizedBox(height: 15),
                              Text(
                                userData!['adsoyad'] ?? '',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                userData!['email'] ?? '',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 30),

                        // Bilgi Kartları
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(30),
                                topRight: Radius.circular(30),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, -2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Hesap Bilgileri",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    )),
                                SizedBox(height: 20),

                                // Ad Soyad
                                ListTile(
                                  leading: Icon(Icons.badge,
                                      color: Colors.blue.shade600),
                                  title: Text("Ad Soyad"),
                                  subtitle:
                                      Text(userData!['adsoyad'] ?? "—"),
                                ),

                                // E-Posta
                                ListTile(
                                  leading: Icon(Icons.email,
                                      color: Colors.purple.shade400),
                                  title: Text("E-posta"),
                                  subtitle:
                                      Text(userData!['email'] ?? "—"),
                                ),

                                Spacer(),

                                // Çıkış Butonu
                                Center(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.of(context)
                                          .pushReplacementNamed('/login');
                                    },
                                    icon: Icon(Icons.logout),
                                    label: Text("Çıkış Yap"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 30, vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
