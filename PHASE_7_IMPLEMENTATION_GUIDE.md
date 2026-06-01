# Phase 7 Implementation Guide - Complete Reference

**For:** Developers implementing Phase 7 features  
**Date:** June 1, 2026  
**Estimated Time:** 6-8 weeks

---

## 🎯 Implementation Status

### ✅ Completed
- [x] All 7 models created
- [x] User model updated with new fields
- [x] OTP Service created
- [x] Implementation documentation

### ⏸️ Pending
- [ ] 5 remaining services
- [ ] 6 providers
- [ ] Database updates (version 3 → 4)
- [ ] 10+ UI screens
- [ ] Integration testing

---

## 📋 Complete Implementation Checklist

### Step 1: Create Remaining Services (5 files)

#### 1.1 Blocking Service
**File:** `lib/services/blocking_service.dart`

**Key Methods:**
```dart
class BlockingService {
  // Block a user
  Future<Map<String, dynamic>> blockUser({
    required String blockerId,
    required String blockedUserId,
  });
  
  // Unblock a user
  Future<Map<String, dynamic>> unblockUser({
    required String blockerId,
    required String blockedUserId,
  });
  
  // Check if user is blocked
  Future<bool> isUserBlocked(String blockerId, String blockedUserId);
  
  // Get blocked users list
  Future<List<BlockedUser>> getBlockedUsers(String userId);
  
  // Check if can interact (not blocked)
  Future<bool> canInteract(String userId1, String userId2);
}
```

**Business Logic:**
- Prevent self-blocking
- Check for existing block
- Filter blocked users from searches
- Prevent booking requests from blocked users

---

#### 1.2 Route Service
**File:** `lib/services/route_service.dart`

**Key Methods:**
```dart
class RouteService {
  // Save favorite route
  Future<Map<String, dynamic>> saveRoute({
    required String userId,
    required String fromCity,
    required String toCity,
  });
  
  // Remove favorite route
  Future<Map<String, dynamic>> removeRoute(String routeId);
  
  // Get saved routes
  Future<List<SavedRoute>> getSavedRoutes(String userId);
  
  // Add recent search
  Future<void> addRecentSearch({
    required String userId,
    required String fromCity,
    required String toCity,
  });
  
  // Get recent searches (last 10)
  Future<List<RecentSearch>> getRecentSearches(String userId);
  
  // Clear recent searches
  Future<void> clearRecentSearches(String userId);
}
```

**Business Logic:**
- Limit recent searches to 10
- Auto-delete searches older than 30 days
- Prevent duplicate saved routes
- Sort by most recent

---

#### 1.3 Emergency Contact Service
**File:** `lib/services/emergency_contact_service.dart`

**Key Methods:**
```dart
class EmergencyContactService {
  // Add emergency contact (max 3)
  Future<Map<String, dynamic>> addContact({
    required String userId,
    required String contactName,
    required String contactNumber,
    required String relationship,
  });
  
  // Update contact
  Future<Map<String, dynamic>> updateContact(EmergencyContact contact);
  
  // Remove contact
  Future<Map<String, dynamic>> removeContact(String contactId);
  
  // Get all contacts
  Future<List<EmergencyContact>> getContacts(String userId);
  
  // Validate contact limit
  Future<bool> canAddContact(String userId);
}
```

**Business Logic:**
- Maximum 3 contacts per user
- Validate phone number format
- Prevent duplicate contacts

---

#### 1.4 Photo Service
**File:** `lib/services/photo_service.dart`

**Key Methods:**
```dart
class PhotoService {
  // Upload profile photo
  Future<Map<String, dynamic>> uploadProfilePhoto({
    required String userId,
    required File imageFile,
  });
  
  // Remove profile photo
  Future<Map<String, dynamic>> removeProfilePhoto(String userId);
  
  // Upload vehicle photo
  Future<Map<String, dynamic>> uploadVehiclePhoto({
    required String driverId,
    required File imageFile,
    required String imageType,
  });
  
  // Remove vehicle photo
  Future<Map<String, dynamic>> removeVehiclePhoto(String photoId);
  
  // Get vehicle photos
  Future<List<VehiclePhoto>> getVehiclePhotos(String driverId);
  
  // Compress image
  Future<File> compressImage(File imageFile);
  
  // Validate image
  bool validateImage(File imageFile);
}
```

**Business Logic:**
- Maximum file size: 5MB
- Supported formats: JPG, PNG
- Image compression before upload
- Store locally or upload to cloud
- Minimum 2 vehicle photos for drivers

---

#### 1.5 Account Service
**File:** `lib/services/account_service.dart`

**Key Methods:**
```dart
class AccountService {
  // Change password
  Future<Map<String, dynamic>> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });
  
  // Reset password (after OTP verification)
  Future<Map<String, dynamic>> resetPassword({
    required String mobileNumber,
    required String newPassword,
  });
  
  // Deactivate account
  Future<Map<String, dynamic>> deactivateAccount({
    required String userId,
    required String password,
  });
  
  // Reactivate account
  Future<Map<String, dynamic>> reactivateAccount(String userId);
  
  // Delete account permanently
  Future<Map<String, dynamic>> deleteAccount({
    required String userId,
    required String password,
  });
  
  // Verify password
  Future<bool> verifyPassword(String userId, String password);
}
```

**Business Logic:**
- Verify current password before change
- Password must be minimum 8 characters
- Deactivation is reversible
- Deletion is permanent
- Delete all user data except completed bookings

---

### Step 2: Create Providers (6 files)

All providers follow the same pattern:

```dart
class XxxProvider extends ChangeNotifier {
  final XxxService _service = XxxService();
  
  bool _isLoading = false;
  String? _errorMessage;
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Provider methods that call service methods
  // and update state with notifyListeners()
}
```

**Files to Create:**
1. `lib/providers/otp_provider.dart`
2. `lib/providers/blocking_provider.dart`
3. `lib/providers/route_provider.dart`
4. `lib/providers/emergency_contact_provider.dart`
5. `lib/providers/photo_provider.dart`
6. `lib/providers/account_provider.dart`

---

### Step 3: Update Database (database_helper.dart)

#### 3.1 Update Database Version
```dart
// In app_constants.dart
static const int databaseVersion = 4; // Change from 3 to 4
```

#### 3.2 Add New Tables in _onUpgrade

```dart
if (oldVersion < 4) {
  // OTPs table
  await db.execute('''
    CREATE TABLE IF NOT EXISTS otps (
      id TEXT PRIMARY KEY,
      mobile_number TEXT NOT NULL,
      otp_code TEXT NOT NULL,
      created_at TEXT,
      expires_at TEXT,
      is_verified INTEGER DEFAULT 0,
      purpose TEXT DEFAULT 'password_reset'
    )
  ''');
  
  await db.execute('CREATE INDEX idx_otps_mobile ON otps(mobile_number)');
  await db.execute('CREATE INDEX idx_otps_expires ON otps(expires_at)');
  
  // Blocked Users table
  await db.execute('''
    CREATE TABLE IF NOT EXISTS blocked_users (
      id TEXT PRIMARY KEY,
      blocker_id TEXT NOT NULL,
      blocked_user_id TEXT NOT NULL,
      created_at TEXT,
      FOREIGN KEY (blocker_id) REFERENCES users(id),
      FOREIGN KEY (blocked_user_id) REFERENCES users(id),
      UNIQUE(blocker_id, blocked_user_id)
    )
  ''');
  
  await db.execute('CREATE INDEX idx_blocked_blocker ON blocked_users(blocker_id)');
  await db.execute('CREATE INDEX idx_blocked_user ON blocked_users(blocked_user_id)');
  
  // Saved Routes table
  await db.execute('''
    CREATE TABLE IF NOT EXISTS saved_routes (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      from_city TEXT NOT NULL,
      to_city TEXT NOT NULL,
      created_at TEXT,
      FOREIGN KEY (user_id) REFERENCES users(id),
      UNIQUE(user_id, from_city, to_city)
    )
  ''');
  
  await db.execute('CREATE INDEX idx_saved_user ON saved_routes(user_id)');
  
  // Recent Searches table
  await db.execute('''
    CREATE TABLE IF NOT EXISTS recent_searches (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      from_city TEXT NOT NULL,
      to_city TEXT NOT NULL,
      searched_at TEXT,
      FOREIGN KEY (user_id) REFERENCES users(id)
    )
  ''');
  
  await db.execute('CREATE INDEX idx_recent_user ON recent_searches(user_id)');
  await db.execute('CREATE INDEX idx_recent_date ON recent_searches(searched_at)');
  
  // Emergency Contacts table
  await db.execute('''
    CREATE TABLE IF NOT EXISTS emergency_contacts (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      contact_name TEXT NOT NULL,
      contact_number TEXT NOT NULL,
      relationship TEXT NOT NULL,
      created_at TEXT,
      FOREIGN KEY (user_id) REFERENCES users(id)
    )
  ''');
  
  await db.execute('CREATE INDEX idx_emergency_user ON emergency_contacts(user_id)');
  
  // Vehicle Photos table
  await db.execute('''
    CREATE TABLE IF NOT EXISTS vehicle_photos (
      id TEXT PRIMARY KEY,
      driver_id TEXT NOT NULL,
      image_url TEXT NOT NULL,
      image_type TEXT NOT NULL,
      uploaded_at TEXT,
      FOREIGN KEY (driver_id) REFERENCES users(id)
    )
  ''');
  
  await db.execute('CREATE INDEX idx_vehicle_photos_driver ON vehicle_photos(driver_id)');
  
  // Update users table
  await db.execute('ALTER TABLE users ADD COLUMN verification_status TEXT');
  await db.execute('ALTER TABLE users ADD COLUMN is_deactivated INTEGER DEFAULT 0');
  
  // Update ride_posts table for fare matrix
  await db.execute('ALTER TABLE ride_posts ADD COLUMN one_seat_fare INTEGER');
  await db.execute('ALTER TABLE ride_posts ADD COLUMN two_seats_fare INTEGER');
  await db.execute('ALTER TABLE ride_posts ADD COLUMN three_seats_fare INTEGER');
  await db.execute('ALTER TABLE ride_posts ADD COLUMN four_seats_fare INTEGER');
  await db.execute('ALTER TABLE ride_posts ADD COLUMN five_seats_fare INTEGER');
}
```

#### 3.3 Add Database Methods

Add methods for each new table (insert, get, update, delete).

**Example for OTPs:**
```dart
// OTP Operations
Future<String> insertOTP(OTP otp) async { }
Future<OTP?> getLatestOTPByMobile(String mobile, String purpose) async { }
Future<List<OTP>> getRecentOTPsByMobile(String mobile, DateTime since) async { }
Future<int> updateOTP(OTP otp) async { }
Future<void> invalidateOTPsByMobile(String mobile, String purpose) async { }
Future<void> deleteExpiredOTPs() async { }
```

Repeat for all new tables.

---

### Step 4: Create UI Screens (10+ files)

#### 4.1 Password Recovery Flow

**ForgotPasswordScreen**
- Input: Mobile number
- Button: Send OTP
- Navigate to VerifyOTPScreen

**VerifyOTPScreen**
- Input: 6-digit OTP
- Timer: 5 minutes countdown
- Button: Verify OTP
- Button: Resend OTP
- Navigate to ResetPasswordScreen

**ResetPasswordScreen**
- Input: New password
- Input: Confirm password
- Button: Reset Password
- Navigate to Login

**ChangePasswordScreen** (for logged-in users)
- Input: Current password
- Input: New password
- Input: Confirm password
- Button: Change Password

---

#### 4.2 Photo Upload Screens

**UploadProfilePhotoScreen**
- Button: Take Photo (Camera)
- Button: Choose from Gallery
- Image Cropper
- Button: Upload
- Button: Remove Photo

**UploadVehiclePhotosScreen**
- Section: Front View (required)
- Section: Side View (required)
- Section: Interior View (optional)
- Gallery view of uploaded photos
- Button: Add Photo
- Button: Remove Photo

---

#### 4.3 User Management Screens

**BlockedUsersScreen**
- List of blocked users
- Button: Unblock (per user)
- Empty state: "No blocked users"

**EmergencyContactsScreen**
- List of contacts (max 3)
- Button: Add Contact
- Button: Edit Contact
- Button: Remove Contact
- Form: Name, Number, Relationship

**AccountSettingsScreen**
- Button: Change Password
- Button: Emergency Contacts
- Button: Blocked Users
- Button: Deactivate Account
- Button: Delete Account

---

#### 4.4 Legal Screens

**PrivacyPolicyScreen**
- Scrollable content
- Sections with headers
- Last updated date
- Back button

**TermsConditionsScreen**
- Scrollable content
- Sections with headers
- Last updated date
- Back button

---

### Step 5: Update Existing Screens

#### 5.1 Login Screen
- Add "Forgot Password?" button
- Navigate to ForgotPasswordScreen

#### 5.2 Register Screen
- Add Terms & Conditions checkbox
- Link to TermsConditionsScreen
- Disable register button until checked

#### 5.3 Profile Screen
- Display profile photo
- Button: Upload/Change Photo
- Display verification badge (drivers)
- Button: Account Settings

#### 5.4 Search Screens
- Add filter button
- Filter dialog with options
- Apply filters to results
- Show filter count badge
- Display recent searches
- Display favorite routes

#### 5.5 Ride Cards
- Display driver photo
- Display verification badge
- Display vehicle photos (thumbnail)
- Display fare matrix table
- Show savings percentage

---

### Step 6: Implement Search Filters

**Create SearchFilters class:**
```dart
class SearchFilters {
  bool verifiedOnly;
  bool acOnly;
  String sortBy;
  int? minSeats;
  int? maxSeats;
  String? timeRange;
  
  List<RidePost> applyFilters(List<RidePost> posts) {
    var filtered = posts;
    
    if (verifiedOnly) {
      filtered = filtered.where((p) => p.isVerified).toList();
    }
    
    if (acOnly) {
      filtered = filtered.where((p) => p.acAvailable).toList();
    }
    
    if (minSeats != null) {
      filtered = filtered.where((p) => p.availableSeats >= minSeats!).toList();
    }
    
    // Apply sorting
    if (sortBy == 'rating') {
      filtered.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    } else if (sortBy == 'fare_low') {
      filtered.sort((a, b) => a.oneSeatFare.compareTo(b.oneSeatFare));
    } else if (sortBy == 'fare_high') {
      filtered.sort((a, b) => b.oneSeatFare.compareTo(a.oneSeatFare));
    }
    
    return filtered;
  }
}
```

---

### Step 7: Implement Fare Matrix

**Update RidePost model:**
```dart
class RidePost {
  // ... existing fields
  final int oneSeatFare;
  final int twoSeatsFare;
  final int threeSeatsFare;
  final int fourSeatsFare;
  final int fiveSeatsFare;
  
  int getFarePerSeat(int seatCount) {
    switch (seatCount) {
      case 1: return oneSeatFare;
      case 2: return twoSeatsFare;
      case 3: return threeSeatsFare;
      case 4: return fourSeatsFare;
      case 5: return fiveSeatsFare;
      default: return oneSeatFare;
    }
  }
  
  int getTotalFare(int seatCount) {
    return getFarePerSeat(seatCount) * seatCount;
  }
}
```

**Display Fare Matrix Widget:**
```dart
class FareMatrixWidget extends StatelessWidget {
  final RidePost ridePost;
  final int selectedSeats;
  
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Text('Fare Matrix'),
          for (int i = 1; i <= 5; i++)
            _buildFareRow(i),
        ],
      ),
    );
  }
  
  Widget _buildFareRow(int seats) {
    final farePerSeat = ridePost.getFarePerSeat(seats);
    final total = ridePost.getTotalFare(seats);
    final isSelected = seats == selectedSeats;
    
    return Container(
      color: isSelected ? Colors.blue[50] : null,
      child: Row(
        children: [
          Text('$seats Seat${seats > 1 ? 's' : ''}'),
          Text('Rs $farePerSeat per seat'),
          Text('Total: Rs $total'),
          if (seats > 1) Text('Save ${_getDiscount(seats)}%'),
        ],
      ),
    );
  }
}
```

---

### Step 8: Update Main.dart

Add new providers:
```dart
MultiProvider(
  providers: [
    // ... existing providers
    ChangeNotifierProvider(create: (_) => OTPProvider()),
    ChangeNotifierProvider(create: (_) => BlockingProvider()),
    ChangeNotifierProvider(create: (_) => RouteProvider()),
    ChangeNotifierProvider(create: (_) => EmergencyContactProvider()),
    ChangeNotifierProvider(create: (_) => PhotoProvider()),
    ChangeNotifierProvider(create: (_) => AccountProvider()),
  ],
  // ...
)
```

Add new routes:
```dart
routes: {
  // ... existing routes
  '/forgot-password': (context) => ForgotPasswordScreen(),
  '/verify-otp': (context) => VerifyOTPScreen(),
  '/reset-password': (context) => ResetPasswordScreen(),
  '/change-password': (context) => ChangePasswordScreen(),
  '/upload-profile-photo': (context) => UploadProfilePhotoScreen(),
  '/upload-vehicle-photos': (context) => UploadVehiclePhotosScreen(),
  '/blocked-users': (context) => BlockedUsersScreen(),
  '/emergency-contacts': (context) => EmergencyContactsScreen(),
  '/privacy-policy': (context) => PrivacyPolicyScreen(),
  '/terms-conditions': (context) => TermsConditionsScreen(),
  '/account-settings': (context) => AccountSettingsScreen(),
}
```

---

### Step 9: Testing Checklist

#### Password Recovery
- [ ] Generate OTP
- [ ] Verify OTP
- [ ] OTP expiry after 5 minutes
- [ ] Rate limiting (max 3 per hour)
- [ ] Reset password
- [ ] Change password

#### Photo Upload
- [ ] Upload profile photo
- [ ] Remove profile photo
- [ ] Upload vehicle photos
- [ ] Remove vehicle photos
- [ ] Image compression
- [ ] Display photos on cards

#### User Blocking
- [ ] Block user
- [ ] Unblock user
- [ ] Blocked users hidden from search
- [ ] Cannot send booking to blocked user
- [ ] View blocked users list

#### Search & Routes
- [ ] Apply filters
- [ ] Multiple filters simultaneously
- [ ] Save favorite route
- [ ] Remove favorite route
- [ ] Recent searches (last 10)
- [ ] Clear recent searches

#### Emergency Contacts
- [ ] Add contact (max 3)
- [ ] Edit contact
- [ ] Remove contact
- [ ] Validate phone number

#### Account Management
- [ ] Deactivate account
- [ ] Reactivate account
- [ ] Delete account permanently
- [ ] Password verification

#### Fare Matrix
- [ ] Display fare matrix
- [ ] Calculate total fare
- [ ] Show savings percentage
- [ ] Update booking with correct fare

---

## 📊 Estimated Timeline

### Week 1-2: Services & Providers
- Create all 5 remaining services
- Create all 6 providers
- Unit testing

### Week 3-4: Database & Backend
- Update database to version 4
- Add all database methods
- Test migrations
- Integration testing

### Week 5-6: UI Screens (Part 1)
- Password recovery flow (4 screens)
- Photo upload screens (2 screens)
- User management screens (3 screens)

### Week 7-8: UI Screens (Part 2)
- Legal screens (2 screens)
- Update existing screens
- Implement filters
- Implement fare matrix

### Week 9: Testing & Polish
- End-to-end testing
- Bug fixes
- UI/UX improvements
- Performance optimization

---

## 🎯 Success Criteria

- [ ] All 14 features fully implemented
- [ ] All database tables created
- [ ] All services working
- [ ] All UI screens complete
- [ ] No critical bugs
- [ ] Performance acceptable
- [ ] Security measures in place
- [ ] Documentation complete

---

## 📝 Notes

1. **Image Storage:** Decide between local storage vs cloud (Firebase Storage, AWS S3)
2. **SMS Gateway:** Integrate SMS service for OTP (Twilio, AWS SNS, local provider)
3. **Privacy Policy:** Get legal review before production
4. **Terms & Conditions:** Get legal review before production
5. **Super Admin:** Create first super admin manually in database
6. **Testing:** Test on real devices for photo upload and camera features

---

**Last Updated:** June 1, 2026  
**Status:** Implementation Guide Complete  
**Ready for:** Development Team

