import 'dart:io';
import 'dart:ui' as ui;

import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/models/auth/signup_models.dart';
import 'package:customerapp/screens/auth/application_status_screen.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/screens/auth/profile_picture_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/plate_number_formatter.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:heroicons/heroicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class ProfileSetupScreen extends StatefulWidget {
  final String phoneNumber;
  const ProfileSetupScreen({super.key, required this.phoneNumber});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  int _currentStep = 0;
  final int _totalSteps = 3;
  File? _profileImage;
  bool _isSubmitting = false;

  // ─── Form controllers ───────────────────────────────────────────────
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _vehicleMakeController = TextEditingController();
  final _plateNumberController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _insuranceNumberController = TextEditingController();

  // ─── State ──────────────────────────────────────────────────────────
  String? _drivingLicenseId; // auto-filled from National ID
  String? _selectedYear;
  InsuranceType _insuranceType = InsuranceType.thirdParty;

  /// Uploaded files — content only. Translations resolved lazily below.
  final Map<String, File?> _uploadedFiles = {};

  // Validation errors
  final Map<String, String?> _errors = {};

  List<String> _years = [];

  @override
  void initState() {
    _years = List.generate(
      DateTime.now().year - 2020 + 1,
      (index) => (2020 + index).toString(),
    );

    _firstNameController.addListener(_clearErrors);
    _lastNameController.addListener(_clearErrors);
    _emailController.addListener(_clearErrors);
    _nationalIdController.addListener(_clearErrors);
    _vehicleMakeController.addListener(_clearErrors);
    _plateNumberController.addListener(_clearErrors);
    _registrationNumberController.addListener(_clearErrors);
    _insuranceNumberController.addListener(_clearErrors);

    super.initState();
  }

  void _clearErrors() {
    setState(() => _errors.clear());
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _nationalIdController.dispose();
    _vehicleMakeController.dispose();
    _plateNumberController.dispose();
    _registrationNumberController.dispose();
    _insuranceNumberController.dispose();
    super.dispose();
  }

  /// Documents are rebuilt on every access, so translations stay live.
  Map<String, DocumentUpload> get _documents => {
    'national_id': DocumentUpload(
      title: 'doc_national_id'.tr(),
      subtitle: 'doc_subtitle_image'.tr(),
      icon: 'assets/icons/id.png',
      file: _uploadedFiles['national_id'],
    ),
    'drivers_license': DocumentUpload(
      title: 'doc_drivers_license'.tr(),
      subtitle: 'doc_subtitle_image'.tr(),
      icon: 'assets/icons/image.png',
      file: _uploadedFiles['drivers_license'],
    ),
    'vehicle_istamara': DocumentUpload(
      title: 'doc_vehicle_istamara'.tr(),
      subtitle: 'doc_subtitle_image'.tr(),
      icon: 'assets/icons/image.png',
      file: _uploadedFiles['vehicle_istamara'],
    ),
    'vehicle_interior': DocumentUpload(
      title: 'doc_vehicle_interior'.tr(),
      subtitle: 'doc_subtitle_image'.tr(),
      icon: 'assets/icons/car.png',
      file: _uploadedFiles['vehicle_interior'],
    ),
    'vehicle_exterior': DocumentUpload(
      title: 'doc_vehicle_exterior'.tr(),
      subtitle: 'doc_subtitle_image'.tr(),
      icon: 'assets/icons/car.png',
      file: _uploadedFiles['vehicle_exterior'],
    ),
    'vehicle_insurance': DocumentUpload(
      title: 'doc_vehicle_insurance'.tr(),
      subtitle: 'doc_subtitle_image'.tr(),
      icon: 'assets/icons/camera.png',
      file: _uploadedFiles['vehicle_insurance'],
    ),
  };

  void _onNationalIdChanged(String value) {
    setState(() {
      _drivingLicenseId = value.isNotEmpty ? value : null;
      _errors.remove('nationalId');
    });
  }

  // ══════════════════════════════════════════════════════════════════════
  // VALIDATION
  // ══════════════════════════════════════════════════════════════════════

  void _validateCurrentStep() {
    setState(() {
      _errors.clear();
      switch (_currentStep) {
        case 0:
          _validatePersonalInfo();
          break;
        case 1:
          _validateVehicleInfo();
          break;
        case 2:
          _validateDocuments();
          break;
      }
    });
  }

  void _validatePersonalInfo() {
    if (_firstNameController.text.trim().isEmpty) {
      _errors['firstName'] = 'error_first_name_required'.tr();
    } else if (_firstNameController.text.trim().length < 2) {
      _errors['firstName'] = 'error_first_name_min'.tr();
    }

    if (_lastNameController.text.trim().isEmpty) {
      _errors['lastName'] = 'error_last_name_required'.tr();
    } else if (_lastNameController.text.trim().length < 2) {
      _errors['lastName'] = 'error_last_name_min'.tr();
    }

    if (_emailController.text.trim().isNotEmpty) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(_emailController.text.trim())) {
        _errors['email'] = 'error_invalid_email'.tr();
      }
    }

    if (_nationalIdController.text.trim().isEmpty) {
      _errors['nationalId'] = 'error_national_id_required'.tr();
    } else if (_nationalIdController.text.trim().length != 10) {
      _errors['nationalId'] = 'error_national_id_length'.tr();
    } else if (!RegExp(
      r'^[0-9]+$',
    ).hasMatch(_nationalIdController.text.trim())) {
      _errors['nationalId'] = 'error_national_id_numbers_only'.tr();
    }

    if (_profileImage == null) {
      _errors['profileImage'] = 'error_profile_picture_required'.tr();
    }
  }

  void _validateVehicleInfo() {
    if (_vehicleMakeController.text.trim().isEmpty) {
      _errors['vehicleMake'] = 'error_vehicle_make_required'.tr();
    }
    if (_selectedYear == null || _selectedYear!.isEmpty) {
      _errors['year'] = 'error_year_required'.tr();
    }
    if (_plateNumberController.text.trim().isEmpty) {
      _errors['plateNumber'] = 'error_plate_number_required'.tr();
    }
    final plateError = PlateNumberValidator.validate(
      _plateNumberController.text,
    );
    if (plateError != null) {
      _errors['plateNumber'] = plateError.tr();
    }
    if (_registrationNumberController.text.trim().isEmpty) {
      _errors['registrationNumber'] = 'error_registration_number_required'.tr();
    }
    if (_insuranceNumberController.text.trim().isEmpty) {
      _errors['insuranceNumber'] = 'error_insurance_number_required'.tr();
    }
  }

  void _validateDocuments() {
    final requiredDocs = [
      'national_id',
      'drivers_license',
      'vehicle_istamara',
      'vehicle_exterior',
      'vehicle_insurance',
    ];
    for (final docKey in requiredDocs) {
      if (_uploadedFiles[docKey] == null) {
        _errors[docKey] = 'error_document_required'.tr();
      }
    }
  }

  bool _isCurrentStepValid() {
    switch (_currentStep) {
      case 0:
        return _firstNameController.text.trim().isNotEmpty &&
            _lastNameController.text.trim().isNotEmpty &&
            _nationalIdController.text.trim().length == 10 &&
            _profileImage != null &&
            (_emailController.text.trim().isEmpty ||
                RegExp(
                  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                ).hasMatch(_emailController.text.trim()));
      case 1:
        return _vehicleMakeController.text.trim().isNotEmpty &&
            _selectedYear != null &&
            PlateNumberValidator.isComplete(_plateNumberController.text) &&
            _registrationNumberController.text.trim().isNotEmpty &&
            _insuranceNumberController.text.trim().isNotEmpty;
      case 2:
        return _uploadedFiles['national_id'] != null;
      default:
        return false;
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  // SUBMIT
  // ══════════════════════════════════════════════════════════════════════

  void _onContinue() async {
    _validateCurrentStep();
    if (_errors.isNotEmpty) {
      // Optional: show validation toast
      return;
    }

    if (_currentStep == 2) {
      await _submitApplication();
    } else {
      setState(() {
        _currentStep++;
        _errors.clear();
      });
    }
  }

  Future<void> _submitApplication() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final request = SignupRequest(
      fullName:
          '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}',
      email: _emailController.text.trim().isNotEmpty
          ? _emailController.text.trim()
          : null,
      nationalIdNumber: _nationalIdController.text.trim(),
      licenseNumber: _drivingLicenseId ?? '',
      vehicleMake: _vehicleMakeController.text.trim(),
      vehicleModel: _vehicleMakeController.text.trim(),
      vehicleYear: _selectedYear,
      vehicleColor: null,
      plateNumber: _plateNumberController.text.trim(),
      registrationNumber: _registrationNumberController.text.trim(),
      insuranceType: _insuranceType == InsuranceType.full
          ? "comprehensive"
          : "third_party",
      insuranceNumber: _insuranceNumberController.text.trim(),
    );

    setState(() => _isSubmitting = true);

    final success = await authProvider.submitSignup(
      request: request,
      profilePhoto: _profileImage,
      nationalIdDoc: _uploadedFiles['national_id'],
      licenseDoc: _uploadedFiles['drivers_license'],
      vehicleFrontPhoto: _uploadedFiles['vehicle_exterior'],
      vehicleRearPhoto: _uploadedFiles['vehicle_interior'],
      vehicleIstamaraCard: _uploadedFiles['vehicle_istamara'],
      vehicleInsuranceDoc: _uploadedFiles['vehicle_insurance'],
    );

    setState(() => _isSubmitting = false);

    if (success) {
      await _cleanupAllFiles();
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ApplicationStatusScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage?.replaceAll("Exception:", '') ??
                'error_failed_submit_application'.tr(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  // FILE HANDLING
  // ══════════════════════════════════════════════════════════════════════

  Future<void> _onUploadDocument(String key) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
      );

      if (picked != null) {
        final tempFile = await _copyToTempStorage(picked.path, key);
        setState(() {
          _uploadedFiles[key] = tempFile;
          _errors.remove(key);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('error_failed_pick_image', namedArgs: {'error': '$e'}),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<File> _copyToTempStorage(String sourcePath, String key) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = '${key}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final newPath = '${directory.path}/$fileName';
    return await File(sourcePath).copy(newPath);
  }

  void _onDeleteDocument(String key) {
    setState(() {
      _uploadedFiles[key] = null;
      _errors[key] = 'error_document_required'.tr();
    });
  }

  void _onPickProfilePicture() async {
    final permissionStatus = await Permission.camera.status;

    if (permissionStatus.isGranted) {
      final result = await Navigator.push<File?>(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePictureScreen()),
      );
      if (result != null) {
        setState(() {
          _profileImage = result;
          _errors.remove('profileImage');
        });
      }
    } else if (permissionStatus.isDenied) {
      _showPermissionDialog();
    } else if (permissionStatus.isPermanentlyDenied) {
      _showPermissionDialog(isPermanentlyDenied: true);
    }
  }

  Future<void> _cleanupAllFiles() async {
    try {
      if (_profileImage != null && await _profileImage!.exists()) {
        await _profileImage!.delete();
      }
      _profileImage = null;

      for (final key in _uploadedFiles.keys.toList()) {
        final f = _uploadedFiles[key];
        if (f != null && await f.exists()) {
          await f.delete();
        }
        _uploadedFiles[key] = null;
      }

      final directory = await getTemporaryDirectory();
      final dir = Directory(directory.path);
      final files = await dir
          .list()
          .where(
            (file) =>
                file is File &&
                file.path.endsWith('.jpg') &&
                (file.path.contains('profile_picture') ||
                    file.path.contains('national_id_') ||
                    file.path.contains('drivers_license_') ||
                    file.path.contains('vehicle_istamara_') ||
                    file.path.contains('vehicle_interior_') ||
                    file.path.contains('vehicle_exterior_') ||
                    file.path.contains('vehicle_insurance_')),
          )
          .toList();

      for (var file in files) {
        if (file is File) {
          await file.delete();
        }
      }
    } catch (e) {
      debugPrint('Cleanup error: $e');
    }
  }

  void _showPermissionDialog({bool isPermanentlyDenied = false}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'permission_camera_title'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'permission_camera_msg'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            color: AppTheme.greyDark,
            height: 1.4,
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.greyDark, width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    minimumSize: const Size(double.infinity, 48),
                    foregroundColor: Colors.grey.shade700,
                  ),
                  child: FittedBox(
                    child: Text(
                      'permission_dont_allow'.tr(),
                      style: const TextStyle(
                        fontFamily: "InterNew",
                        color: AppTheme.greyText,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    if (isPermanentlyDenied) {
                      await openAppSettings();
                    } else {
                      final status = await Permission.camera.request();
                      if (status.isGranted) {
                        _onPickProfilePicture();
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    'permission_allow'.tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: "InterNew",
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _onBack() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _errors.clear();
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onBack();
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          leading: GestureDetector(
            onTap: _onBack,
            child: Container(
              height: 40,
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
              decoration: BoxDecoration(
                color: AppTheme.bgGrey,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: AppTheme.black,
                size: 20,
              ),
            ),
          ),
          title: Text(
            'profile_setup'.tr(),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SafeArea(
            child: Column(
              children: [
                _buildStepperHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildStepContent(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: AppButton(
                    text: _currentStep == 0
                        ? 'continue_to_next_step'.tr()
                        : _currentStep == 1
                        ? 'continue_to_last_step'.tr()
                        : 'submit'.tr(),
                    icon: _currentStep == 2
                        ? null
                        : const Icon(Icons.arrow_forward),
                    isLoading: _isSubmitting,
                    onPressed: !_isSubmitting ? _onContinue : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // STEPPER HEADER
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildStepperHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tr(
                  'step_of',
                  namedArgs: {
                    'current': '${_currentStep + 1}',
                    'total': '$_totalSteps',
                  },
                ),
                style: const TextStyle(
                  color: AppTheme.greyStart,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                _getStepLabel(),
                style: const TextStyle(
                  color: AppTheme.greyStart,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(_totalSteps * 2 - 1, (index) {
              if (index.isOdd) {
                final stepIndex = index ~/ 2;
                final isActive = stepIndex <= _currentStep;
                return Expanded(
                  child: SizedBox(
                    height: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          const dashWidth = 3.0;
                          const dashSpace = 1.2;
                          final totalWidth = constraints.maxWidth;
                          final dashCount =
                              (totalWidth / (dashWidth + dashSpace)).floor();

                          return Row(
                            children: List.generate(
                              dashCount,
                              (index) => Container(
                                width: dashWidth,
                                height: 1,
                                margin: const EdgeInsetsDirectional.only(
                                  end: dashSpace,
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? AppTheme.primaryDark
                                      : AppTheme.primary.withOpacity(0.6),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              } else {
                final stepIndex = index ~/ 2;
                final isCompleted = stepIndex < _currentStep;
                final isCurrent = stepIndex == _currentStep;

                return Container(
                  width: 20,
                  height: 20,
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCompleted || isCurrent
                          ? AppTheme.primaryDarkText
                          : AppTheme.primaryDarkText.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted || isCurrent
                          ? AppTheme.primaryDarkText
                          : AppTheme.primaryDarkText.withOpacity(0.2),
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 14,
                      color: AppTheme.white,
                    ),
                  ),
                );
              }
            }),
          ),
        ],
      ),
    );
  }

  String _getStepLabel() {
    switch (_currentStep) {
      case 0:
        return 'personal_info'.tr();
      case 1:
        return 'vehicle_information'.tr();
      case 2:
        return 'required_document'.tr();
      default:
        return '';
    }
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildPersonalInfoStep();
      case 1:
        return _buildVehicleInfoStep();
      case 2:
        return _buildUploadDocumentsStep();
      default:
        return const SizedBox.shrink();
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  // STEP 1: PERSONAL INFO
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildPersonalInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Text(
          'personal_details_upper'.tr(),
          style: const TextStyle(
            color: AppTheme.greyDark,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: "InterNew",
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 14),

        Row(
          spacing: 10,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('first_name'.tr()),
                  const SizedBox(height: 8),
                  _buildValidatedTextField(
                    controller: _firstNameController,
                    hint: 'hint_first_name'.tr(),
                    errorKey: 'firstName',
                    textCapitalization: TextCapitalization.words,
                    inputFormatters: [_NoDigitsFormatter()],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('last_name'.tr()),
                  const SizedBox(height: 8),
                  _buildValidatedTextField(
                    controller: _lastNameController,
                    hint: 'hint_last_name'.tr(),
                    errorKey: 'lastName',
                    textCapitalization: TextCapitalization.words,
                    inputFormatters: [_NoDigitsFormatter()],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        _buildLabel('email_address_optional'.tr()),
        const SizedBox(height: 8),
        _buildValidatedTextField(
          controller: _emailController,
          hint: 'hint_email_example'.tr(),
          errorKey: 'email',
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(
            Icons.email_outlined,
            color: AppTheme.greyStart,
          ),
        ),
        const SizedBox(height: 16),

        _buildLabel('phone_number'.tr()),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.bgGrey,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xffE5E5E5)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: Center(child: Image.asset('assets/icons/ksa.png')),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  const Text(
                    "+966",
                    style: TextStyle(
                      color: AppTheme.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(
                    height: 30,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: VerticalDivider(
                        width: 2,
                        color: Colors.grey.shade300,
                      ),
                    ),
                  ),
                  Text(
                    widget.phoneNumber,
                    style: const TextStyle(
                      color: AppTheme.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Image.asset("assets/icons/lock.png", width: 14),
            ],
          ),
        ),
        const SizedBox(height: 16),

        _buildLabel('national_iqama_id'.tr()),
        const SizedBox(height: 8),
        _buildValidatedTextField(
          controller: _nationalIdController,
          hint: 'hint_national_id'.tr(),
          errorKey: 'nationalId',
          keyboardType: TextInputType.number,
          maxLength: 10,
          onChanged: _onNationalIdChanged,
        ),
        const SizedBox(height: 16),

        _buildLabel('driving_license_id'.tr()),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.bgGrey,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xffE5E5E5)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _drivingLicenseId ?? 'auto_filled_from_national_id'.tr(),
                  style: TextStyle(
                    color: _drivingLicenseId != null
                        ? AppTheme.black
                        : AppTheme.greyStart.withOpacity(0.6),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'same_as_national_id'.tr(),
                style: const TextStyle(
                  color: AppTheme.primaryDarkText,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Profile Picture
        _buildLabel('profile_picture_label'.tr()),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _profileImage == null ? _onPickProfilePicture : null,
          child: Container(
            height: 65,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppTheme.bgGrey,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _errors['profileImage'] != null
                    ? AppTheme.red
                    : const Color(0xffE5E5E5),
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.greyStart.withOpacity(0.2),
                      width: 1,
                    ),
                    image: _profileImage != null
                        ? DecorationImage(
                            image: FileImage(_profileImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _profileImage == null
                      ? const HeroIcon(
                          HeroIcons.camera,
                          style: HeroIconStyle.solid,
                          color: AppTheme.primaryDarkText,
                          size: 20,
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'profile_picture_label'.tr(),
                        style: const TextStyle(
                          color: AppTheme.black,
                          fontSize: 16,
                          fontFamily: "InterNew",
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 1),
                      if (_profileImage == null)
                        Text(
                          _errors['profileImage'] ??
                              'face_should_be_visible'.tr(),
                          style: TextStyle(
                            color: _errors['profileImage'] != null
                                ? AppTheme.red
                                : const Color(0xff6C665B),
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        )
                      else
                        Row(
                          children: [
                            const Icon(
                              Icons.check,
                              color: Color(0xff0EB738),
                              size: 17,
                            ),
                            const SizedBox(width: 1),
                            Text(
                              'captured'.tr(),
                              style: const TextStyle(color: Color(0xff0EB738)),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _profileImage != null
                      ? () {
                          setState(() {
                            _profileImage = null;
                            _errors['profileImage'] =
                                'error_profile_picture_required'.tr();
                          });
                        }
                      : null,
                  child: HeroIcon(
                    _profileImage == null
                        ? (Directionality.of(context) == ui.TextDirection.rtl
                              ? HeroIcons.chevronLeft
                              : HeroIcons.chevronRight)
                        : HeroIcons.trash,
                    color: _profileImage == null
                        ? AppTheme.greyDark
                        : AppTheme.red,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // STEP 2: VEHICLE INFO
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildVehicleInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Text(
          'vehicle_details_upper'.tr(),
          style: const TextStyle(
            color: AppTheme.greyDark,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: "InterNew",
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('vehicle_make'.tr()),
                  const SizedBox(height: 8),
                  _buildValidatedTextField(
                    controller: _vehicleMakeController,
                    hint: 'hint_vehicle_make'.tr(),
                    errorKey: 'vehicleMake',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('year'.tr()),
                  const SizedBox(height: 8),
                  _buildDropdown2(
                    hint: 'select_year'.tr(),
                    value: _selectedYear,
                    items: _years,
                    errorKey: 'year',
                    onChanged: (v) {
                      setState(() {
                        _selectedYear = v;
                        _errors.remove('year');
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('plate_number'.tr()),
                  const SizedBox(height: 8),
                  _buildValidatedTextField(
                    controller: _plateNumberController,
                    hint: 'hint_plate_number'.tr(),
                    errorKey: 'plateNumber',
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[A-Za-z0-9-]'),
                      ),
                      PlateNumberFormatter(),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('vehicle_color'.tr()),
                  const SizedBox(height: 8),
                  IgnorePointer(
                    ignoring: true,
                    child: TextField(
                      controller: TextEditingController(text: "Black"),
                      decoration: InputDecoration(
                        fillColor: AppTheme.bgGrey,
                        suffixIconConstraints: const BoxConstraints(
                          maxWidth: 40,
                        ),
                        suffixIcon: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 15),
                          child: Image.asset(
                            "assets/icons/lock_filled.png",
                            width: 14,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: Color(0xffE5E5E5),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        _buildLabel('vehicle_registration_number_istamara'.tr()),
        const SizedBox(height: 8),
        _buildValidatedTextField(
          controller: _registrationNumberController,
          hint: 'hint_registration_number'.tr(),
          errorKey: 'registrationNumber',
        ),
        const SizedBox(height: 24),

        _buildLabel(
          'vehicle_insurance_detail'.tr(),
          fontWeight: FontWeight.w600,
        ),
        const SizedBox(height: 12),
        Container(
          height: 45,
          decoration: BoxDecoration(
            color: const Color(0xffDBF9DF),
            border: Border.all(color: const Color(0xffC6DFC9)),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _insuranceType = InsuranceType.full),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _insuranceType == InsuranceType.full
                          ? AppTheme.primaryDarkText
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      'full_insurance'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _insuranceType == InsuranceType.full
                            ? AppTheme.white
                            : const Color(0xff497C50),
                        fontFamily: "InterNew",
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _insuranceType = InsuranceType.thirdParty),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _insuranceType == InsuranceType.thirdParty
                          ? AppTheme.primaryDarkText
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      'third_party'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _insuranceType == InsuranceType.thirdParty
                            ? AppTheme.white
                            : const Color(0xff497C50),
                        fontSize: 14,
                        fontFamily: "InterNew",
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _buildLabel('vehicle_insurance_number'.tr()),
        const SizedBox(height: 8),
        _buildValidatedTextField(
          controller: _insuranceNumberController,
          hint: 'hint_insurance_number'.tr(),
          errorKey: 'insuranceNumber',
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // STEP 3: DOCUMENTS
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildUploadDocumentsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Text(
          'upload_documents_upper'.tr(),
          style: const TextStyle(
            color: AppTheme.greyDark,
            fontSize: 14,
            fontFamily: "InterNew",
            fontWeight: FontWeight.w600,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 24),

        ..._documents.entries.map((entry) {
          final isRequired = [
            'national_id',
            'drivers_license',
            'vehicle_istamara',
            'vehicle_exterior',
            'vehicle_insurance',
          ].contains(entry.key);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildDocumentCard(
              docKey: entry.key,
              document: entry.value,
              isRequired: isRequired,
            ),
          );
        }).toList(),

        const SizedBox(height: 24),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // HELPER WIDGETS
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildLabel(String text, {FontWeight fontWeight = FontWeight.w500}) {
    return Text(
      text,
      style: TextStyle(
        color: AppTheme.black,
        fontFamily: 'InterNew',
        fontSize: 14,
        fontWeight: fontWeight,
      ),
    );
  }

  Widget _buildValidatedTextField({
    required TextEditingController controller,
    required String hint,
    required String errorKey,
    TextInputType? keyboardType,
    int? maxLength,
    Widget? prefixIcon,
    TextCapitalization textCapitalization = TextCapitalization.none,
    ValueChanged<String>? onChanged,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final hasError = _errors[errorKey] != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLength: maxLength,
          textCapitalization: textCapitalization,
          onChanged: onChanged,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 14,
              color: AppTheme.greyStart.withOpacity(0.6),
            ),
            counterText: '',
            fillColor: AppTheme.bgGrey,
            prefixIcon: prefixIcon,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: hasError ? AppTheme.red : const Color(0xffE5E5E5),
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: hasError ? AppTheme.red : AppTheme.primaryDark,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppTheme.red),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 4, start: 4),
            child: Text(
              _errors[errorKey]!,
              style: const TextStyle(color: AppTheme.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildDropdown2({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? errorKey,
  }) {
    final hasError = errorKey != null && _errors[errorKey] != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonHideUnderline(
          child: DropdownButton2<String>(
            isExpanded: true,
            hint: Padding(
              padding: const EdgeInsetsDirectional.only(start: 16.0),
              child: Text(
                hint,
                style: const TextStyle(
                  color: AppTheme.greyStart,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            valueListenable: ValueNotifier<String?>(value),
            onChanged: onChanged,
            items: items.map((item) {
              final isSelected = value == item;
              return DropdownItem<String>(
                value: item,
                child: Container(
                  color: isSelected ? Colors.grey.shade100 : Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item,
                        style: TextStyle(
                          color: AppTheme.black,
                          fontSize: 15,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      if (isSelected)
                        Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryDark,
                          ),
                          child: const Icon(
                            Icons.check,
                            size: 14,
                            color: AppTheme.white,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
            selectedItemBuilder: (context) {
              return items.map((item) {
                return Container(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 16.0),
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: AppTheme.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList();
            },
            buttonStyleData: ButtonStyleData(
              padding: const EdgeInsetsDirectional.only(end: 12),
              decoration: BoxDecoration(
                color: AppTheme.bgGrey,
                border: Border.all(
                  color: hasError ? AppTheme.red : const Color(0xffE5E5E5),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              height: 52,
            ),
            iconStyleData: IconStyleData(
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: AppTheme.greyStart.withOpacity(0.5),
                size: 20,
              ),
            ),
            dropdownStyleData: DropdownStyleData(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              maxHeight: 300,
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 4, start: 4),
            child: Text(
              _errors[errorKey]!,
              style: const TextStyle(color: AppTheme.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildDocumentCard({
    required String docKey,
    required DocumentUpload document,
    bool isRequired = false,
  }) {
    final isUploaded = document.file != null;
    final hasError = _errors[docKey] != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: isUploaded ? null : () => _onUploadDocument(docKey),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.bgGrey,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasError ? AppTheme.red : const Color(0xffE5E5E5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isUploaded ? AppTheme.greenLight : AppTheme.white,
                    borderRadius: BorderRadius.circular(12),
                    border: isUploaded
                        ? null
                        : Border.all(
                            color: AppTheme.greyStart.withOpacity(0.15),
                            width: 1,
                          ),
                  ),
                  child: isUploaded && document.file != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            document.file!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _buildPlaceholderIcon(document.icon),
                          ),
                        )
                      : _buildPlaceholderIcon(document.icon),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              document.title,
                              style: const TextStyle(
                                color: AppTheme.black,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      if (isUploaded)
                        Row(
                          children: [
                            const Icon(
                              Icons.check,
                              color: Color(0xff0EB738),
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'doc_uploaded'.tr(),
                              style: const TextStyle(
                                color: Color(0xff0EB738),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        )
                      else if (hasError)
                        Text(
                          'error_document_required'.tr(),
                          style: const TextStyle(
                            color: AppTheme.red,
                            fontSize: 13,
                          ),
                        )
                      else
                        Text(
                          document.subtitle,
                          style: const TextStyle(
                            color: AppTheme.greyDark,
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                ),
                isUploaded
                    ? GestureDetector(
                        onTap: () => _onDeleteDocument(docKey),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppTheme.red.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: AppTheme.redText,
                            size: 20,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.chevron_right,
                        color: AppTheme.greyStart,
                        size: 20,
                      ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderIcon(String icon) {
    return Center(
      child: Image.asset(icon, color: AppTheme.primaryDarkText, width: 22),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// MODELS
// ══════════════════════════════════════════════════════════════════════════

enum InsuranceType { full, thirdParty }

class DocumentUpload {
  final String title;
  final String subtitle;
  final String icon;
  File? file;

  DocumentUpload({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.file,
  });
}

class _NoDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final filtered = newValue.text.replaceAll(RegExp(r'[0-9]'), '');
    if (filtered == newValue.text) return newValue;
    return TextEditingValue(
      text: filtered,
      selection: TextSelection.collapsed(
        offset: filtered.length.clamp(0, filtered.length),
      ),
    );
  }
}
