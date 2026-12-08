import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:credit_debit/core/theme/app_colors.dart';
import 'package:credit_debit/core/widgets/app_logo.dart';
import 'package:credit_debit/core/widgets/app_text.dart';
import 'package:credit_debit/routes/route_helper.dart';
import 'package:credit_debit/core/widgets/app_input_field.dart';
import 'package:credit_debit/core/widgets/app_button.dart';
import 'package:credit_debit/core/widgets/clean_auth_background.dart';
import 'package:credit_debit/core/utils/app_validators.dart';
import 'package:credit_debit/core/constants/app_text_constants.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  // Use getter to ensure we always get the current controller instance
  AuthController get _authController => Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();

  late AnimationController _animationController;

  // Staggered animations for different elements
  late Animation<double> _logoFadeAnimation;
  late Animation<Offset> _logoSlideAnimation;

  late Animation<double> _titleFadeAnimation;
  late Animation<Offset> _titleSlideAnimation;

  late Animation<double> _subtitleFadeAnimation;
  late Animation<Offset> _subtitleSlideAnimation;

  late Animation<double> _cardFadeAnimation;
  late Animation<Offset> _cardSlideAnimation;

  late Animation<double> _signupFadeAnimation;
  late Animation<Offset> _signupSlideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Staggered timing intervals
    _logoFadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _logoSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOutBack),
    ));

    _titleFadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.1, 0.5, curve: Curves.easeOut),
    );
    _titleSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.1, 0.5, curve: Curves.easeOutBack),
    ));

    _subtitleFadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
    );
    _subtitleSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 0.6, curve: Curves.easeOutBack),
    ));

    _cardFadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.3, 0.8, curve: Curves.easeOut),
    );
    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.3, 0.8, curve: Curves.easeOutBack),
    ));

    _signupFadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
    );
    _signupSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.6, 1.0, curve: Curves.easeOutBack),
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Gradient Background with animated circles
          Container(
            width: size.width,
            height: size.height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryColor.withValues(alpha: 0.1),
                  AppColors.white,
                  AppColors.primaryColor.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: Stack(
              children: [
                // Animated Circle 1 - Top Right
                Positioned(
                  top: -100,
                  right: -100,
                  child: FadeTransition(
                    opacity: _logoFadeAnimation,
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primaryColor.withValues(alpha: 0.15),
                            AppColors.primaryColor.withValues(alpha: 0.05),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Animated Circle 2 - Middle Left
                Positioned(
                  top: size.height * 0.3,
                  left: -80,
                  child: FadeTransition(
                    opacity: _titleFadeAnimation,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primaryColor.withValues(alpha: 0.12),
                            AppColors.primaryColor.withValues(alpha: 0.04),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Animated Circle 3 - Bottom Right
                Positioned(
                  bottom: -50,
                  right: -50,
                  child: FadeTransition(
                    opacity: _subtitleFadeAnimation,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primaryColor.withValues(alpha: 0.1),
                            AppColors.primaryColor.withValues(alpha: 0.03),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main Content
          SafeArea(
            bottom: false,
            child: Builder(
              builder: (context) {
                final bottomInset = MediaQuery.of(context).padding.bottom;
                final Widget formSheet = FadeTransition(
                  opacity: _cardFadeAnimation,
                  child: SlideTransition(
                    position: _cardSlideAnimation,
                    child: Container(
                      width: size.width,
                      constraints: keyboardHeight == 0
                          ? BoxConstraints(maxHeight: size.height * 0.72)
                          : null,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(36),
                          topRight: Radius.circular(36),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withValues(alpha: 0.1),
                            blurRadius: 30,
                            offset: const Offset(0, -10),
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(
                          bottom: keyboardHeight > 0 ? keyboardHeight : bottomInset,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(26, 16, 26, 18),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                  // Decorative handle
                                  Center(
                                    child: Container(
                                      width: 50,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: AppColors.textColorHint.withValues(alpha: 0.3),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Email field
                                  AppInputField(
                                    label: AppTextConstants.emailAddress.tr,
                                    controller: _authController.emailController,
                                    hint: AppTextConstants.enterYourEmail.tr,
                                    icon: Iconsax.sms,
                                    isRequired: true,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: AppValidators.validateEmail,
                                  ),

                                  const SizedBox(height: 14),

                                  // Optional Referral Code field
                                  ValueListenableBuilder<TextEditingValue>(
                                    valueListenable: _authController.referralCodeController,
                                    builder: (context, textVal, _) {
                                      return Obx(() {
                                        final isChecking = _authController.isCheckingReferral.value;
                                        final verified = _authController.verifiedReferral.value;
                                        final hasText = textVal.text.trim().isNotEmpty;

                                        Widget? suffix;
                                        if (isChecking) {
                                          suffix = const Padding(
                                            padding: EdgeInsets.all(14),
                                            child: SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppColors.primaryColor,
                                              ),
                                            ),
                                          );
                                        } else if (hasText) {
                                          suffix = Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (verified == null)
                                                TextButton(
                                                  onPressed: () => _authController.checkReferralCode(),
                                                  style: TextButton.styleFrom(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                                    minimumSize: const Size(0, 32),
                                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                  ),
                                                  child: const Text(
                                                    'Verify',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w700,
                                                      color: AppColors.primaryColor,
                                                    ),
                                                  ),
                                                )
                                              else
                                                const Padding(
                                                  padding: EdgeInsets.only(right: 2),
                                                  child: Icon(
                                                    Icons.check_circle_rounded,
                                                    color: Color(0xFF10B981),
                                                    size: 18,
                                                  ),
                                                ),
                                              IconButton(
                                                onPressed: _authController.clearReferralCode,
                                                icon: const Icon(
                                                  Icons.close_rounded,
                                                  size: 17,
                                                  color: AppColors.textColorHint,
                                                ),
                                                padding: const EdgeInsets.all(6),
                                                constraints: const BoxConstraints(),
                                              ),
                                              const SizedBox(width: 4),
                                            ],
                                          );
                                        }

                                        return AppInputField(
                                          label: 'Referral Code (Optional)',
                                          controller: _authController.referralCodeController,
                                          hint: 'e.g. TRANS8782',
                                          icon: Iconsax.ticket_discount,
                                          isRequired: false,
                                          textCapitalization: TextCapitalization.characters,
                                          onChanged: _authController.onReferralCodeChanged,
                                          suffixIcon: suffix,
                                        );
                                      });
                                    },
                                  ),

                                  // Referral lookup result card / error
                                  Obx(() {
                                    final verified = _authController.verifiedReferral.value;
                                    final error = _authController.referralError.value;

                                    if (verified != null) {
                                      final name = verified['name']?.toString() ?? 'Partner';
                                      final code = verified['referral_code']?.toString() ?? '';
                                      final id = verified['id']?.toString() ?? '';
                                      final initial = name.isNotEmpty ? name[0].toUpperCase() : 'R';

                                      return Container(
                                        margin: const EdgeInsets.only(top: 10),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFECFDF5),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: const Color(0xFFA7F3D0)),
                                        ),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 17,
                                              backgroundColor: const Color(0xFF059669),
                                              child: Text(
                                                initial,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Referred by $name',
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w700,
                                                      color: Color(0xFF065F46),
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    'Code: $code${id.isNotEmpty ? ' • ID: #$id' : ''}',
                                                    style: const TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight: FontWeight.w500,
                                                      color: Color(0xFF047857),
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF059669),
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: const Text(
                                                'Verified',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }

                                    if (error != null && error.isNotEmpty) {
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6, left: 4),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.info_outline_rounded,
                                              size: 14,
                                              color: Color(0xFFDC2626),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                error,
                                                style: const TextStyle(
                                                  fontSize: 11.5,
                                                  color: Color(0xFFDC2626),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }

                                    return const SizedBox.shrink();
                                  }),

                                  const SizedBox(height: 18),

                                  // Sign in button
                                  Obx(() => AppButton(
                                    text: AppTextConstants.signIn.tr,
                                    isLoading: _authController.isLoading.value,
                                    fontWeight: FontWeight.bold,
                                    onPressed: () {
                                      // Validate form
                                      if (_formKey.currentState?.validate() ?? false) {
                                        // Call login API
                                        _authController.login();
                                      }
                                    },
                                  )),

                                  const SizedBox(height: 12),

                                  // Divider with text
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Divider(
                                          color: AppColors.textColorHint.withValues(alpha: 0.3),
                                          thickness: 1,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        child: AppText(
                                          AppTextConstants.or.tr,
                                          style: AppTextStyle.body,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textColorHint.withValues(alpha: 0.6),
                                        ),
                                      ),
                                      Expanded(
                                        child: Divider(
                                          color: AppColors.textColorHint.withValues(alpha: 0.3),
                                          thickness: 1,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  // Sign up link
                                  FadeTransition(
                                    opacity: _signupFadeAnimation,
                                    child: SlideTransition(
                                      position: _signupSlideAnimation,
                                      child: GestureDetector(
                                        onTap: () => Get.toNamed(RouteHelper.getSignupRoute()),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          child: Center(
                                            child: RichText(
                                              text: TextSpan(
                                                text: "${AppTextConstants.dontHaveAccount.tr}  ",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.textColorSecondary.withValues(alpha: 0.8),
                                                  fontFamily: 'Poppins',
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: AppTextConstants.signup.tr,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w800,
                                                      color: AppColors.primaryColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );

                return Column(
                  children: [
                    if (keyboardHeight == 0)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FadeTransition(
                                opacity: _logoFadeAnimation,
                                child: SlideTransition(
                                  position: _logoSlideAnimation,
                                  child: Container(
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryColor
                                              .withValues(alpha: 0.2),
                                          blurRadius: 36,
                                          offset: const Offset(0, 12),
                                          spreadRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: const AppLogo(size: 56),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              FadeTransition(
                                opacity: _titleFadeAnimation,
                                child: SlideTransition(
                                  position: _titleSlideAnimation,
                                  child: AppText(
                                    AppTextConstants.welcomeBack.tr,
                                    style: AppTextStyle.heading,
                                    align: TextAlign.center,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textColorPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              FadeTransition(
                                opacity: _subtitleFadeAnimation,
                                child: SlideTransition(
                                  position: _subtitleSlideAnimation,
                                  child: AppText(
                                    AppTextConstants.signInToContinue.tr,
                                    style: AppTextStyle.body,
                                    align: TextAlign.center,
                                    color: AppColors.textColorSecondary
                                        .withValues(alpha: 0.7),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 12),
                    if (keyboardHeight > 0)
                      Expanded(child: formSheet)
                    else
                      formSheet,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
