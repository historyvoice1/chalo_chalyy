# Phase 3 - Quick Reference Guide

## 🚀 Quick Start

### Run the App
```bash
cd chalo_chaly
flutter pub get
flutter run
```

---

## 📱 Screen Navigation Map

### Driver Flow
```
Driver Dashboard
├── Home Tab
│   └── "Post Ride" → PostRideScreen (/post-ride)
├── Search Tab → SearchPassengersScreen (/search-passengers)
├── My Posts Tab → Coming Soon
└── Profile Tab → ProfileScreen (/profile)
```

### Passenger Flow
```
Passenger Dashboard
├── Home Tab
│   ├── "Search Ride" → SearchRidesScreen (/search-rides)
│   └── "Post Travel Request" → PostTravelRequestScreen (/post-travel-request)
├── Search Tab → SearchRidesScreen (/search-rides)
├── My Requests Tab → Coming Soon
└── Profile Tab → ProfileScreen (/profile)
```

---

## 🗂️ Key Files Reference

### Models
| File | Purpose |
|------|---------|
| `ride_post_model.dart` | Driver ride post data structure |
| `passenger_request_model.dart` | Passenger request data structure |
| `city_model.dart` | City data structure |

### Services
| File | Purpose |
|------|---------|
| `ride_service.dart` | Business logic for rides/requests/cities |

### Providers
| File | Purpose |
|------|---------|
| `ride_provider.dart` | State management for Phase 3 features |

### Screens
| File | Purpose |
|------|---------|
| `post_ride_screen.dart` | Driver posts a ride |
| `search_rides_screen.dart` | Passenger searches for rides |
| `post_travel_request_screen.dart` | Passenger posts travel request |
| `search_passengers_screen.dart` | Driver searches for passengers |

### Widgets
| File | Purpose |
|------|---------|
| `city_dropdown.dart` | Reusable searchable city selector |

---

## 🔧 Common Tasks

### Add a New City
```dart
// In database_helper.dart, add to _insertDefaultCities()
await db.insert('cities', {
  'id': uuid.v4(),
  'city_name': 'New City',
  'province': 'Province Name',
  'latitude': 0.0,
  'longitude': 0.0,
});
```

### Change Date Restriction (from 3 days)
```dart
// In ride_service.dart, update _isValidTravelDate()
final maxDate = now.add(const Duration(days: 7)); // Change to 7 days
```

### Change Auto-Expiry Duration (from 72 hours)
```dart
// In ride_service.dart, update postRide() and postPassengerRequest()
final expiresAt = travelDate.add(const Duration(hours: 48)); // Change to 48 hours
```

---

## 🎨 UI Components

### Colors
```dart
AppColors.primaryBlue    // #2196F3
AppColors.success        // #4CAF50
AppColors.error          // #F44336
AppColors.warning        // #FF9800
AppColors.info           // #03A9F4
```

### Widgets
```dart
// City Dropdown
CityDropdown(
  label: 'From City',
  cities: cities,
  selectedCity: selectedCity,
  onCitySelected: (city) { },
)

// Custom Button
CustomButton(
  text: 'Submit',
  onPressed: () { },
  icon: Icons.check,
  isLoading: false,
)

// Custom Text Field
CustomTextField(
  label: 'Label',
  controller: controller,
  prefixIcon: Icons.person,
)
```

---

## 🔍 Search Logic

### Exact Route Matching
```dart
// Only shows results where BOTH cities match exactly
Search: Peshawar → Islamabad
✅ Shows: Peshawar → Islamabad
❌ Hides: Peshawar → Rawalpindi
❌ Hides: Mardan → Islamabad
```

### Date Restriction
```dart
// Only allows dates within next 3 days
Today: June 1
✅ Allowed: June 1, 2, 3
❌ Blocked: June 4+
```

### Auto-Expiry
```dart
// Posts expire 72 hours after travel date
Travel Date: June 1, 10:00 AM
Expires At: June 4, 10:00 AM
Status: 'active' → 'expired'
```

---

## 📊 Database Queries

### Search Rides by Route
```sql
SELECT * FROM ride_posts 
WHERE from_city = ? 
  AND to_city = ? 
  AND status = 'active'
  AND expires_at > ?
ORDER BY travel_date ASC
```

### Search Passenger Requests by Route
```sql
SELECT * FROM passenger_requests 
WHERE from_city = ? 
  AND to_city = ? 
  AND status = 'active'
  AND expires_at > ?
ORDER BY travel_date ASC
```

### Get All Cities
```sql
SELECT * FROM cities 
ORDER BY city_name ASC
```

---

## 🐛 Common Issues & Solutions

### Issue: Cities not loading
**Solution:** Check if `initializeCities()` is called in `initState()`
```dart
@override
void initState() {
  super.initState();
  context.read<RideProvider>().initializeCities();
}
```

### Issue: Date picker shows all dates
**Solution:** Use `getAvailableDates()` to restrict dates
```dart
final availableDates = rideProvider.getAvailableDates();
await showDatePicker(
  firstDate: availableDates[0],
  lastDate: availableDates.last,
);
```

### Issue: Search returns no results
**Solution:** Check if cities match exactly (case-sensitive)
```dart
// Make sure city names match database exactly
'Peshawar' ✅
'peshawar' ❌
'PESHAWAR' ❌
```

### Issue: Expired posts still showing
**Solution:** Check if filtering by status and expiresAt
```dart
rides.where((ride) => ride.isActive).toList()
```

---

## 🧪 Testing Commands

### Run Tests
```bash
flutter test
```

### Check for Issues
```bash
flutter analyze
```

### Format Code
```bash
flutter format .
```

---

## 📦 Dependencies Used

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.0          # State management
  sqflite: ^2.0.0           # Local database
  path: ^1.8.0              # Path utilities
  intl: ^0.18.0             # Date formatting
  uuid: ^3.0.0              # UUID generation
  crypto: ^3.0.0            # Password hashing
```

---

## 🔐 Security Notes

1. **Password Hashing:** SHA256 (Phase 1)
2. **Mobile Numbers:** Stored as plain text (consider encryption in production)
3. **User IDs:** UUID v4 for uniqueness
4. **SQL Injection:** Protected by parameterized queries

---

## 📈 Performance Tips

1. **Use Indexes:** All search queries use indexed columns
2. **Limit Results:** Consider adding pagination for large result sets
3. **Cache Cities:** Cities are loaded once and cached in provider
4. **Lazy Loading:** Use `ListView.builder` for long lists

---

## 🎯 Next Steps (Phase 4)

1. Implement booking confirmation workflow
2. Add seat reservation system
3. Create My Posts screen with edit/delete
4. Add payment integration
5. Implement rating system
6. Add chat/messaging
7. Real-time notifications
8. Background auto-expiry task

---

## 📞 Support

For issues or questions:
1. Check `PHASE_3_COMPLETION_SUMMARY.md` for detailed documentation
2. Review `DATABASE_SCHEMA.md` for database structure
3. Check `DEVELOPER_GUIDE.md` for general development guidelines

---

**Last Updated:** June 1, 2026
**Phase:** 3.0
**Status:** ✅ Complete
