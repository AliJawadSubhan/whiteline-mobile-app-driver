import 'package:customerapp/bottomsheets/vehicle_bottom_sheet.dart';
import 'package:customerapp/core/providers/dashboard_provider.dart';
import 'package:customerapp/core/providers/profile_provider.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/driver/profile_models.dart';
import 'package:customerapp/screens/profile/delete_account_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/widgets/appbar_back_button.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _nationalIdController;
  late TextEditingController _licenseController;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _nationalIdController = TextEditingController();
    _licenseController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _nationalIdController.dispose();
    _licenseController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    await profileProvider.loadProfile();

    if (!mounted) return;

    final profile = profileProvider.profile;
    if (profile != null) {
      final names = profile.fullName.split(' ');
      setState(() {
        _firstNameController.text = names.isNotEmpty ? names[0] : '';
        _lastNameController.text = names.length > 1
            ? names.sublist(1).join(' ')
            : '';
        _phoneController.text = profile.mobile.replaceAll('+966', '');
        _emailController.text = profile.email ?? '';
        _nationalIdController.text = profile.nationalIdNumber ?? '';
        _licenseController.text = profile.licenseNumber ?? '';
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('error_enter_first_last_name'.tr()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (!RegExp(r'^[a-zA-Z]+$').hasMatch(firstName) ||
        !RegExp(r'^[a-zA-Z]+$').hasMatch(lastName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('error_name_letters_only'.tr()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('error_invalid_email'.tr()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final fullName = '$firstName $lastName';

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );

    final success = await profileProvider.updateProfile(
      fullName: fullName,
      email: email.isNotEmpty ? email : null,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      PrefsManager().saveString(PrefsManager.userNameKey, fullName);
      PrefsManager().saveString(PrefsManager.userEmailKey, email);
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('profile_updated_success'.tr()),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            profileProvider.errorMessage ?? 'error_failed_update_profile'.tr(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<DashboardProvider, ProfileProvider>(
      builder: (context, dashboardProvider, profileProvider, child) {
        if (_isLoading || profileProvider.isLoading) {
          return Scaffold(
            backgroundColor: AppTheme.background,
            appBar: AppBar(
              leading: const AppbarBackButton(),
              title: Text('profile'.tr()),
              actions: const [NotificationButton()],
              centerTitle: true,
              backgroundColor: AppTheme.background,
              elevation: 0,
              scrolledUnderElevation: 0,
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final isOnline = dashboardProvider.isOnline;
        final profile = profileProvider.profile;
        final isMarketplace = profile?.isMarketplace ?? false;
        final driverCode = profile?.driverCode ?? 'WLD-000';

        return GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Scaffold(
            backgroundColor: AppTheme.background,
            appBar: AppBar(
              leading: const AppbarBackButton(),
              title: Text('profile'.tr()),
              actions: const [NotificationButton()],
              centerTitle: true,
              backgroundColor: AppTheme.background,
              elevation: 0,
              scrolledUnderElevation: 0,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildProfileAvatar(isOnline, profile?.profilePhotoUrl),
                    const SizedBox(height: 14),
                    _buildProfileForm(driverCode, isMarketplace),
                    const SizedBox(height: 14),
                    if (profile?.currentVehicle != null) ...[
                      _buildCurrentVehicleSection(),
                      const SizedBox(height: 10),
                      _buildCurrentVehicleCard(profile!.currentVehicle!),
                      const SizedBox(height: 16),
                    ],
                    if (isMarketplace)
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: AppButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          text: _isSaving ? 'saving'.tr() : 'save_changes'.tr(),
                          isLoading: _isSaving,
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileAvatar(bool isOnline, String? photoUrl) {
    return Center(
      child: Stack(
        alignment: AlignmentDirectional.bottomEnd,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isOnline
                    ? AppTheme.primary
                    : AppTheme.red.withOpacity(0.6),
                width: 3,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: ClipOval(
                  child: photoUrl != null && photoUrl.isNotEmpty
                      ? Image.network(
                          photoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.asset(
                            'assets/images/driver_img.png',
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(
                          'assets/images/driver_img.png',
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 4,
            bottom: 4,
            child: Container(
              width: 25,
              height: 25,
              decoration: BoxDecoration(
                color: isOnline ? AppTheme.greenAccent : AppTheme.red,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileForm(String driverCode, bool canEdit) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.black,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'driver_id_upper'.tr(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.black,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  driverCode,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: "InterNew",
                    color: AppTheme.black,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _buildFormField(
                  label: 'first_name'.tr(),
                  controller: _firstNameController,
                  isEditable: canEdit,
                ),
              ),
              Expanded(
                child: _buildFormField(
                  label: 'last_name'.tr(),
                  controller: _lastNameController,
                  isEditable: canEdit,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildPhoneField(),
          const SizedBox(height: 10),
          _buildFormField(
            label: 'email_address'.tr(),
            controller: _emailController,
            isEditable: canEdit,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 10),
          _buildFormField(
            label: 'national_iqama_id_upper'.tr(),
            controller: _nationalIdController,
            isEditable: false,
          ),
          const SizedBox(height: 10),
          _buildFormField(
            label: 'driving_license_id'.tr(),
            controller: _licenseController,
            isEditable: false,
          ),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    required bool isEditable,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: isEditable ? Colors.grey.shade50 : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isEditable ? Colors.grey.shade200 : Colors.grey.shade300,
              width: 1,
            ),
          ),
          child: TextField(
            controller: controller,
            enabled: isEditable,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppTheme.black,
            ),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              suffixIcon: PrefsManager().getIsMarketplaceDriver()
                  ? isEditable
                        ? Padding(
                            padding: const EdgeInsets.all(14),
                            child: Image.asset(
                              "assets/icons/edit.png",
                              color: AppTheme.greyDark,
                              width: 12.5,
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(14),
                            child: Icon(
                              Icons.lock_outline,
                              color: Colors.grey.shade400,
                              size: 18,
                            ),
                          )
                  : null,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'phone_number'.tr(),
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  border: BorderDirectional(
                    end: BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 14,
                      child: Center(child: Image.asset('assets/icons/ksa.png')),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      '+966',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  enabled: false,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.black,
                  ),
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              if (PrefsManager().getIsMarketplaceDriver())
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 14),
                  child: Icon(
                    Icons.lock_outline,
                    color: Colors.grey.shade400,
                    size: 18,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentVehicleSection() {
    return Row(
      children: [
        Text(
          'current_vehicle_upper'.tr(),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: "InterNew",
            color: Colors.grey.shade700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentVehicleCard(CurrentVehicle vehicle) {
    return GestureDetector(
      onTap: () {
        VehicleDetailsBottomSheet.show(context, vehicle: vehicle);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100, width: 1),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildVehicleImage(vehicle),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.fullName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    vehicle.plateNumber,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey.shade600,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleImage(CurrentVehicle vehicle) {
    final imageUrl = vehicle.image;

    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      return Image.network(
        imageUrl,
        width: 100,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _vehicleImagePlaceholder(
            child: const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _vehicleAssetImage();
        },
      );
    }

    return _vehicleAssetImage();
  }

  Widget _vehicleAssetImage() {
    return Image.asset(
      'assets/images/mercedes.png',
      width: 100,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return _vehicleImagePlaceholder(
          child: Icon(
            Icons.directions_car,
            color: Colors.grey.shade400,
            size: 28,
          ),
        );
      },
    );
  }

  Widget _vehicleImagePlaceholder({required Widget child}) {
    return Container(
      width: 80,
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
