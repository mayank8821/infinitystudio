import 'dart:convert';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Client {
  final String id;
  final String name;
  final String mobile;
  final String serviceType;
  final String comments;
  final DateTime date;
  final double amountPaid;
  final double amountRemaining;
  final String status; // Pending, Paid, Unpaid, Closed
  final DateTime? recordingDate;

  Client({
    required this.id,
    required this.name,
    required this.mobile,
    required this.serviceType,
    required this.comments,
    required this.date,
    this.amountPaid = 0.0,
    this.amountRemaining = 0.0,
    this.status = "Pending",
    this.recordingDate,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'mobile': mobile,
    'serviceType': serviceType,
    'comments': comments,
    'date': date.toIso8601String(),
    'amountPaid': amountPaid,
    'amountRemaining': amountRemaining,
    'status': status,
    'recordingDate': recordingDate?.toIso8601String(),
  };

  factory Client.fromJson(Map<String, dynamic> json) => Client(
    id: json['id'],
    name: json['name'],
    mobile: json['mobile'],
    serviceType: json['serviceType'],
    comments: json['comments'],
    date: DateTime.parse(json['date']),
    amountPaid: (json['amountPaid'] as num).toDouble(),
    amountRemaining: (json['amountRemaining'] as num).toDouble(),
    status: json['status'] ?? "Pending",
    recordingDate: json['recordingDate'] != null ? DateTime.parse(json['recordingDate']) : null,
  );
}

class DataService extends ChangeNotifier {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  final List<Client> _clients = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription? _clientsSubscription;

  CollectionReference get _userCollection {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");
    return _firestore.collection('users').doc(user.uid).collection('clients');
  }

  // Initialize data
  Future<void> init() async {
    // Check if user is logged in
    final user = _auth.currentUser;
    if (user != null) {
      _migrateLocalToCloud(); // Attempt migration on start if logged in
      _listenToClients();
    }
    
    // Auth relative listener
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _migrateLocalToCloud();
        _listenToClients();
      } else {
        _clients.clear();
        notifyListeners();
      }
    });
  }

  void _listenToClients() {
    _clientsSubscription?.cancel();
    _clientsSubscription = _userCollection.snapshots().listen((snapshot) {
      _clients.clear();
      for (var doc in snapshot.docs) {
        _clients.add(Client.fromJson(doc.data() as Map<String, dynamic>));
      }
      _clients.sort((a, b) => b.date.compareTo(a.date)); // Keep latest on top
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _clientsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _migrateLocalToCloud() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('infinity_clients_data');
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      final localClients = decoded.map((e) => Client.fromJson(e)).toList();
      
      if (localClients.isNotEmpty) {
        debugPrint("Migrating ${localClients.length} clients to cloud...");
        for (var client in localClients) {
          await addClient(client);
        }
        // Clear local after successful migration
        await prefs.remove('infinity_clients_data');
        debugPrint("Migration complete.");
      }
    }
  }

  Future<void> addClient(Client client) async {
    await _userCollection.doc(client.id).set(client.toJson());
  }

  Future<void> updateClient(Client updatedClient) async {
    await _userCollection.doc(updatedClient.id).update(updatedClient.toJson());
  }

  Future<void> deleteClient(String clientId) async {
    await _userCollection.doc(clientId).delete();
  }

  List<Client> getClientsForDate(DateTime date) {
    return _clients.where((c) => 
      c.date.year == date.year && 
      c.date.month == date.month && 
      c.date.day == date.day
    ).toList();
  }

  int getCountForMonth(int year, int month) {
    return _clients.where((c) => c.date.year == year && c.date.month == month).length;
  }

  double getTotalRevenueForMonth(int year, int month) {
    return _clients
        .where((c) => c.date.year == year && c.date.month == month)
        .fold(0.0, (sum, item) => sum + item.amountPaid);
  }

  List<Client> getClientsForMonth(int year, int month) {
    return _clients.where((c) => c.date.year == year && c.date.month == month).toList();
  }
  
  int getTotalClients() {
    return _clients.length;
  }

  List<Client> getAllClients() {
    return List.from(_clients);
  }

  int getCountForDay(int year, int month, int day) {
    return _clients.where((c) => 
      c.date.year == year && 
      c.date.month == month && 
      c.date.day == day
    ).length;
  }

  List<Client> getRecordingsForMonth(int year, int month) {
    return _clients.where((c) => 
      c.recordingDate != null && 
      c.recordingDate!.year == year && 
      c.recordingDate!.month == month
    ).toList();
  }

  List<Client> getPendingClientsForMonth(int year, int month) {
    return _clients.where((c) => 
      c.date.year == year && 
      c.date.month == month && 
      c.status == "Pending"
    ).toList();
  }

  double getTotalDuesForMonth(int year, int month) {
    return _clients
        .where((c) => c.date.year == year && c.date.month == month)
        .fold(0.0, (sum, item) => sum + item.amountRemaining);
  }

  List<Client> searchClients(String query) {
    if (query.isEmpty) return [];
    final lowerQuery = query.toLowerCase();
    return _clients.where((c) {
      return c.name.toLowerCase().contains(lowerQuery) || 
             c.mobile.contains(query);
    }).toList();
  }
}
