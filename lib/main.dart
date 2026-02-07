import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Snack Inventory',
      theme: ThemeData(
        useMaterial3: true,
        // เน้นโทนสีขาว-เทา เพื่อความ Minimal
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.grey,
          primary: const Color(0xFF2D2D2D), // สีดำถ่าน
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // สีพื้นหลังขาวนวล
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      home: const MyHomePage(title: 'Snack List'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _snackNameCtrl = TextEditingController();
  final _snackTypeCtrl = TextEditingController();
  final _snackPriceCtrl = TextEditingController();

  void addSnack() async {
    if (_snackNameCtrl.text.isEmpty) return;

    try {
      await FirebaseFirestore.instance.collection("snacks").add({
        "snackName": _snackNameCtrl.text,
        "snackType": _snackTypeCtrl.text,
        "snackPrice": _snackPriceCtrl.text,
        "createdAt": FieldValue.serverTimestamp(),
      });

      // ล้างข้อมูล
      _snackNameCtrl.clear();
      _snackTypeCtrl.clear();
      _snackPriceCtrl.clear();

      // แสดงสถานะแจ้งเตือน (SnackBar)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('บันทึกข้อมูลเรียบร้อยแล้ว'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
            backgroundColor: Color(0xFF4CAF50), // สีเขียวอ่อนแบบ Minimal
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาด: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // ส่วนของฟอร์มกรอกข้อมูล
            _buildCustomTextField(_snackNameCtrl, "ชื่อขนม", Icons.fastfood_outlined),
            const SizedBox(height: 12),
            _buildCustomTextField(_snackTypeCtrl, "ประเภทขนม", Icons.category_outlined),
            const SizedBox(height: 12),
            _buildCustomTextField(_snackPriceCtrl, "ราคา", Icons.attach_money_rounded, isNumber: true),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D2D2D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: addSnack,
                child: const Text("บันทึกข้อมูล", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),

            const SizedBox(height: 30),
            const Divider(color: Colors.black12),
            const SizedBox(height: 10),

            // รายการแสดงผล
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance.collection("snacks").snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                  }
                  if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));

                  final docs = snapshot.data!.docs;

                  return GridView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data();
                      return _buildSnackCard(context, data);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ฟังก์ชันสร้าง TextField สไตล์ Minimal
  Widget _buildCustomTextField(TextEditingController ctrl, String hint, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, size: 20, color: Colors.grey),
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black26),
        ),
      ),
    );
  }

  // ฟังก์ชันสร้าง Card แสดงรายการขนม
  Widget _buildSnackCard(BuildContext context, Map<String, dynamic> data) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SnackDetailPage(snack: data))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cookie, size: 40, color: Color(0xFFD7CCC8)),
            const SizedBox(height: 10),
            Text(
              data['snackName'] ?? '-',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              textAlign: TextAlign.center,
            ),
            Text(
              "฿${data['snackPrice'] ?? '0'}",
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class SnackDetailPage extends StatelessWidget {
  final dynamic snack;
  const SnackDetailPage({super.key, required this.snack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail")),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Color(0xFFF1F1F1),
                child: Icon(Icons.fastfood, size: 50, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              Text(snack['snackName'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(snack['snackType'], style: TextStyle(fontSize: 16, color: Colors.grey[600])),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  "ราคา ${snack['snackPrice']} บาท",
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}