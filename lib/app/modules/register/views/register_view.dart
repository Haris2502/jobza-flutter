import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/register_controller.dart';
import '../../../routes/app_pages.dart';

class RegisterView extends GetView<RegisterController> {
  RegisterView({super.key});

  final RxBool isChecked = false.obs;
  final RxBool isPasswordHidden = true.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Diubah ke Slate Grey super soft agar mata tidak lelah
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                /// ================= HEADER =================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.work_rounded, color: Color(0xFF2D31FA), size: 24),
                        SizedBox(width: 8),
                        Text(
                          "Jobza",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Color(0xFF2D31FA),
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D31FA).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "Register",
                        style: TextStyle(
                          color: Color(0xFF2D31FA),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    )
                  ],
                ),

                const SizedBox(height: 35),

                /// ================= TITLE =================
                const Text(
                  "Create Account",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Join the community of ambitious professionals.",
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 14, height: 1.4),
                ),

                const SizedBox(height: 30),

                /// ================= CARD FORM =================
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withOpacity(0.04),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// FULL NAME INPUT BLOCK
                      _buildInputLabel("Full Name"),
                      _inputField(
                        controller.nameC,
                        "Muhammad Haris J",
                        Icons.person_outline_rounded,
                      ),

                      const SizedBox(height: 20),

                      /// EMAIL INPUT BLOCK
                      _buildInputLabel("Email Address"),
                      _inputField(
                        controller.emailC,
                        "name@gmail.com",
                        Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 20),

                      /// PASSWORD INPUT BLOCK
                      _buildInputLabel("Password"),
                      Obx(() => TextField(
                            controller: controller.passC,
                            obscureText: isPasswordHidden.value,
                            style: const TextStyle(fontSize: 15, color: Color(0xFF1E293B)),
                            decoration: InputDecoration(
                              hintText: "Min. 8 characters",
                              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                              prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF64748B), size: 20),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  isPasswordHidden.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: const Color(0xFF64748B),
                                  size: 20,
                                ),
                                onPressed: () => isPasswordHidden.toggle(),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              contentPadding: const EdgeInsets.symmetric(vertical: 16),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Color(0xFF2D31FA), width: 1.5),
                              ),
                            ),
                          )),

                      const SizedBox(height: 20),

                      /// TERMS & CONDITIONS CHECKBOX
                      GestureDetector(
                        onTap: () => isChecked.toggle(), // UX UPGRADE: Ketuk teks juga bisa mencentang
                        child: Obx(() => Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: isChecked.value,
                                    activeColor: const Color(0xFF2D31FA),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                                    onChanged: (val) => isChecked.value = val ?? false,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: RichText(
                                    text: const TextSpan(
                                      style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4),
                                      children: [
                                        TextSpan(text: "I agree to the "),
                                        TextSpan(
                                          text: "Terms of Service",
                                          style: TextStyle(color: Color(0xFF2D31FA), fontWeight: FontWeight.w600),
                                        ),
                                        TextSpan(text: " and "),
                                        TextSpan(
                                          text: "Privacy Policy",
                                          style: TextStyle(color: Color(0xFF2D31FA), fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              ],
                            )),
                      ),

                      const SizedBox(height: 24),

                      /// SIGN UP BUTTON
                      Obx(() {
                        final bool isDisabled = !isChecked.value || controller.isLoading.value;
                        return SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            child: ElevatedButton(
                              onPressed: isDisabled ? null : () => controller.register(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2D31FA),
                                disabledBackgroundColor: const Color(0xFF2D31FA).withOpacity(0.3),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                elevation: isDisabled ? 0 : 4,
                                shadowColor: const Color(0xFF2D31FA).withOpacity(0.3),
                              ),
                              child: controller.isLoading.value
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                    )
                                  : const Text(
                                      "Create Account",
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                /// ================= LOGIN LINK =================
                Center(
                  child: GestureDetector(
                    onTap: () => Get.toNamed(Routes.LOGIN),
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        children: [
                          TextSpan(text: "Already have an account? "),
                          TextSpan(
                            text: "Login",
                            style: TextStyle(
                              color: Color(0xFF2D31FA),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ================= REUSABLE LABEL WIDGET =================
  Widget _buildInputLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: Color(0xFF475569), // Warna slate tua agar kontras label lebih tegas
        ),
      ),
    );
  }

  /// ================= REUSABLE INPUT WIDGET =================
  Widget _inputField(TextEditingController controller, String hint, IconData icon, {TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 15, color: Color(0xFF1E293B)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        prefixIcon: Icon(icon, color: const Color(0xFF64748B), size: 20),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2D31FA), width: 1.5),
        ),
      ),
    );
  }
}