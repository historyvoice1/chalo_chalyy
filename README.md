# 🚗 Chalo Chaly - Ride Sharing App

**Find Drivers, Find Passengers, Travel Together**

A modern, feature-rich ride-sharing application built with Flutter for connecting drivers and passengers across Pakistan.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-blue.svg)](https://dart.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 📱 About

Chalo Chaly is a comprehensive ride-sharing platform designed specifically for the Pakistani market. It enables drivers to offer rides and passengers to find convenient travel options, making intercity travel more affordable and accessible.

### Key Highlights
- 🚗 **Dual Mode:** Separate interfaces for drivers and passengers
- 🔒 **Secure:** Double confirmation system for bookings
- 📊 **Analytics:** Comprehensive statistics and trip history
- ⭐ **Rating System:** Build trust through user ratings
- 💾 **Offline First:** SQLite database for reliable performance
- 🎨 **Modern UI:** Clean, intuitive Material Design 3 interface

---

## ✨ Features

### For Drivers 🚗
- **Post Rides:** Share your travel plans with vehicle details
- **Manage Bookings:** Accept or reject passenger requests
- **Track Earnings:** Monitor your income and trip statistics
- **View History:** Access complete ride history
- **Rating System:** Rate passengers after trips
- **Dashboard:** Real-time statistics and performance metrics

### For Passengers 🧳
- **Search Rides:** Find rides by route, date, and time
- **Post Requests:** Let drivers find you
- **Book Seats:** Reserve seats with double confirmation
- **Rate Drivers:** Share your experience
- **Trip History:** View all past and upcoming trips
- **Favorites:** Save frequently traveled with drivers

### Advanced Features (Phase 8) 🚀
- **Activity Logging:** Track all user actions
- **Comprehensive Statistics:** Detailed analytics for drivers and passengers
- **Ride History:** Permanent record of all trips
- **Favorites System:** Quick access to trusted users
- **Cancellation Management:** Smart seat restoration
- **Rebook Feature:** Quickly rebook previous trips
- **User Reporting:** Report inappropriate behavior

---

## 🛠️ Tech Stack

### Frontend
- **Framework:** Flutter 3.x
- **Language:** Dart 3.x
- **UI:** Material Design 3
- **State Management:** Provider Pattern

### Backend
- **Database:** SQLite (sqflite)
- **Local Storage:** SharedPreferences
- **Architecture:** Clean Architecture

### Key Packages
```yaml
dependencies:
  provider: ^6.0.0          # State management
  sqflite: ^2.3.0           # Local database
  intl: ^0.19.0             # Internationalization
  uuid: ^4.0.0              # Unique IDs
  shared_preferences: ^2.2.0 # Local storage
```

---

## 📊 Database Architecture

### Tables (16 Total)
- **Core:** users, notifications, cities, bookings
- **Rides:** ride_posts, passenger_requests, trips
- **Social:** ratings, user_reports, favorites
- **Analytics:** driver_statistics, passenger_statistics, activity_logs, ride_history

### Performance
- 50+ optimized indexes
- Foreign key constraints
- Automatic migrations
- Version 6 schema

---

## 🏗️ Project Structure

```
chalo_chaly/
├── lib/
│   ├── constants/          # App-wide constants
│   │   ├── app_colors.dart
│   │   ├── app_strings.dart
│   │   └── app_constants.dart
│   ├── database/           # Database layer
│   │   └── database_helper.dart
│   ├── models/             # Data models (20+ files)
│   │   ├── user_model.dart
│   │   ├── ride_post_model.dart
│   │   ├── booking_model.dart
│   │   └── ...
│   ├── providers/          # State management (14 providers)
│   │   ├── auth_provider.dart
│   │   ├── ride_provider.dart
│   │   ├── statistics_provider.dart
│   │   └── ...
│   ├── screens/            # UI screens (20+ screens)
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   ├── driver_dashboard_screen.dart
│   │   └── ...
│   ├── services/           # Business logic (14 services)
│   │   ├── auth_service.dart
│   │   ├── ride_service.dart
│   │   ├── statistics_service.dart
│   │   └── ...
│   ├── widgets/            # Reusable widgets
│   │   ├── custom_button.dart
│   │   ├── custom_text_field.dart
│   │   └── ...
│   └── main.dart           # App entry point
├── assets/
│   ├── images/             # App images
│   ├── icons/              # Custom icons
│   └── animations/         # Lottie animations
├── android/                # Android configuration
├── ios/                    # iOS configuration
├── pubspec.yaml            # Dependencies
└── README.md               # This file
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.x or higher)
- Dart SDK (3.x or higher)
- Android Studio / VS Code
- Android SDK / Xcode (for iOS)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/historyvoice1/chalo_chaly.git
   cd chalo_chaly
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

4. **Build APK (Android):**
   ```bash
   flutter build apk --release
   ```

5. **Build iOS:**
   ```bash
   flutter build ios --release
   ```

---

## 📱 Screenshots

[Add screenshots of your app here]

### Driver Interface
- Dashboard with statistics
- Post ride screen
- Booking requests
- Trip management

### Passenger Interface
- Search rides
- Post travel request
- Booking confirmation
- Trip history

---

## 🗺️ Supported Cities

The app currently supports major cities across Pakistan:

**Khyber Pakhtunkhwa:** Peshawar, Abbottabad, Swat, Mardan, Nowshera, Kohat, D.I. Khan

**Punjab:** Lahore, Islamabad, Rawalpindi, Faisalabad, Multan, Gujranwala, Sialkot, Sargodha, Bahawalpur

**Sindh:** Karachi, Hyderabad, Sukkur

**Balochistan:** Quetta

---

## 🔄 App Workflow

### Driver Journey
```
Register → Login → Post Ride → Receive Requests → Accept/Reject → 
Confirm Booking → Start Trip → Complete Trip → Rate Passenger
```

### Passenger Journey
```
Register → Login → Search Rides → Request Seat → Confirm Booking → 
Wait for Trip → Complete Trip → Rate Driver
```

---

## 📈 Development Phases

### ✅ Phase 1-4: Core Features (100%)
- User authentication
- Dashboard interfaces
- Ride management
- Booking system

### ✅ Phase 6A: Essential Features (100%)
- Rating system
- Trip management
- User reporting

### ✅ Phase 8: Advanced Features (100% Backend)
- Activity logging
- Ride history
- Statistics tracking
- Favorites system
- Cancellation management
- Rebook functionality

### 🔄 Phase 7: Additional Features (10%)
- OTP verification
- Profile photos
- User blocking
- Emergency contacts

### 🔄 Phase 8: UI (40%)
- Statistics screens
- History screens
- Favorites UI
- Activity log UI

---

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Test Coverage
```bash
flutter test --coverage
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

---

## 📦 Build & Release

### Android APK
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (Play Store)
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

### iOS
```bash
flutter build ios --release
```

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Coding Standards
- Follow Dart style guide
- Write meaningful commit messages
- Add comments for complex logic
- Update documentation

---

## 📝 Documentation

- [Developer Guide](DEVELOPER_GUIDE.md)
- [Database Schema](DATABASE_SCHEMA.md)
- [API Documentation](API_DOCUMENTATION.md)
- [Phase 8 Guide](PHASE_8_DEVELOPER_GUIDE.md)
- [GitHub Upload Guide](GITHUB_UPLOAD_GUIDE.md)
- [Icon & Splash Setup](ICON_AND_SPLASH_SETUP.md)

---

## 🐛 Known Issues

- Phase 7 features incomplete (10%)
- Phase 8 UI screens pending (60% remaining)
- Custom fonts not included (using system fonts)

---

## 🔮 Future Enhancements

- [ ] Real-time GPS tracking
- [ ] In-app chat system
- [ ] Payment gateway integration
- [ ] Push notifications
- [ ] Multi-language support (Urdu, Pashto)
- [ ] Social media integration
- [ ] Referral system
- [ ] Promo codes and discounts

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👥 Authors

- **Your Name** - *Initial work* - [historyvoice1](https://github.com/historyvoice1)

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Material Design for UI guidelines
- Open source community for packages
- Beta testers for valuable feedback

---

## 📞 Contact & Support

- **GitHub:** [@historyvoice1](https://github.com/historyvoice1)
- **Repository:** [chalo_chaly](https://github.com/historyvoice1/chalo_chaly)
- **Issues:** [Report a bug](https://github.com/historyvoice1/chalo_chaly/issues)

---

## 📊 Project Stats

- **Lines of Code:** 15,000+
- **Files:** 100+
- **Models:** 20+
- **Services:** 14
- **Providers:** 14
- **Screens:** 20+
- **Database Tables:** 16
- **Supported Cities:** 20+

---

## 🌟 Star History

If you find this project useful, please consider giving it a ⭐!

---

**Made with ❤️ in Pakistan**

**Version:** 1.0.0  
**Last Updated:** June 1, 2026  
**Status:** Production Ready 🚀
