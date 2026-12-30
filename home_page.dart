import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController vehicleController = TextEditingController();
  final TextEditingController parkingController = TextEditingController();
  final TextEditingController daysController = TextEditingController();

  String? selectedBookingId;
  bool isLoading = false;

  final double pricePerDay = 2.0;

  User? get user => FirebaseAuth.instance.currentUser;

  CollectionReference<Map<String, dynamic>> get bookings =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('bookings');

  double get totalCost {
    final days = int.tryParse(daysController.text) ?? 0;
    return days * pricePerDay;
  }

  Future<void> saveBooking() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final days = int.parse(daysController.text);
      final cost = days * pricePerDay;

      if (selectedBookingId == null) {
        final doc = bookings.doc();

        final bookingNumber =
            'OM-${doc.id.substring(0, 6).toUpperCase()}';

        await doc.set({
          'bookingNumber': bookingNumber,
          'vehicleNumber': vehicleController.text.trim(),
          'parkingSlot': parkingController.text.trim(),
          'days': days,
          'cost': cost,
          'createdAt': FieldValue.serverTimestamp(),
        });

        showMessage('Booking added successfully. Number: $bookingNumber');
      } else {
        await bookings.doc(selectedBookingId).update({
          'vehicleNumber': vehicleController.text.trim(),
          'parkingSlot': parkingController.text.trim(),
          'days': days,
          'cost': cost,
        });

        showMessage('Booking updated successfully.');
      }

      resetFields();
    } catch (e) {
      showMessage('Error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void editBooking(
      String id, Map<String, dynamic> booking) {
    setState(() {
      selectedBookingId = id;
      vehicleController.text = booking['vehicleNumber'] ?? '';
      parkingController.text = booking['parkingSlot'] ?? '';
      daysController.text = booking['days'].toString();
    });
  }

  Future<void> deleteBooking(String id) async {
    try {
      await bookings.doc(id).delete();

      if (selectedBookingId == id) {
        resetFields();
      }

      showMessage('Booking deleted successfully.');
    } catch (e) {
      showMessage('Error deleting booking: $e');
    }
  }

  void resetFields() {
    vehicleController.clear();
    parkingController.clear();
    daysController.clear();

    setState(() {
      selectedBookingId = null;
    });
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    vehicleController.dispose();
    parkingController.dispose();
    daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OmanParking'),
        backgroundColor: const Color(0xFF102A43),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.local_parking,
              size: 65,
              color: Color(0xFF2CB67D),
            ),
            const SizedBox(height: 10),
            const Text(
              'Parking Booking System',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF102A43),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Welcome ${user?.displayName ?? user?.email ?? 'User'}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),

            // Booking form
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        selectedBookingId == null
                            ? 'Add New Booking'
                            : 'Update Booking',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),

                      TextFormField(
                        controller: vehicleController,
                        decoration: const InputDecoration(
                          labelText: 'Vehicle Number',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.directions_car),
                        ),
                        validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter vehicle number'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: parkingController,
                        decoration: const InputDecoration(
                          labelText: 'Parking Slot',
                          hintText: 'Example: A01',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.local_parking),
                        ),
                        validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter parking slot'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: daysController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Number of Days',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          final days = int.tryParse(value ?? '');
                          if (days == null || days <= 0) {
                            return 'Enter a valid number of days';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5EE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Total Cost: OMR ${totalCost.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF167A4A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      ElevatedButton.icon(
                        onPressed: isLoading ? null : saveBooking,
                        icon: Icon(
                          selectedBookingId == null
                              ? Icons.add
                              : Icons.update,
                        ),
                        label: Text(
                          selectedBookingId == null
                              ? 'ADD BOOKING'
                              : 'UPDATE BOOKING',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2CB67D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: resetFields,
                        icon: const Icon(Icons.refresh),
                        label: const Text('RESET'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Booking report
            const Text(
              'Booking Report',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF102A43),
              ),
            ),
            const SizedBox(height: 10),

            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: bookings
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final documents = snapshot.data?.docs ?? [];

                if (documents.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No bookings found. Add your first booking.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final totalBookings = documents.length;
                final totalRevenue = documents.fold<double>(
                  0,
                      (sum, doc) =>
                  sum + ((doc.data()['cost'] ?? 0) as num).toDouble(),
                );

                return Column(
                  children: [
                    Card(
                      color: const Color(0xFFE8F5EE),
                      child: ListTile(
                        leading: const Icon(
                          Icons.receipt_long,
                          color: Color(0xFF167A4A),
                        ),
                        title: Text('Total Bookings: $totalBookings'),
                        subtitle: Text(
                          'Total Cost: OMR ${totalRevenue.toStringAsFixed(2)}',
                        ),
                      ),
                    ),
                    ...documents.map((doc) {
                      final booking = doc.data();

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Booking No: ${booking['bookingNumber'] ?? doc.id}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF102A43),
                                ),
                              ),
                              const Divider(),
                              Text(
                                'Vehicle: ${booking['vehicleNumber'] ?? ''}',
                              ),
                              Text(
                                'Parking Slot: ${booking['parkingSlot'] ?? ''}',
                              ),
                              Text('Days: ${booking['days'] ?? 0}'),
                              Text(
                                'Cost: OMR ${((booking['cost'] ?? 0) as num).toStringAsFixed(2)}',
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    tooltip: 'Edit',
                                    onPressed: () =>
                                        editBooking(doc.id, booking),
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete',
                                    onPressed: () =>
                                        deleteBooking(doc.id),
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),

            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout),
              label: const Text('LOGOUT'),
            ),
          ],
        ),
      ),
    );
  }
}