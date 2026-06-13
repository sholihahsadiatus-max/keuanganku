import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'add_transaction_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;

  List transaksi = [];

  int totalSaldo = 0;
  int totalPemasukan = 0;
  int totalPengeluaran = 0;

  @override
  void initState() {
    super.initState();
    getTransaksi();
  }

  Future<void> getTransaksi() async {
  try {
    final user =
        Supabase.instance.client.auth.currentUser;

    if (user == null) return;

    final data = await supabase
        .from('transaksi')
        .select()
        .eq('user_id', user.id)
        .order(
          'created_at',
          ascending: false,
        );

    transaksi = data;

    totalPemasukan = 0;
    totalPengeluaran = 0;

    for (var item in transaksi) {
      String tipe =
          item['tipe'].toString().toLowerCase();

      int nominal =
          int.parse(item['nominal'].toString());

      if (tipe == 'pemasukan') {
        totalPemasukan += nominal;
      } else {
        totalPengeluaran += nominal;
      }
    }

    totalSaldo =
        totalPemasukan - totalPengeluaran;

    setState(() {});
  } catch (e) {
    debugPrint(e.toString());
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF5F9CF9),
                    Color(0xFF3A7BD5),
                  ],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Keuanganku 💰",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white
                          .withOpacity(0.2),
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Total Saldo",
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Rp $totalSaldo",
                          style:
                              const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          "Pemasukan",
                          "Rp $totalPemasukan",
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _infoCard(
                          "Pengeluaran",
                          "Rp $totalPengeluaran",
                          Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            const Padding(
              padding:
                  EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Align(
                alignment:
                    Alignment.centerLeft,
                child: Text(
                  "Riwayat Transaksi",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: RefreshIndicator(
                onRefresh: getTransaksi,
                child: transaksi.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 100),
                          Center(
                            child: Text(
                              "Belum ada transaksi",
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        itemCount:
                            transaksi.length,
                        padding:
                            const EdgeInsets.all(
                                15),
                        itemBuilder:
                            (context, index) {
                          final item =
                              transaksi[index];

                          bool pemasukan =
                              item['tipe']
                                      .toString()
                                      .toLowerCase() ==
                                  'pemasukan';

                          return Card(
                            elevation: 2,
                            child: ListTile(
                              leading:
                                  CircleAvatar(
                                backgroundColor:
                                    pemasukan
                                        ? Colors
                                            .green
                                        : Colors.red,
                                child: Icon(
                                  pemasukan
                                      ? Icons
                                          .arrow_downward
                                      : Icons
                                          .arrow_upward,
                                  color:
                                      Colors.white,
                                ),
                              ),
                              title: Text(
                                  item['nama']),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item['tipe']),
                                  const SizedBox(height: 3),
                                  Text(
                                    DateTime.parse(item['created_at'])
                                        .toString()
                                        .substring(0, 10),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Text(
                                "Rp ${item['nominal']}",
                                style:
                                    TextStyle(
                                  color:
                                      pemasukan
                                          ? Colors
                                              .green
                                          : Colors
                                              .red,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF3A7BD5),
        unselectedItemColor: Colors.grey,

        onTap: (index) async {
          if (index == 1) {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const AddTransactionScreen(),
              ),
            );

            getTransaksi();
          }

          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const ProfileScreen(),
              ),
            );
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
}

Widget _infoCard(
  String title,
  String amount,
  Color color,
) {
  return Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(15),
    ),
    child: Column(
      children: [
        Text(title),
        const SizedBox(height: 5),
        Text(
          amount,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}