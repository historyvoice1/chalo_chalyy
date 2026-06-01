# Chalo Chaly - Quick Start Guide

## 🚀 Get Started in 5 Minutes

### Step 1: Prerequisites
Ensure you have Flutter installed:
```bash
flutter --version
# Should show Flutter 3.41.9 or higher
```

### Step 2: Get Dependencies
```bash
cd chalo_chaly
flutter pub get
```

### Step 3: Run the App
```bash
flutter run
```

That's it! The app will launch on your connected device or emulator.

## 📱 First Time Using the App

### 1. Splash Screen
- App loads with Chalo Chaly logo
- Automatic navigation after 3 seconds

### 2. Login Screen
- Option to sign up if you don't have an account
- Click "Sign Up" to create a new account

### 3. Registration
Fill in the following:
- **Full Name**: Your name (letters only)
- **Mobile Number**: 03001234567 (Pakistan format)
- **Password**: At least 8 characters
- **Confirm Password**: Must match password
- **User Type**: Select Driver or Passenger

### 4. Dashboard
After registration, you'll see your role-specific dashboard:
- **Driver Dashboard**: For taxi drivers
- **Passenger Dashboard**: For passengers

## 🧪 Test the App

### Test Registration
```
Full Name: Ahmed Khan
Mobile: 03001234567
Password: password123
Confirm: password123
Type: Driver
```

### Test Login
```
Mobile: 03001234567
Password: password123
```

## 🛠️ Development Commands

### Run in Debug Mode
```bash
flutter run
```

### Run in Release Mode
```bash
flutter run --release
```

### Build APK
```bash
flutter build apk --release
```

### Clean Build
```bash
flutter clean
flutter pub get
flutter run
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── constants/               # Colors, strings, constants
├── models/                  # Data models
├── database/                # Database operations
├── services/                # Business logic
├── providers/               # State management
├── screens/                 # UI screens
├── widgets/                 # Reusable components
└── utils/                   # Utilities & validators
```

## 🎨 UI Features

- **Blue Gradient Theme**: Professional color scheme
- **Smooth Animations**: Loading and transitions
- **Responsive Design**: Works on all screen sizes
- **Modern Typography**: Poppins font family
- **Rounded Components**: Cards and buttons

## 🔐 Security

- Passwords are hashed with SHA256
- Mobile numbers are validated
- Duplicate registrations prevented
- Session management with SharedPreferences

## 📊 Database

- **Type**: SQLite (local)
- **Auto-created**: On first run
- **Tables**: Users table with proper schema
- **Indexes**: For fast queries

## 🐛 Troubleshooting

### App won't run
```bash
flutter clean
flutter pub get
flutter run
```

### Database error
- Clear app data
- Reinstall the app

### Port already in use
```bash
flutter run -d <device-id> --observatory-port=9999
```

## 📚 Documentation

- **DATABASE_SCHEMA.md** - Database details
- **PROJECT_DOCUMENTATION.md** - Full documentation
- **SETUP_GUIDE.md** - Detailed setup instructions
- **IMPLEMENTATION_SUMMARY.md** - What's been built

## 🎯 Key Features

✅ User Registration
✅ User Login
✅ Password Hashing
✅ Role-Based Access
✅ Local Database
✅ Form Validation
✅ Error Handling
✅ Session Management

## 🚀 Next Steps

1. **Test the app** - Try registration and login
2. **Explore the code** - Understand the structure
3. **Customize** - Modify colors, strings, etc.
4. **Deploy** - Build APK for distribution
5. **Extend** - Add Phase 2 features

## 💡 Tips

- Use `flutter run -v` for verbose output
- Press `r` to hot reload during development
- Press `R` to hot restart
- Use `flutter doctor` to check setup

## 📞 Support

For issues:
1. Check SETUP_GUIDE.md troubleshooting section
2. Review Flutter documentation
3. Check GitHub issues
4. Contact development team

## 🎓 Learning Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Provider Package](https://pub.dev/packages/provider)
- [SQLite with Flutter](https://flutter.dev/docs/development/data-and-backend/sqlite)

---

**Happy Coding! 🎉**

For detailed information, see the other documentation files.
