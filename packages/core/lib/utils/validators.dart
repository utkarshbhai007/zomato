/// Input validators for user forms across all surfaces.
class Validators {
  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9.!#$%& me*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$',
  );

  static final RegExp _phoneRegExp = RegExp(r'^\+?[1-9]\d{9,14}$');
  static final RegExp _pincodeRegExp = RegExp(r'^\d{6}$');
  static final RegExp _fssaiRegExp = RegExp(r'^\d{14}$');
  static final RegExp _gstRegExp = RegExp(
    r'^\d{2}[A-Z]{5}\d{4}[A-Z]{1}[A-Z\d]{1}[Z]{1}[A-Z\d]{1}$',
  );

  static bool isValidEmail(String email) {
    return _emailRegExp.hasMatch(email.trim());
  }

  static bool isValidPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    return _phoneRegExp.hasMatch(cleaned);
  }

  static bool isValidPincode(String pincode) {
    return _pincodeRegExp.hasMatch(pincode.trim());
  }

  static bool isValidFSSAI(String fssai) {
    return _fssaiRegExp.hasMatch(fssai.trim());
  }

  static bool isValidGST(String gst) {
    return _gstRegExp.hasMatch(gst.trim().toUpperCase());
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }
}
