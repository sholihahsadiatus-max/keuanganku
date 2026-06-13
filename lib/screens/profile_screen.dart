import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'add_transaction_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;

  int pemasukan = 0;
  int pengeluaran = 0;
  String username = "User";

  @override
  void initState() {
    super.initState();
    loadData();
  }

 Future<void> loadData() async {
  try {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    username = user.email ?? "User";

    final data = await supabase
        .from('transaksi')
        .select()
        .eq('user_id', user.id);

    int totalMasuk = 0;
    int totalKeluar = 0;

    for (var item in data) {
      String tipe =
          item['tipe'].toString().toLowerCase();

      int nominal =
          int.parse(item['nominal'].toString());

      if (tipe == 'pemasukan') {
        totalMasuk += nominal;
      } else {
        totalKeluar += nominal;
      }
    }

    setState(() {
      pemasukan = totalMasuk;
      pengeluaran = totalKeluar;
    });
  } catch (e) {
    debugPrint(e.toString());
  }
}

  @override
Widget build(BuildContext context) {
  int saldo = pemasukan - pengeluaran;

  return Scaffold(
    backgroundColor: const Color(0xFFF5F6FA),

    appBar: AppBar(
      title: const Text("Profile"),
      centerTitle: true,
      backgroundColor: const Color.fromARGB(255, 92, 97, 231),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
            onPressed: () async {
            await supabase.auth.signOut();

            if (!mounted) return;

            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          },
        ),
      ],
    ),

    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          /// USER CARD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color.fromARGB(255, 79, 95, 239),
                  Color.fromARGB(255, 150, 143, 248),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Selamat Datang 👋",
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// SALDO
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text("Saldo Saat Ini"),
                const SizedBox(height: 8),
                Text(
                  "Rp $saldo",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// STAT CARD
          Row(
            children: [
              Expanded(
                child: statCard(
                  "Pemasukan",
                  pemasukan,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: statCard(
                  "Pengeluaran",
                  pengeluaran,
                  Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          /// CHART
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  "Statistik Keuangan",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  height: 180,
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment:
                        CrossAxisAlignment.end,
                    children: [
                      bar(
                        "Masuk",
                        pemasukan,
                        Colors.green,
                      ),
                      bar(
                        "Keluar",
                        pengeluaran,
                        Colors.red,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),

    bottomNavigationBar: BottomNavigationBar(
      currentIndex: 2,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF3A7BD5),
      unselectedItemColor: Colors.grey,

      onTap: (index) async {
        if (index == 0) {
          Navigator.pop(context);
        }

        if (index == 1) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddTransactionScreen(),
            ),
          );

          if (mounted) {
            loadData();
          }
        }
      },

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: "Home",
        ),

        BottomNavigationBarItem(
          icon: Icon(
            Icons.add_circle,
            size: 35,
          ),
          label: "Tambah",
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: "Akun",
        ),
      ],
    ),
  );
}

  Widget statCard(String title, int value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(title),
          const SizedBox(height: 6),
          Text(
            "Rp $value",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget bar(String label, int value, Color color,) {
  int maxValue =
      pemasukan > pengeluaran
          ? pemasukan
          : pengeluaran;

  double height =
      maxValue == 0
          ? 20
          : (value / maxValue) * 120;

  if (height < 20) {
    height = 20;
  }

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 45,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }
}