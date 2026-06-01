# Phase 4 - Quick Reference Guide

## 🚀 Quick Start

### Run the App
```bash
cd chalo_chaly
flutter pub get
flutter run
```

**Note:** Database will automatically upgrade from version 1 to 2 on first run.

---

## 📱 New Screen Navigation

### Driver Flow
```
Driver Home
├── "Post Ride" → PostRideScreen
├── "View Booking Requests" → DriverRequestsScreen (/driver-requests)
└── Search Tab → SearchPassengersScreen
    └── "Offer Ride" → Creates booking
```

### Passenger Flow
```
Passenger Home
├── "Search Ride" → SearchRidesScreen
│   └── "Request Seat" → Seat selection dialog → Creates booking
├── "Post Travel Request" → PostTravelRequestScreen
├── "Pending Confirmations" → PassengerConfirmationsScreen (/passenger-confirmations)
└── Search Tab → SearchRidesScreen
```

---

## 🔄 Booking Workflow

### Status Flow
```
pending → accepted → confirmed → completed
   ↓         ↓
rejected  cancelled
```

### Double Confirmation Steps
1. **Passenger requests** → Status: `pending`
2. **Driver accepts** → Status: `accepted` (no phone numbers yet)
3. **Passenger confirms** → Status: `confirmed` (phone numbers revealed)

---

## 🗂️ Key Files Reference

### Models
| File | Purpose |
|------|---------|
| `booking_model.dart` | Booking data structure with all statuses |

### Services
| File | Purpose |
|------|---------|
| `booking_service.dart` | All booking business logic |

### Providers
| File | Purpose |
|------|---------|
| `booking_provider.dart` | Booking state management |

### Screens
| File | Purpose |
|------|---------|
| `driver_requests_screen.dart` | Driver views/manages booking requests |
| `passenger_confirmations_screen.dart` | Passenger confirms accepted bookings |

---

## 🔧 Common Tasks

### Create a Booking (Passenger → Driver)
```dart
final result = await bookingProvider.requestSeat(
  passengerId: passengerId,
  driverId: driverId,
  ridePostId: ridePostId,
  requestedSeats: 2,
  passengerName: 'John Doe',
  route: 'Peshawar → Islamabad',
);
```

### Accept a Booking (Driver)
```dart
final result = await bookingProvider.acceptBooking(
  bookingId: bookingId,
  driverName: 'Driver Name',
);
```

### Confirm a Booking (Passenger)
```dart
final result = await bookingProvider.confirmBooking(
  bookingId: bookingId,
  passengerName: 'Passenger Name',
);
// Returns driver contact details
```

### Reject a Booking (Driver)
```dart
final result = await bookingProvider.rejectBooking(
  bookingId: bookingId,
  driverName: 'Driver Name',
);
```

### Cancel a Booking (Passenger)
```dart
final result = await bookingProvider.cancelBooking(
  bookingId: bookingId,
  passengerName: 'Passenger Name',
);
```

---

## 📊 Database Queries

### Get Pending Bookings for Driver
```sql
SELECT * FROM bookings 
WHERE driver_id = ? AND status = 'pending'
ORDER BY created_at DESC
```

### Get Accepted Bookings for Passenger
```sql
SELECT * FROM bookings 
WHERE passenger_id = ? AND status = 'accepted'
ORDER BY created_at DESC
```

### Get Confirmed Bookings by Ride
```sql
SELECT * FROM bookings 
WHERE ride_post_id = ? AND status = 'confirmed'
ORDER BY confirmed_at DESC
```

### Check for Existing Booking
```sql
SELECT * FROM bookings 
WHERE ride_post_id = ? AND passenger_id = ?
ORDER BY created_at DESC LIMIT 1
```

---

## 🎨 UI Components

### Booking Status Colors
```dart
'pending'   → AppColors.warning (Orange)
'accepted'  → AppColors.success (Green)
'rejected'  → AppColors.error (Red)
'confirmed' → AppColors.success (Green)
'cancelled' → AppColors.error (Red)
```

### Status Badges
```dart
Container(
  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  decoration: BoxDecoration(
    color: statusColor.withOpacity(0.1),
    borderRadius: BorderRadius.circular(20),
  ),
  child: Text(status),
)
```

---

## 🔔 Notification Types

| Type | Recipient | Trigger |
|------|-----------|---------|
| `booking_request` | Driver | Passenger requests seat |
| `ride_offer` | Passenger | Driver offers ride |
| `booking_accepted` | Passenger | Driver accepts request |
| `booking_rejected` | Passenger | Driver rejects request |
| `passenger_confirmed` | Driver | Passenger confirms booking |
| `booking_cancelled` | Driver | Passenger cancels booking |
| `ride_full` | Driver | All seats booked |

---

## 🐛 Common Issues & Solutions

### Issue: Bookings not showing
**Solution:** Check if user is logged in and provider is initialized
```dart
@override
void initState() {
  super.initState();
  final authProvider = context.read<AuthProvider>();
  if (authProvider.currentUser != null) {
    context.read<BookingProvider>().loadPendingDriverBookings(
      authProvider.currentUser!.id!,
    );
  }
}
```

### Issue: Seats not reducing after confirmation
**Solution:** Check if ride_post_id is set in booking
```dart
if (booking.ridePostId != null) {
  final ridePost = await _databaseHelper.getRidePostById(booking.ridePostId!);
  // Update seats
}
```

### Issue: Phone numbers not showing
**Solution:** Ensure booking status is 'confirmed'
```dart
if (booking.isConfirmed) {
  // Show phone numbers
}
```

### Issue: Database upgrade not working
**Solution:** Uninstall app and reinstall, or manually increment version
```dart
// In app_constants.dart
static const int databaseVersion = 2;
```

---

## 🧪 Testing Scenarios

### Test Double Confirmation
1. Passenger requests 2 seats
2. Driver accepts (check status = 'accepted')
3. Verify phone numbers NOT visible yet
4. Passenger confirms (check status = 'confirmed')
5. Verify phone numbers visible to both

### Test Seat Management
1. Create ride with 5 seats
2. Passenger 1 books 2 seats → 3 remaining
3. Passenger 2 books 3 seats → 0 remaining
4. Verify ride status = 'full'
5. Verify ride hidden from search

### Test Auto-Delete
1. Create ride with 2 seats
2. Have 2 passengers book 1 seat each
3. Confirm both bookings
4. Wait 5 minutes
5. Verify ride status = 'completed'
6. Verify ride not in search results

### Test Rejection
1. Passenger requests seat
2. Driver rejects
3. Verify status = 'rejected'
4. Verify passenger receives notification
5. Verify seats unchanged

### Test Cancellation
1. Passenger requests seat
2. Driver accepts
3. Passenger cancels
4. Verify status = 'cancelled'
5. Verify driver receives notification
6. Verify seats unchanged

---

## 📈 Performance Tips

1. **Use Indexes:** All booking queries use indexed columns
2. **Limit Results:** Use pagination for large booking lists
3. **Cache Bookings:** Load once and update on changes
4. **Lazy Loading:** Use `ListView.builder` for long lists
5. **Optimize Queries:** Use specific status filters

---

## 🔐 Security Checklist

- ✅ Phone numbers hidden until confirmation
- ✅ User authentication required for all actions
- ✅ Role-based access (driver/passenger)
- ✅ Duplicate booking prevention
- ✅ Status validation before actions
- ✅ Foreign key constraints
- ✅ Transaction safety

---

## 🎯 Next Steps (Phase 5)

1. Payment integration (JazzCash, EasyPaisa)
2. Rating system (5-star ratings)
3. Reviews and feedback
4. Chat/messaging between driver and passenger
5. Live location tracking
6. Trip history
7. Favorites system
8. Recurring rides

---

## 📞 Support

For issues or questions:
1. Check `PHASE_4_COMPLETION_SUMMARY.md` for detailed documentation
2. Review `DATABASE_SCHEMA.md` for database structure
3. Check `DEVELOPER_GUIDE.md` for general guidelines

---

**Last Updated:** June 1, 2026
**Phase:** 4.0
**Status:** ✅ Complete
**Database Version:** 2
