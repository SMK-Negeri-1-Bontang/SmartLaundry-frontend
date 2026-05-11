import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';
import '../models/models.dart';
import 'auth_screens.dart';

// --- SCREEN 4: MAIN SCREEN ---
class MainScreen extends StatefulWidget {
  final int userId;
  const MainScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  String userName = "User";

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('userName') ?? "User";
    });
  }

  List<String> get appBarTitles => ["SmartLaundry", "Pesanan Saya", "Profil Saya"];

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(userId: widget.userId, userName: userName),
      OrdersScreen(userId: widget.userId),
      ProfileScreen(userName: userName, userId: widget.userId),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitles[_currentIndex], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5)),
        centerTitle: true,
        elevation: 10,
        shadowColor: const Color(0xFF673AB7).withOpacity(0.5),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF311B92), Color(0xFF03A9F4)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
        ),
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))]),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          selectedItemColor: const Color(0xFF673AB7),
          unselectedItemColor: Colors.grey.shade400,
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Beranda"),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: "Pesanan"),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profil"),
          ],
        ),
      ),
    );
  }
}

// --- TAB 1: HOME (LAYANAN) ---
class HomeScreen extends StatefulWidget {
  final int userId;
  final String userName;
  const HomeScreen({Key? key, required this.userId, required this.userName}) : super(key: key);
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Service> services = [];
  bool isLoading = true;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    fetchServices();
  }

  // --- SOLUSI FINAL: MENGAMBIL & MEMFILTER DATA DARI DATABASE ---
  Future<void> fetchServices() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/services'));
      if (response.statusCode == 200) {
        List<Service> fetchedServices = (json.decode(response.body) as List)
            .map((data) => Service.fromJson(data))
            .toList();
        
        // 1. Urutkan berdasarkan ID (1, 2, 3, 4) agar urutannya absolut
        fetchedServices.sort((a, b) => a.id.compareTo(b.id));

        setState(() {
          // 2. Ambil hanya ID 1 sampai 4, buang data sisa/nyasar di PostgreSQL
          services = fetchedServices.where((s) => s.id >= 1 && s.id <= 4).toList(); 
          isLoading = false;
          errorMessage = "";
        });
      } else {
        throw Exception('Gagal mengambil data');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = "Gagal terhubung ke Server. Cek Internet/IP.";
      });
    }
  }

  Future<void> createOrder(Service service, double weight, String address, String notes, int days, int totalPrice) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": widget.userId, 
          "service_id": service.id, 
          "weight": weight, 
          "address": address, 
          "notes": notes, 
          "days": days,
          "total_price": totalPrice 
        }),
      );
      
      if(mounted) Navigator.pop(context);

      if (response.statusCode == 201) {
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pesanan Berhasil Dibuat!")));
      } else {
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal membuat order")));
      }
    } catch (e) {
      if(mounted) Navigator.pop(context);
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Terjadi kesalahan jaringan")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF673AB7)));
    
    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 60, color: Colors.grey),
            const SizedBox(height: 16),
            Text(errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: fetchServices, child: const Text("Coba Lagi"))
          ],
        )
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 24, 20, 10),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF311B92), Color(0xFF673AB7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: const Color(0xFF673AB7).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Halo, ${widget.userName.split(' ')[0]}! 👋", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text("Pakaian kotor menumpuk? Biar kami yang urus dengan cepat dan rapi.", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14, height: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                  child: const Icon(Icons.dry_cleaning_outlined, size: 48, color: Colors.white),
                )
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Text("Pilihan Paket Layanan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF311B92))),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,          
                mainAxisExtent: 170,        
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
              ),
              itemCount: services.length,
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white, 
                    borderRadius: BorderRadius.circular(20), 
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))], 
                    border: Border.all(color: Colors.grey.shade100)
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [const Color(0xFF673AB7).withOpacity(0.8), const Color(0xFF03A9F4).withOpacity(0.8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
                        ),
                        child: const Center(child: Icon(Icons.checkroom_rounded, size: 50, color: Colors.white)),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(services[index].name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF311B92)), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 8),
                              Text("Rp ${services[index].price} / kg", style: const TextStyle(color: Color(0xFF03A9F4), fontWeight: FontWeight.bold, fontSize: 16)),
                              const Spacer(),
                              SizedBox(
                                width: double.infinity,
                                height: 40, 
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF673AB7), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
                                  onPressed: () => showOrderDialog(services[index]),
                                  child: const Text("Pilih", style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void showOrderDialog(Service service) {
    final weightController = TextEditingController();
    final addressController = TextEditingController();
    final notesController = TextEditingController();
    int selectedDays = 2;
    double currentWeight = 0.0; 

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          
          int extraFee = selectedDays == 1 ? 4000 : 0; 
          int currentPricePerKg = service.price + extraFee; 
          double totalPrice = currentWeight * currentPricePerKg;

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                const Icon(Icons.shopping_basket, color: Color(0xFF673AB7)),
                const SizedBox(width: 10),
                Expanded(child: Text("Order ${service.name}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  TextField(
                    controller: weightController, 
                    keyboardType: const TextInputType.numberWithOptions(decimal: true), 
                    decoration: const InputDecoration(labelText: "Perkiraan Berat (kg)", prefixIcon: Icon(Icons.scale)),
                    onChanged: (value) {
                      setDialogState(() {
                        currentWeight = double.tryParse(value.replaceAll(',', '.')) ?? 0.0;
                      });
                    },
                  ),
                  const SizedBox(height: 15),
                  TextField(controller: addressController, decoration: const InputDecoration(labelText: "Alamat Pengambilan", prefixIcon: Icon(Icons.location_on_outlined))),
                  const SizedBox(height: 15),
                  TextField(controller: notesController, decoration: const InputDecoration(labelText: "Catatan (Opsional)", prefixIcon: Icon(Icons.note_alt_outlined))),
                  const SizedBox(height: 20),
                  
                  const Text("Estimasi Selesai:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        RadioListTile<int>(
                          title: const Text("2 Hari (Reguler)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)), 
                          subtitle: Text("Rp ${service.price} / kg", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          value: 2, 
                          groupValue: selectedDays, 
                          activeColor: const Color(0xFF673AB7), 
                          onChanged: (int? value) => setDialogState(() => selectedDays = value!)
                        ),
                        const Divider(height: 1, thickness: 1),
                        RadioListTile<int>(
                          title: const Text("1 Hari (Kilat)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)), 
                          subtitle: Text("Rp ${service.price + 4000} / kg (+ Biaya)", style: const TextStyle(fontSize: 12, color: Colors.redAccent)),
                          value: 1, 
                          groupValue: selectedDays, 
                          activeColor: const Color(0xFF673AB7), 
                          onChanged: (int? value) => setDialogState(() => selectedDays = value!)
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF673AB7).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF673AB7).withOpacity(0.3))
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Total Estimasi Harga:", style: TextStyle(color: Colors.grey, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                          "Rp ${totalPrice.toInt()}", 
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF311B92))
                        ),
                      ],
                    ),
                  )

                ],
              ),
            ),
            actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF673AB7), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                onPressed: () {
                  final weightVal = double.tryParse(weightController.text.replaceAll(',', '.'));
                  if(weightVal == null || weightVal <= 0 || addressController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Isi Berat dan Alamat dengan benar!")));
                    return;
                  }
                  createOrder(service, weightVal, addressController.text, notesController.text, selectedDays, totalPrice.toInt());
                },
                child: const Text("Konfirmasi"),
              ),
            ],
          );
        }
      ),
    );
  }
}

// --- TAB 2: PESANAN SAYA ---
class OrdersScreen extends StatefulWidget {
  final int userId;
  const OrdersScreen({Key? key, required this.userId}) : super(key: key);
  @override
  _OrdersScreenState createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<Order> myOrders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/orders/${widget.userId}'));
      if (response.statusCode == 200) {
        setState(() {
          myOrders = (json.decode(response.body) as List).map((data) => Order.fromJson(data)).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void deleteOrder(int id) async {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Batalkan Pesanan?"),
        content: const Text("Apakah Anda yakin ingin membatalkan pesanan ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("Tidak")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(c); 
              try {
                final res = await http.delete(Uri.parse('$baseUrl/orders/$id'));
                if(res.statusCode == 200) {
                  fetchOrders(); 
                  if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pesanan dibatalkan")));
                }
              } catch (e) {}
            },
            child: const Text("Ya, Batalkan"),
          ),
        ],
      ),
    );
  }

  Color getStatusColor(String status) {
    switch(status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'proses': return const Color(0xFF03A9F4);
      case 'selesai': return Colors.green;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF673AB7)));
    
    if (myOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text("Belum ada pesanan aktif", style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        )
      );
    }

    return RefreshIndicator(
      onRefresh: fetchOrders,
      color: const Color(0xFF673AB7),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: myOrders.length,
        itemBuilder: (context, index) {
          final order = myOrders[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))], border: Border.all(color: Colors.grey.shade200)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(Icons.local_shipping, color: getStatusColor(order.status)),
                            const SizedBox(width: 8),
                            Expanded(child: Text("${order.serviceName} (${order.days} Hari)", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: getStatusColor(order.status).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(order.status, style: TextStyle(color: getStatusColor(order.status), fontWeight: FontWeight.bold, fontSize: 12)),
                      )
                    ],
                  ),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Berat Pakaian", style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text("${order.weight} kg", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Tagihan", style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text("Rp ${order.totalPrice}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF311B92))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(child: Text(order.address, style: const TextStyle(fontSize: 13, color: Colors.grey))),
                    ],
                  ),
                  if (order.notes.isNotEmpty && order.notes != '-') ...[
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.note_alt_outlined, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(child: Text(order.notes, style: const TextStyle(fontSize: 13, color: Colors.grey))),
                      ],
                    ),
                  ],
                  if (order.status.toLowerCase() == "pending") ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        icon: const Icon(Icons.cancel_outlined, size: 18),
                        label: const Text("Batalkan"),
                        style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                        onPressed: () => deleteOrder(order.id),
                      ),
                    )
                  ]
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- TAB 3: PROFILE ---
class ProfileScreen extends StatefulWidget {
  final String userName;
  final int userId;
  const ProfileScreen({Key? key, required this.userName, required this.userId}) : super(key: key);
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void logout() async {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Keluar"),
        content: const Text("Yakin ingin keluar dari akun?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if(mounted) {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (c) => const LoginScreen()), (route) => false);
              }
            },
            child: const Text("Ya, Keluar"),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 30, bottom: 40),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF311B92), Color(0xFF673AB7)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: CircleAvatar(radius: 50, backgroundImage: NetworkImage("https://ui-avatars.com/api/?name=${widget.userName}&background=03A9F4&color=fff&size=200")),
                ),
                const SizedBox(height: 16),
                Text(widget.userName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text("ID Pelanggan: SL-${widget.userId.toString().padLeft(4, '0')}", style: TextStyle(color: Colors.white.withOpacity(0.8))),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                _buildMenuTile(Icons.person_outline, "Edit Profil", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()))),
                _buildMenuTile(Icons.location_on_outlined, "Daftar Alamat", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddressListScreen()))),
                _buildMenuTile(Icons.notifications_none, "Notifikasi", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationScreen()))),
                _buildMenuTile(Icons.help_outline, "Pusat Bantuan", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpCenterScreen()))),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: const Text("Keluar Akun", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent, width: 2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    onPressed: logout,
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))]),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFF673AB7).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: const Color(0xFF673AB7)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}

// ============================================================================
// --- HALAMAN DUMMY ---
// ============================================================================

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profil", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF673AB7), iconTheme: const IconThemeData(color: Colors.white)),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.construction, size: 80, color: Colors.grey.shade400), const SizedBox(height: 16), const Text("Halaman Edit Profil", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const Text("Fitur ini sedang dalam pengembangan.", style: TextStyle(color: Colors.grey))])),
    );
  }
}

class AddressListScreen extends StatelessWidget {
  const AddressListScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Alamat", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF673AB7), iconTheme: const IconThemeData(color: Colors.white)),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.location_on, size: 80, color: Colors.grey.shade400), const SizedBox(height: 16), const Text("Daftar Alamat Anda", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const Text("Belum ada alamat tambahan yang disimpan.", style: TextStyle(color: Colors.grey))])),
      floatingActionButton: FloatingActionButton(backgroundColor: const Color(0xFF673AB7), foregroundColor: Colors.white, onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fitur tambah alamat segera hadir"))), child: const Icon(Icons.add)),
    );
  }
}

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifikasi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF673AB7), iconTheme: const IconThemeData(color: Colors.white)),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.notifications_off, size: 80, color: Colors.grey.shade400), const SizedBox(height: 16), const Text("Belum Ada Notifikasi", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const Text("Pemberitahuan promo dan pesanan akan muncul di sini.", style: TextStyle(color: Colors.grey))])),
    );
  }
}

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pusat Bantuan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF673AB7), iconTheme: const IconThemeData(color: Colors.white)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(leading: Icon(Icons.question_answer, color: Color(0xFF673AB7)), title: Text("Cara melakukan pesanan?"), subtitle: Text("Pilih menu Beranda, klik layanan yang diinginkan, dan isi form alamat.")),
          Divider(),
          ListTile(leading: Icon(Icons.payment, color: Color(0xFF673AB7)), title: Text("Metode pembayaran apa saja?"), subtitle: Text("Saat ini kami menerima pembayaran tunai saat kurir mengambil/mengantar pakaian.")),
          Divider(),
          ListTile(leading: Icon(Icons.support_agent, color: Color(0xFF673AB7)), title: Text("Hubungi Admin"), subtitle: Text("WhatsApp: 0812-3456-7890\nEmail: admin@smartlaundry.com")),
        ],
      ),
    );
  }
}