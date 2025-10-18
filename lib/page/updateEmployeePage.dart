import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/modelEmployee.dart';

class UpdateEmployeePage extends StatefulWidget {
  final Datum employee;
  const UpdateEmployeePage({super.key, required this.employee});

  @override
  State<UpdateEmployeePage> createState() => _UpdateEmployeePageState();
}

class _UpdateEmployeePageState extends State<UpdateEmployeePage> {
  late TextEditingController nameController;
  late TextEditingController positionController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController addressController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.employee.name);
    positionController =
        TextEditingController(text: widget.employee.position);
    phoneController = TextEditingController(text: widget.employee.phone);
    emailController = TextEditingController(text: widget.employee.email);
    addressController = TextEditingController(text: widget.employee.address);
  }

  Future<void> updateEmployee() async {
    if (nameController.text.isEmpty ||
        positionController.text.isEmpty ||
        phoneController.text.isEmpty ||
        emailController.text.isEmpty ||
        addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi!")),
      );
      return;
    }

    setState(() => isLoading = true);
    const url = 'http://192.168.110.41:8085/updateEmployees.php';

    try {
      final response = await http.post(Uri.parse(url),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            'id': widget.employee.id,
            'name': nameController.text.trim(),
            'position': positionController.text.trim(),
            'phone': phoneController.text.trim(),
            'email': emailController.text.trim(),
            'address': addressController.text.trim(),
          }));

      final data = json.decode(response.body);
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(data['message'] ?? 'Gagal')));

      if (data['isSuccess'] == true) {
        Navigator.pop(context, true); // Kirim true ke ListEmployeePage
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),
      appBar: AppBar(
        title: const Text("Edit Pegawai"),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                buildTextField(label: "Nama", controller: nameController),
                buildTextField(
                    label: "Jabatan", controller: positionController),
                buildTextField(label: "Telepon", controller: phoneController),
                buildTextField(label: "Email", controller: emailController),
                buildTextField(label: "Alamat", controller: addressController),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updateEmployee,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Perbarui"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
