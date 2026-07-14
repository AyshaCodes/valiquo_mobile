# Valiquo Mobile

Companion mobile app for Valiquo - a Moroccan business regulation assistant platform.

## Features

- **Splash Screen**: Animated logo display with app branding
- **Login/Register**: User authentication with email/password
- **Home Screen**: Dashboard with statistics and recent consultations
- **Ask Question**: Submit regulatory questions with theme and city selection
- **Result Screen**: View analyzed answers with sources and key points
- **Coach Chat**: AI-powered chat interface for regulatory questions
- **Profile Screen**: User profile with statistics and logout

## Design

- Dark theme: Background `#0F172A`, Accent `#2DD4BF` (turquoise)
- Clean Material 3 design
- Bottom navigation: Accueil / Coach IA / Profil

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)

### Installation

```bash
cd valiquo_mobile
flutter pub get
```

### Run the App

```bash
flutter run
```

### Build for Production

```bash
# Android
flutter build apk

# iOS
flutter build ios

# Web
flutter build web
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── user.dart            # Data models
├── providers/
│   └── app_provider.dart    # State management
├── screens/
│   ├── splash_screen.dart   # Splash/logo screen
│   ├── login_screen.dart    # Login form
│   ├── register_screen.dart # Registration form
│   ├── home_screen.dart     # Dashboard
│   ├── ask_question_screen.dart  # Question form
│   ├── result_screen.dart   # Analysis results
│   ├── coach_chat_screen.dart    # AI chat
│   ├── profile_screen.dart  # User profile
│   └── main_screen.dart     # Bottom nav wrapper
├── services/
│   └── api_service.dart     # API calls (mock)
└── theme/
    └── app_theme.dart       # Colors & theme config
```

## Test Credentials

For testing purposes, use:
- Email: `test@valiquo.ma`
- Password: `password`

## Backend Integration

The `api_service.dart` file contains placeholder methods ready for Laravel backend integration:

- `login()` - Authenticate user
- `register()` - Create new account
- `askQuestion()` - Submit regulatory question
- `getChatResponse()` - AI chat responses
- `getRecentConsultations()` - Fetch user history

## Tech Stack

- Flutter with Material 3
- Provider for state management
- http package for API calls

## License

This project is for educational purposes (PFE - Projet de Fin d'Études).
