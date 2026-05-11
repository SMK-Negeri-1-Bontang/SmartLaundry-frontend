class Service {
  final int id;
  final String name;
  final int price;
  
  Service({required this.id, required this.name, required this.price});
  
  factory Service.fromJson(Map<String, dynamic> json) {
    // Fungsi bantuan untuk membaca angka harga (mencegah error jika dikirim sebagai string)
    int parsedPrice = 0;
    if (json['price'] != null) {
      if (json['price'] is num) {
        parsedPrice = (json['price'] as num).toInt();
      } else if (json['price'] is String) {
        parsedPrice = int.tryParse(json['price']) ?? 0;
      }
    }

    return Service(
      id: json['id'] as int, 
      name: json['name'] as String? ?? 'Layanan', 
      price: parsedPrice,
    );
  }
}

class Order {
  final int id;
  final String serviceName;
  final String status;
  final int totalPrice;
  final String address;
  final String notes;
  final int days;
  final double weight; 
  
  Order({
    required this.id, 
    required this.serviceName, 
    required this.status, 
    required this.totalPrice,
    required this.address,
    required this.notes,
    required this.days,
    required this.weight,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    // 1. Fungsi bantuan untuk membaca Total Harga secara aman
    int parsedTotalPrice = 0;
    if (json['total_price'] != null) {
      if (json['total_price'] is num) {
        parsedTotalPrice = (json['total_price'] as num).toInt();
      } else if (json['total_price'] is String) {
        parsedTotalPrice = int.tryParse(json['total_price']) ?? 0;
      }
    }

    // 2. Fungsi bantuan untuk membaca Berat secara aman
    double parsedWeight = 0.0;
    if (json['weight'] != null) {
      if (json['weight'] is num) {
        parsedWeight = (json['weight'] as num).toDouble();
      } else if (json['weight'] is String) {
        parsedWeight = double.tryParse(json['weight']) ?? 0.0;
      }
    }

    return Order(
      id: json['id'] as int,
      serviceName: json['service_name'] as String? ?? 'Layanan',
      status: json['status'] as String? ?? 'Unknown',
      address: json['address'] as String? ?? '-',
      notes: json['notes'] as String? ?? '-',
      days: json['days'] as int? ?? 0,
      totalPrice: parsedTotalPrice, // Menggunakan variabel yang sudah aman
      weight: parsedWeight,         // Menggunakan variabel yang sudah aman
    );
  }
}