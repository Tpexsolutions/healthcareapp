/// lib\presentation\screens\doctor_register\doctor_register_data.dart
///
/// Auto-generated documentation comments.
import 'dart:typed_data';

import 'package:flutter/material.dart';

// doctor_register_data.dart
//
// DoctorRegisterData is a simple in-memory model used during doctor registration.
// Each registration step reads/writes fields here so the flow can move forward
// and backward without losing what the user already typed.
//
// The final step converts this object into a multipart request (text fields + files).
class DoctorRegisterData {
  // Basic
  String fullName = '';
  String phone = '';
  String specialty = '';

  // Qualification
  String highestDegree = '';
  String instituteName = '';
  String yearOfPassing = '';

  // Clinic Address
  String clinicAddress = '';
  String state = '';
  String city = '';
  String pinCode = '';

  // Identity
  String aadharNumber = '';
  String aadharFrontFileName = '';
  String aadharFrontFilePath = '';
  Uint8List? aadharFrontBytes;
  String aadharBackFileName = '';
  String aadharBackFilePath = '';
  Uint8List? aadharBackBytes;
  String secondaryIdType = 'Pan Card';
  String secondaryIdNumber = '';
  String secondaryIdFileName = '';
  String secondaryIdFilePath = '';
  Uint8List? secondaryIdBytes;

  // Experience
  String councilName = '';
  String registrationNumber = '';
  String registrationYear = '';
  String totalExperience = '';
  String doctorRegistrationCertificateFileName = '';
  String doctorRegistrationCertificateFilePath = '';
  Uint8List? doctorRegistrationCertificateBytes;

  // Timing
  bool setTimeForAllDays = true;

  bool sessionOneEnabled = true;
  TimeOfDay? sessionOneFrom;
  TimeOfDay? sessionOneTo;

  bool sessionTwoEnabled = true;
  TimeOfDay? sessionTwoFrom;
  TimeOfDay? sessionTwoTo;

  int appointmentDuration = 30;
}
