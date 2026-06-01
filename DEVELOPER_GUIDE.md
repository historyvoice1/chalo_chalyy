# Chalo Chaly - Developer's Guide

## 👨‍💻 For Developers

This guide provides detailed information for developers working on the Chalo Chaly project.

## Code Organization

### Constants (`lib/constants/`)

#### app_colors.dart
Centralized color definitions for the entire app.

```dart
// Usage
Container(
  color: AppColors.primaryBlue,
  child: Text('Hello', style: TextStyle(color: AppColors.white)),
)
```

#### app_strings.dart
All user-facing strings for easy localization.

```dart
// Usage
Text(AppStrings.welcomeBack)
```

#### app_constants.dart
Configuration constants and validation rules.

```dart
// Usage
const minPasswordLength = AppConstants.minPasswordLength;
```

### Models (`lib/models/`)

#### user_model.dart
User data model with JSON serialization.

```dart
// Create from JSON
User user = User.fromJson(jsonData);

// Convert to JSON
Map<String, dynamic> json = user.toJson();

// Copy with modifications
User updatedUser = user.copyWith(fullName: 'New Name');
```

### Database (`lib/database/`)

#### database_helper.dart
Singleton pattern for database access.

```dart
// Get instance
final db = DatabaseHelper();

// Insert user
await db.insertUser(user);

// Get user by mobile
User? user = await db.getUserByMobileNumber('03001234567');

// Update user
await db.updateUser(updatedUser);

// Delete user
await db.deleteUser(userId);
```

### Services (`lib/services/`)

#### auth_service.dart
Business logic for authentication.

```dart
// Register
final result = await authService.register(
  fullName: 'Ahmed Khan',
  mobileNumber: '03001234567',
  password: 'password123',
  userType: 'driver',
);

// Login
final result = await authService.login(
  mobileNumber: '03001234567',
  password: 'password123',
);

// Change password
final result = await authService.changePassword(
  userId: userId,
  oldPassword: 'old123',
  newPassword: 'new123',
);
```

### Providers (`lib/providers/`)

#### auth_provider.dart
State management using Provider pattern.

```dart
// In widget
Consumer<AuthProvider>(
  builder: (context, authProvider, _) {
    if (authProvider.isLoading) {
      return CircularProgressIndicator();
    }
    return Text(authProvider.currentUser?.fullName ?? 'Guest');
  },
)

// In code
final authProvider = context.read<AuthProvider>();
await authProvider.register(...);
```

### Screens (`lib/screens/`)

#### Screen Structure
Each screen follows this pattern:

```dart
class MyScreen extends StatefulWidget {
  const MyScreen({Key? key}) : super(key: key);

  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  // State variables
  final _formKey = GlobalKey<FormState>();
  
  @override
  void initState() {
    super.initState();
    // Initialize
  }

  @override
  void dispose() {
    // Cleanup
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Title')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Content
          ],
        ),
      ),
    );
  }
}
```

### Widgets (`lib/widgets/`)

#### custom_text_field.dart
Reusable text input widget.

```dart
CustomTextField(
  label: 'Mobile Number',
  hint: '03001234567',
  controller: _mobileController,
  keyboardType: TextInputType.phone,
  prefixIcon: Icons.phone,
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Required';
    }
    return null;
  },
)
```

#### custom_button.dart
Reusable button widgets.

```dart
// Filled button
CustomButton(
  text: 'Login',
  onPressed: () => _handleLogin(),
  isLoading: isLoading,
)

// Outlined button
OutlinedCustomButton(
  text: 'Cancel',
  onPressed: () => Navigator.pop(context),
)
```

### Utils (`lib/utils/`)

#### validators.dart
Validation logic for all inputs.

```dart
// Validate individual fields
String? error = Validators.validateFullName('Ahmed Khan');
String? error = Validators.validateMobileNumber('03001234567');
String? error = Validators.validatePassword('password123');

// Validate all registration fields
Map<String, String?> errors = Validators.validateRegistration(
  fullName: 'Ahmed Khan',
  mobileNumber: '03001234567',
  password: 'password123',
  confirmPassword: 'password123',
  userType: 'driver',
);

// Format mobile number
String formatted = Validators.formatMobileNumber('923001234567');
// Returns: '03001234567'
```

## Navigation

### Route Management
Routes are defined in `main.dart`:

```dart
routes: {
  '/splash': (context) => const SplashScreen(),
  '/auth': (context) => const AuthGateway(),
  '/login': (context) => const LoginScreen(),
  '/register': (context) => const RegisterScreen(),
  '/driver-dashboard': (context) => const DriverDashboardScreen(),
  '/passenger-dashboard': (context) => const PassengerDashboardScreen(),
}
```

### Navigation Examples
```dart
// Push named route
Navigator.of(context).pushNamed('/login');

// Push replacement
Navigator.of(context).pushReplacementNamed('/dashboard');

// Pop
Navigator.pop(context);

// Pop until
Navigator.popUntil(context, ModalRoute.withName('/login'));
```

## State Management

### Provider Pattern
The app uses Provider for state management.

```dart
// Access provider
final authProvider = context.read<AuthProvider>();

// Listen to changes
Consumer<AuthProvider>(
  builder: (context, authProvider, _) {
    return Text(authProvider.currentUser?.fullName ?? 'Guest');
  },
)

// Watch for changes
context.watch<AuthProvider>().isLoading
```

### AuthProvider Methods
```dart
// Register
await authProvider.register(
  fullName: 'Ahmed Khan',
  mobileNumber: '03001234567',
  password: 'password123',
  userType: 'driver',
);

// Login
await authProvider.login(
  mobileNumber: '03001234567',
  password: 'password123',
);

// Logout
await authProvider.logout();

// Update profile
await authProvider.updateProfile(updatedUser);

// Change password
await authProvider.changePassword(
  oldPassword: 'old123',
  newPassword: 'new123',
);
```

## Database Operations

### CRUD Operations
```dart
final db = DatabaseHelper();

// Create
await db.insertUser(user);

// Read
User? user = await db.getUserById(id);
User? user = await db.getUserByMobileNumber('03001234567');
List<User> users = await db.getAllUsers();
List<User> drivers = await db.getUsersByType('driver');

// Update
await db.updateUser(updatedUser);

// Delete
await db.deleteUser(userId);

// Check existence
bool exists = await db.mobileNumberExists('03001234567');

// Clear all
await db.clearAllUsers();
```

## Error Handling

### Try-Catch Pattern
```dart
try {
  final result = await authService.login(...);
  if (result['success']) {
    // Handle success
  } else {
    // Handle error
    String message = result['message'];
  }
} catch (e) {
  // Handle exception
  print('Error: $e');
}
```

### User Feedback
```dart
// Show snackbar
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Error message'),
    backgroundColor: AppColors.error,
  ),
);

// Show dialog
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('Error'),
    content: Text('Error message'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('OK'),
      ),
    ],
  ),
);
```

## Form Validation

### Form Validation Pattern
```dart
final _formKey = GlobalKey<FormState>();

Form(
  key: _formKey,
  child: Column(
    children: [
      CustomTextField(
        label: 'Full Name',
        controller: _nameController,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Required';
          }
          return null;
        },
      ),
    ],
  ),
)

// Validate form
if (_formKey.currentState!.validate()) {
  // Form is valid
}
```

## Testing

### Unit Test Example
```dart
test('validateMobileNumber returns null for valid number', () {
  final result = Validators.validateMobileNumber('03001234567');
  expect(result, isNull);
});

test('validateMobileNumber returns error for invalid number', () {
  final result = Validators.validateMobileNumber('123');
  expect(result, isNotNull);
});
```

### Widget Test Example
```dart
testWidgets('Login button is enabled', (WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  
  expect(find.byType(CustomButton), findsOneWidget);
  expect(find.text('Sign In'), findsOneWidget);
});
```

## Performance Tips

### 1. Lazy Loading
```dart
// Load data only when needed
FutureBuilder<User?>(
  future: authService.getUserById(userId),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return CircularProgressIndicator();
    }
    return Text(snapshot.data?.fullName ?? 'Unknown');
  },
)
```

### 2. Efficient Rebuilds
```dart
// Use Consumer to rebuild only specific widgets
Consumer<AuthProvider>(
  builder: (context, authProvider, child) {
    return Text(authProvider.currentUser?.fullName ?? 'Guest');
  },
  child: ExpensiveWidget(), // Not rebuilt
)
```

### 3. Image Optimization
```dart
// Use cached images
Image.network(
  url,
  cacheHeight: 200,
  cacheWidth: 200,
)
```

## Debugging

### Print Debugging
```dart
print('Debug: $variable');
debugPrint('Debug: $variable'); // Better for large strings
```

### Logging
```dart
import 'dart:developer' as developer;

developer.log('Message', name: 'my.app.category');
```

### DevTools
```bash
flutter pub global activate devtools
devtools
```

## Code Style

### Naming Conventions
```dart
// Classes: PascalCase
class UserModel {}

// Variables: camelCase
String userName = 'Ahmed';

// Constants: camelCase
const int maxPasswordLength = 50;

// Private: _camelCase
String _privateVariable = 'value';
```

### Formatting
```dart
// Use dartfmt
dart format lib/

// Or in VS Code
Shift + Alt + F
```

## Common Patterns

### Singleton Pattern
```dart
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  
  factory DatabaseHelper() {
    return _instance;
  }
  
  DatabaseHelper._internal();
}
```

### Builder Pattern
```dart
class UserBuilder {
  String? _name;
  String? _mobile;
  
  UserBuilder setName(String name) {
    _name = name;
    return this;
  }
  
  User build() {
    return User(fullName: _name ?? '', mobileNumber: _mobile ?? '');
  }
}
```

## Troubleshooting

### Hot Reload Not Working
```bash
flutter run
# Press 'r' to hot reload
# Press 'R' to hot restart
```

### Build Cache Issues
```bash
flutter clean
flutter pub get
flutter run
```

### Database Issues
```dart
// Reset database
await DatabaseHelper().clearAllUsers();

// Or delete app and reinstall
```

## Best Practices

1. **Always validate input** before processing
2. **Use constants** for repeated values
3. **Handle errors gracefully** with user feedback
4. **Keep functions small** and focused
5. **Use meaningful names** for variables
6. **Add comments** for complex logic
7. **Test thoroughly** before deployment
8. **Follow Dart style guide**
9. **Use async/await** instead of callbacks
10. **Dispose resources** properly

## Resources

- [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- [Flutter Best Practices](https://flutter.dev/docs/testing/best-practices)
- [Provider Documentation](https://pub.dev/packages/provider)
- [SQLite Best Practices](https://www.sqlite.org/bestpractice.html)

---

**Last Updated**: June 1, 2026
**Version**: 1.0.0
