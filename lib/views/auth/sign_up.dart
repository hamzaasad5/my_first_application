import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart' as my_app_auth_provider;
import '../../utils/app_colors.dart';
import '../../widgets/custom_app_button.dart';
import '../../widgets/custom_text_feild.dart';
import '../../widgets/snack_bar.dart';
import '../home_screen.dart';
import 'login.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  // Basic fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Role & specialization
  String selectedRole = "Doctor"; // Default role
  String? selectedSpecialization;

  // Specializations list (edit/add as needed)
  final List<String> doctorSpecializations = [
    "General Physician",
    "Cardiologist",
    "Neurologist",
    "Dermatologist",
    "Orthopedic",
    "Pediatrician",
    "Geriatrician",
    "Psychiatrist",
    "ENT",
    "Pulmonologist",
  ];

  bool isLoading = false;
  File? _selectedImage;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile =
    await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void signupUser() async {
    if (!_formKey.currentState!.validate()) return;

    // If doctor, specialization must be chosen. (Validator also checks, but double-checking here.)
    if (selectedRole == "Doctor" && (selectedSpecialization == null || selectedSpecialization!.isEmpty)) {
      showSnackBar(context, "Please select doctor's specialization");
      return;
    }

    if (_selectedImage == null) {
      showSnackBar(context, "Please select a profile image");
      return;
    }

    setState(() {
      isLoading = true;
    });

    final authProvider =
    Provider.of<my_app_auth_provider.MyAuthProvider>(context, listen: false);

    // Try to send specialization as an extra param (ensure your provider supports it).
    String res = await authProvider.signupUser(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      imageFile: _selectedImage!,
      role: selectedRole,
      specialization: selectedRole == "Doctor" ? selectedSpecialization : null,
    );

    setState(() {
      isLoading = false;
    });

    if (res == "success") {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      showSnackBar(context, res);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Larger paddings and simple colors make it more accessible for elderly users
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Account"),
        centerTitle: true,
        backgroundColor: AppColors.appBlack,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 6),
              Image.network(
                "https://i.postimg.cc/nz0YBQcH/Logo-light.png",
                height: 80,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 18),
              Text(
                "Sign Up",
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall!
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 18),

              // Profile image picker
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: Colors.grey[300],
                  backgroundImage:
                  _selectedImage != null ? FileImage(_selectedImage!) : null,
                  child: _selectedImage == null
                      ? const Icon(Icons.camera_alt, size: 42, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Tap to select profile picture",
                style: TextStyle(color: Colors.grey[700], fontSize: 14),
              ),
              const SizedBox(height: 18),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomTextField(
                      hintText: "Full Name",
                      controller: nameController,
                      prefixIcon: Icons.person,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Name is required';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.name,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      hintText: "Email Address",
                      controller: emailController,
                      prefixIcon: Icons.email,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Email is required';
                        } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                            .hasMatch(value)) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      hintText: "Password",
                      controller: passwordController,
                      prefixIcon: Icons.lock,
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password is required';
                        } else if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.visiblePassword,
                    ),
                    const SizedBox(height: 14),

                    // Role Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedRole,
                      decoration: const InputDecoration(
                        labelText: "Select Role",
                        border: OutlineInputBorder(),
                      ),
                      items: ["Doctor", "Helper", "Patient"]
                          .map((role) => DropdownMenuItem(
                        value: role,
                        child: Text(role),
                      ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedRole = value ?? "Patient";
                          // reset specialization if role changes
                          if (selectedRole != "Doctor") selectedSpecialization = null;
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    // Specialization dropdown — visible only for Doctors
                    if (selectedRole == "Doctor") ...[
                      DropdownButtonFormField<String>(
                        value: selectedSpecialization,
                        decoration: const InputDecoration(
                          labelText: "Select Specialization",
                          border: OutlineInputBorder(),
                        ),
                        items: doctorSpecializations
                            .map((spec) => DropdownMenuItem(
                          value: spec,
                          child: Text(spec),
                        ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedSpecialization = value;
                          });
                        },
                        validator: (value) {
                          if (selectedRole == "Doctor" && (value == null || value.isEmpty)) {
                            return "Please select a specialization";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                    ],

                  ],
                ),
              ),
              const SizedBox(height: 16),

              CustomAppButton(
                text: "Sign Up",
                onTap: signupUser,
                isLoading: isLoading,
                backgroundColor: AppColors.appBlack,
              ),

              const SizedBox(height: 18),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
                child: const Text.rich(
                  TextSpan(
                    text: "Already have an account? ",
                    children: [
                      TextSpan(
                        text: "Log in",
                        style: TextStyle(color: Color(0xFF00BF6D)),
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
