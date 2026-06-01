# Phase 2 Quick Reference Guide

## 🚀 Quick Start

### Run the App
```bash
cd chalo_chaly
flutter pub get
flutter run
```

### Test Phase 2 Features
1. Register as Driver or Passenger
2. View home screen with statistics
3. Check notifications
4. View profile
5. Test bottom navigation

---

## 📱 Screens Overview

### Driver Dashboard
- **Route**: `/driver-dashboard`
- **Tabs**: Home, Search, Posts, Profile
- **Home Features**: Post Ride button, statistics, notifications

### Passenger Dashboard
- **Route**: `/passenger-dashboard`
- **Tabs**: Home, Search, Requests, Profile
- **Home Features**: Search/Post buttons, statistics, notifications

### Profile Screen
- **Route**: `/profile`
- **Shows**: User info, registration date, rating, rides
- **Actions**: Edit (coming soon), Password (coming soon), Logout

### Notification Center
- **Route**: `/notifications`
- **Features**: List, mark read, delete, time formatting
- **Types**: 6 notification types supported

---

## 🔧 Key Services

### NotificationService
```dart
// Create notification
await notificationService.createNotification(
  userId: userId,
  title: 'Title',
  message: 'Message',
  type: 'ride_request',
);

// Get notifications
List<NotificationModel> notifications = 
  await notificationService.getNotifications(userId);

// Mark as read
await notificationService.markAsRead(notificationId);

// Get unread count
int count = await notificationService.getUnreadCount(userId);
```

### StatisticsService
```dart
// Initialize
await statisticsService.initializeUserStatistics(userId);

// Get statistics
UserStatistics? stats = 
  await statisticsService.getUserStatistics(userId);

// Update
await statisticsService.incrementActivePosts(userId);
await statisticsService.incrementCompletedTrips(userId);
await statisticsService.updateAverageRating(userId, 4.5);
```

---

## 📊 Providers

### NotificationProvider
```dart
// In widget
Consumer<NotificationProvider>(
  builder: (context, provider, _) {
    return Text('Unread: ${provider.unreadCount}');
  },
)

// In code
final provider = context.read<NotificationProvider>();
await provider.loadNotifications(userId);
await provider.markAsRead(notificationId);
```

### StatisticsProvider
```dart
// In widget
Consumer<StatisticsProvider>(
  builder: (context, provider, _) {
    return Text('Active: ${provider.activePosts}');
  },
)

// In code
final provider = context.read<StatisticsProvider>();
await provider.loadStatistics(userId);
await provider.incrementActivePosts(userId);
```

---

## 🗄️ Database Operations

### Insert Notification
```dart
final db = DatabaseHelper();
await db.insertNotification(notification);
```

### Get Notifications
```dart
List<NotificationModel> notifications = 
  await db.getNotificationsByUserId(userId);
```

### Mark as Read
```dart
await db.markNotificationAsRead(notificationId);
```

### Get Statistics
```dart
UserStatistics? stats = 
  await db.getUserStatistics(userId);
```

### Update Statistics
```dart
await db.updateUserStatistics(updatedStats);
```

---

## 🎨 UI Components

### Statistics Card
```dart
_buildStatCard(
  title: 'Active Rides',
  value: '5',
  icon: Icons.directions_car,
  color: AppColors.primaryBlue,
)
```

### Notification Card
```dart
_buildNotificationCard(
  context,
  notification,
  notificationProvider,
)
```

### Profile Item
```dart
_buildProfileItem(
  icon: Icons.phone,
  label: 'Mobile Number',
  value: user.mobileNumber,
)
```

---

## 🔄 Common Tasks

### Create a Notification
```dart
final notificationProvider = context.read<NotificationProvider>();
await notificationProvider.createNotification(
  userId: userId,
  title: 'New Ride Request',
  message: 'Ahmed requested a ride',
  type: 'ride_request',
);
```

### Load User Statistics
```dart
final statsProvider = context.read<StatisticsProvider>();
await statsProvider.loadStatistics(userId);
```

### Increment Active Posts
```dart
await statsProvider.incrementActivePosts(userId);
```

### Mark All Notifications as Read
```dart
await notificationProvider.markAllAsRead(userId);
```

### Navigate to Profile
```dart
Navigator.pushNamed(context, '/profile');
```

### Navigate to Notifications
```dart
Navigator.pushNamed(context, '/notifications');
```

---

## 📋 Notification Types

```dart
// Ride request from passenger
'ride_request'

// Passenger request from driver
'passenger_request'

// Ride/request accepted
'accepted'

// Ride/request rejected
'rejected'

// Booking confirmed
'confirmed'

// Trip completed
'completed'
```

---

## 🎯 Testing Scenarios

### Test 1: Dashboard Navigation
1. Login as driver
2. Verify driver dashboard appears
3. Click tabs to navigate
4. Verify all screens load

### Test 2: Notifications
1. Create a notification
2. Verify it appears in notification center
3. Mark as read
4. Verify unread count decreases
5. Delete notification
6. Verify it's removed

### Test 3: Statistics
1. Load statistics
2. Verify values display on home screen
3. Increment active posts
4. Verify value updates
5. Increment completed trips
6. Verify value updates

### Test 4: Profile
1. Navigate to profile
2. Verify all information displays
3. Click logout
4. Verify confirmation dialog
5. Confirm logout
6. Verify return to login

---

## 🔐 Role-Based Access

### Driver Can Access
- `/driver-dashboard`
- `/driver-home`
- `/profile`
- `/notifications`

### Passenger Can Access
- `/passenger-dashboard`
- `/passenger-home`
- `/profile`
- `/notifications`

### Both Can Access
- `/profile`
- `/notifications`

---

## 📊 Database Tables

### Notifications
- `id` - Unique identifier
- `user_id` - User who receives notification
- `title` - Notification title
- `message` - Notification message
- `type` - Notification type
- `is_read` - Read status (0/1)
- `created_at` - Creation timestamp
- `related_id` - Related ride/request ID
- `metadata` - Additional data (JSON)

### User Statistics
- `id` - Unique identifier
- `user_id` - User ID (unique)
- `active_posts` - Number of active posts
- `completed_trips` - Number of completed trips
- `created_at` - Creation timestamp
- `updated_at` - Last update timestamp
- `average_rating` - Average rating (0-5)
- `total_earnings` - Total earnings

---

## 🎨 Colors

```dart
AppColors.primaryBlue      // #1E88E5
AppColors.success          // #4CAF50
AppColors.error            // #E53935
AppColors.info             // #2196F3
AppColors.accentOrange     // #FF9800
AppColors.white            // #FFFFFF
AppColors.darkGrey         // #424242
AppColors.mediumGrey       // #757575
AppColors.lightGrey        // #BDBDBD
```

---

## 📱 Routes

```dart
'/driver-dashboard'    // Driver Dashboard
'/passenger-dashboard' // Passenger Dashboard
'/driver-home'         // Driver Home
'/passenger-home'      // Passenger Home
'/profile'             // Profile Screen
'/notifications'       // Notification Center
```

---

## 🔗 File Locations

### Models
- `lib/models/notification_model.dart`
- `lib/models/user_statistics_model.dart`

### Services
- `lib/services/notification_service.dart`
- `lib/services/statistics_service.dart`

### Providers
- `lib/providers/notification_provider.dart`
- `lib/providers/statistics_provider.dart`

### Screens
- `lib/screens/driver_home_screen.dart`
- `lib/screens/passenger_home_screen.dart`
- `lib/screens/profile_screen.dart`
- `lib/screens/notification_center_screen.dart`

### Updated Files
- `lib/database/database_helper.dart`
- `lib/screens/driver_dashboard_screen.dart`
- `lib/screens/passenger_dashboard_screen.dart`
- `lib/main.dart`

---

## 💡 Tips

1. **Always initialize statistics** when user registers
2. **Use providers** for state management
3. **Check user role** before showing screens
4. **Format times** using the provided method
5. **Use color codes** for notification types
6. **Test on multiple devices** for responsiveness
7. **Check database** for data persistence
8. **Use loading states** for async operations

---

## 🐛 Troubleshooting

### Notifications not showing
- Check if user ID is correct
- Verify notification was created
- Check database for records

### Statistics not updating
- Verify statistics were initialized
- Check if user ID matches
- Verify database update

### Navigation not working
- Check route names
- Verify user is logged in
- Check role-based access

### UI not displaying
- Check if providers are initialized
- Verify data is loaded
- Check for null values

---

## 📞 Quick Help

**Q: How do I create a notification?**
A: Use `NotificationProvider.createNotification()`

**Q: How do I load statistics?**
A: Use `StatisticsProvider.loadStatistics(userId)`

**Q: How do I navigate to profile?**
A: Use `Navigator.pushNamed(context, '/profile')`

**Q: How do I check unread notifications?**
A: Use `NotificationProvider.unreadCount`

**Q: How do I mark all as read?**
A: Use `NotificationProvider.markAllAsRead(userId)`

---

## 📚 Documentation Files

- `PHASE_2_DOCUMENTATION.md` - Complete documentation
- `PHASE_2_SUMMARY.md` - Phase 2 summary
- `PHASE_2_QUICK_REFERENCE.md` - This file

---

**Last Updated**: June 1, 2026
**Version**: 2.0.0
