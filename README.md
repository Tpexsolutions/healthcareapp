# Tpex Healthcare

A Flutter-based teleconsultation and doctor-booking experience tailored for India.  
The app focuses on a modern UI, easy doctor discovery, and a streamlined appointment journey.

## Features

- **Home dashboard**
  - Hero card to launch the doctor directory
  - Speciality quick chips (Cardiology, Gynecology, etc.)
  - Service grid for doctor visits, teleconsults, medicines, lab tests, health records, and support
  - One-tap navigation to existing appointments
  - Drawer with Home / Appointments / Profile routes

- **Doctor discovery**
  - Search, filters (specialization, location, rating, availability), refresh
  - Themed doctor cards linking to detail screens

- **Appointment flow**
  - Booking with date picker, slot chips, payment method selection
  - My appointments list with status chips, cancel/delete, retry, refresh

- **Auth & profile**
  - Login via phone number + OTP
  - Profile screen with quick actions and logout

- **Design system**
  - Global theme (colors, typography, cards, chips, navigation)
  - Reusable widgets: `PrimaryButton`, `TextInputField`, `DoctorCard`, `AppointmentTile`, `SlotChip`

## Project Structure

```
lib/
├── core/
│   ├── config.dart
│   ├── constants/        # Colors, strings, etc.
│   ├── errors/
│   ├── theme/            # AppTheme definition
│   └── utils/
├── data/
│   ├── datasources/
│   ├── models/
│   ├── repositories/
│   └── mock_data/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── presentation/
│   ├── blocs/
│   ├── routes/
│   ├── screens/
│   │   ├── appointment/
│   │   ├── auth/
│   │   ├── chat/
│   │   ├── doctor/
│   │   ├── home/
│   │   │   └── widgets/  # HomeHeaderSection, HomeServicesSection, HomeDrawer
│   │   ├── profile/
│   │   └── splash/
│   └── widgets/          # Reusable UI components
├── services/             # Storage, notifications, navigation helpers
└── main.dart             # App entry + dependency setup
```

## Running Locally

1. Ensure Flutter SDK (3.x) is installed.
2. Install dependencies:
   ```powershell
   flutter pub get
   ```
3. Run the app on a simulator or device:
   ```powershell
   flutter run
   ```

## Notes

- Placeholder SnackBars indicate flows that are “coming soon” (online consults, medicines, lab tests, support, digital records).
- Assets such as doctor data are under `/assets/`; update `pubspec.yaml` if you add new resources.

Feel free to extend the domain/data layers or hook up real APIs as you move beyond the MVP UI.***
