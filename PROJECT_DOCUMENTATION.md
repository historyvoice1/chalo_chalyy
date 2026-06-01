# Chalo Chaly - Project Documentation

## Project Overview

**Chalo Chaly** is a modern Android ride-sharing application built with Flutter that connects private taxi drivers and passengers traveling on the same route within Pakistan.

### Vision
To provide a safe, reliable, and affordable ride-sharing solution for commuters in Pakistan by connecting drivers and passengers efficiently.

### Target Users
- **Drivers**: Private taxi operators looking to maximize their earnings
- **Passengers**: Commuters seeking affordable and convenient transportation

## Phase 1: Authentication and User Registration

### Completed Features

#### 1. Splash Screen
- Professional app logo display
- Smooth loading animation
- Auto-navigation to login/register screen after 3 seconds
- Blue gradient theme with modern design

#### 2. User Registration
- **Fields**:
  - Full Name (letters and spaces only)
  - Mobile Number (Pakistan format: 03001234567)
  - Password (minimum 8 characters)
  - Confirm Password
  - User Type Selection (Driver/Passenger)

- **Validation**:
  - All fields are mandatory
  - Mobile number must be unique
  - Password must be at least 8 characters
  - Passwords must match
  - User type must be selected

- **Features**:
  - Real-time form validation
  - Visual user type selection with icons
  - Error messages for each field
  - Loading state during registration
  - Success notification

#### 3. User Login
- **Fields**:
  - Mobile Number
  - Password

- **Features**:
  - Remember Me checkbox
  - Forgot Password link (placeholder for future implementation)
  - Real-time validation
  - Error handling
  - Loading state

#### 4. Role-Based System
- **Driver Role**:
  - Assigned "Driver Badge"
  - Redirected to Driver Dashboard
  - Access to driver-specific features

- **Passenger Role**:
  - Assigned "Passenger Badge"
  - Redirected to Passenger Dashboard
  - Access to passenger-specific features

#### 5. Profile Creation
- Automatic profile creation after registration
- Stores:
  - Full Name
  - Mobile Number
  - User Type
  - Registration Date
  - Account Status

#### 6. Dashboard Screens
- **Driver Dashboard**:
  - User profile information
  - Total rides statistics
  - Rating display
  - Quick access menu (Profile, Settings, Help)
  - Logout functionality

- **Passenger Dashboard**:
  - User profile information
  - Total rides statistics
  - Rating display
  - Quick access menu (Profile, Settings, Help)
  - Logout functionality

## Project Structure

```
chalo_chaly/
├── lib/
│   ├── constants/
│   │   ├── app_colors.dart          # Color definitions
│   │   ├── app_strings.dart         # String constants
│   │   └── app_constants.dart       # App configuration
│   ├── models/
│   │   └── user_model.dart          # User data model
│   ├── database/
│   │   └── database_helper.dart     # SQLite database operations
│   ├── services/
│   │   └── auth_service.dart        # Authentication logic
│   ├── providers/
│   │   └── auth_provider.dart       # State management (Provider)
│   ├── screens/
│   │   ├── splash_screen.dart       # Splash screen
│   │   ├── login_screen.dart        # Login screen
│   │   ├── register_screen.dart     # Registration screen
│   │   ├── driver_dashboard_screen.dart
│   │   └── passenger_dashboard_screen.dart
│   ├── widgets/
│   │   ├── custom_text_field.dart   # Reusable text field
│   │   └── custom_button.dart       # Reusable buttons
│   ├── utils/
│   │   └── validators.dart          # Validation logic
│   └── main.dart                    # App entry point
├── assets/
│   ├── images/
│   ├── animations/
│   ├── icons/
│   └── fonts/
├── pubspec.yaml                     # Dependencies
├── DATABASE_SCHEMA.md               # Database documentation
└── PROJECT_DOCUMENTATION.md         # This file
```

## Technology Stack

### Frontend
- **Framework**: Flutter 3.41.9
- **Language**: Dart 3.11.5
- **State Management**: Provider 6.0.0
- **UI Components**: Material Design 3

### Backend (Local)
- **Database**: SQLite (sqflite 2.3.0)
- **Local Storage**: SharedPreferences 2.2.0

### Libraries & Packages
- **Provider**: State management
- **sqflite**: SQLite database
- **shared_preferences**: Local data persistence
- **http**: HTTP requests (for future API integration)
- **validators**: Input validation
- **uuid**: Unique ID generation
- **crypto**: Password hashing
- **intl**: Internationalization
- **lottie**: Animations
- **smooth_page_indicator**: Page indicators

## Architecture

### MVC Pattern
The app follows a modified MVC (Model-View-Controller) pattern:

- **Models**: Data structures (User)
- **Views**: UI screens and widgets
- **Controllers**: Services and Providers

### State Management
- **Provider Pattern**: Used for global state management
- **AuthProvider**: Manages authentication state and user data
- **Local Storage**: SharedPreferences for persistent data

### Database Layer
- **DatabaseHelper**: Singleton pattern for database access
- **CRUD Operations**: Create, Read, Update, Delete user records
- **Validation**: Input validation before database operations

## Key Features

### 1. Authentication System
- User registration with validation
- Secure password hashing (SHA256)
- User login with credentials
- Session management
- Logout functionality

### 2. User Management
- User profile creation
- User type assignment (Driver/Passenger)
- Profile updates
- Password change functionality

### 3. Data Persistence
- Local SQLite database
- SharedPreferences for session data
- Automatic data sync

### 4. UI/UX
- Modern blue gradient theme
- Responsive design
- Smooth animations
- Professional typography (Poppins font)
- Rounded cards and buttons
- Mobile-first approach

### 5. Validation
- Full name validation
- Mobile number validation (Pakistan format)
- Password strength validation
- Duplicate mobile number prevention
- Real-time form validation

## Validation Rules

### Full Name
- Required field
- 2-50 characters
- Letters and spaces only
- Pattern: `^[a-zA-Z\s]+$`

### Mobile Number
- Required field
- Pakistan format: 03001234567
- Patterns accepted:
  - 03001234567
  - 923001234567
  - +923001234567
- Must be unique in database

### Password
- Required field
- Minimum 8 characters
- Maximum 50 characters
- Stored as SHA256 hash

### User Type
- Required field
- Options: Driver or Passenger
- Must be selected before registration

## Navigation Flow

```
Splash Screen (3 seconds)
    ↓
Auth Gateway
    ├─→ If Logged In
    │   ├─→ Driver → Driver Dashboard
    │   └─→ Passenger → Passenger Dashboard
    └─→ If Not Logged In → Login Screen
        ├─→ Sign Up Link → Register Screen
        │   └─→ Create Account → Dashboard
        └─→ Login → Dashboard
```

## API Integration (Future)

### Planned Endpoints
- `POST /auth/register` - User registration
- `POST /auth/login` - User login
- `GET /auth/profile` - Get user profile
- `PUT /auth/profile` - Update user profile
- `POST /auth/logout` - User logout
- `POST /rides` - Create ride request
- `GET /rides` - Get available rides
- `POST /ratings` - Submit rating

### Base URL
- Development: `https://api.dev.chalochaly.com`
- Production: `https://api.chalochaly.com`

## Security Considerations

1. **Password Security**
   - SHA256 hashing
   - Never store plain text passwords
   - Minimum 8 characters required

2. **Data Protection**
   - Validate all inputs
   - Use parameterized queries
   - Prevent SQL injection

3. **Session Management**
   - Store user ID in SharedPreferences
   - Implement token-based authentication (future)
   - Auto-logout on app close (optional)

4. **Mobile Number Privacy**
   - Validate format before storage
   - Prevent duplicate registrations
   - Secure transmission (HTTPS only)

## Testing

### Unit Tests (To be implemented)
- Validator functions
- Database operations
- Authentication logic

### Integration Tests (To be implemented)
- Complete registration flow
- Login flow
- Dashboard navigation

### Manual Testing
- Test on Android devices
- Test on various screen sizes
- Test with different mobile number formats
- Test password validation
- Test duplicate registration prevention

## Performance Optimization

1. **Database**
   - Indexed queries on mobile_number and user_type
   - Efficient CRUD operations
   - Connection pooling

2. **UI**
   - Lazy loading of screens
   - Efficient widget rebuilds
   - Image optimization

3. **Memory**
   - Proper resource disposal
   - Efficient state management
   - Cache management

## Localization (Future)

### Planned Languages
- English (en)
- Urdu (ur)

### Implementation
- Use `intl` package
- Create translation files
- Support RTL for Urdu

## Future Enhancements

### Phase 2: Ride Management
- Browse available rides
- Request rides
- Accept/reject ride requests
- Real-time ride tracking
- In-app messaging

### Phase 3: Payments
- Wallet system
- Payment methods
- Transaction history
- Refunds

### Phase 4: Ratings & Reviews
- Rate drivers/passengers
- Write reviews
- View ratings
- Report issues

### Phase 5: Advanced Features
- GPS tracking
- Route optimization
- Ride history
- Favorite routes
- Emergency contacts
- Insurance integration

## Deployment

### Android Build
```bash
flutter build apk --release
```

### iOS Build
```bash
flutter build ios --release
```

### Web Build
```bash
flutter build web --release
```

## Getting Started

### Prerequisites
- Flutter 3.41.9 or higher
- Dart 3.11.5 or higher
- Android SDK (for Android development)
- Xcode (for iOS development)

### Installation
1. Clone the repository
2. Run `flutter pub get`
3. Run `flutter run` to start the app

### Development
```bash
# Get dependencies
flutter pub get

# Run the app
flutter run

# Run tests
flutter test

# Build APK
flutter build apk --release
```

## Troubleshooting

### Common Issues

1. **Database Error**
   - Clear app data and reinstall
   - Check database permissions

2. **Login Issues**
   - Verify mobile number format
   - Check password length
   - Clear SharedPreferences

3. **UI Issues**
   - Rebuild the app
   - Clear build cache: `flutter clean`
   - Restart the emulator/device

## Contributing

### Code Style
- Follow Dart style guide
- Use meaningful variable names
- Add comments for complex logic
- Keep functions small and focused

### Commit Messages
- Use clear, descriptive messages
- Format: `[Feature/Fix/Docs] Description`
- Example: `[Feature] Add user registration screen`

## License

This project is proprietary and confidential.

## Contact

For questions or support, contact the development team.

## Changelog

### Version 1.0.0 (Phase 1)
- Initial release
- User authentication system
- User registration and login
- Role-based dashboards
- Local database setup
- UI/UX implementation

---

**Last Updated**: June 1, 2026
**Version**: 1.0.0
**Status**: Phase 1 Complete
