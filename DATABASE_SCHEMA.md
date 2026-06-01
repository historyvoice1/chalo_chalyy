# Chalo Chaly - Database Schema

## Overview
This document describes the database schema for the Chalo Chaly ride-sharing application. The app uses SQLite for local data storage.

## Database Configuration
- **Database Name**: `chalo_chaly.db`
- **Database Version**: 1
- **Location**: Device's local storage (managed by sqflite)

## Tables

### Users Table

The `users` table stores all user information including drivers and passengers.

```sql
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  full_name TEXT NOT NULL,
  mobile_number TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL,
  user_type TEXT NOT NULL,
  created_at TEXT,
  updated_at TEXT,
  is_active INTEGER DEFAULT 1,
  profile_image TEXT,
  rating REAL,
  total_rides INTEGER DEFAULT 0
)
```

#### Column Descriptions

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | TEXT | PRIMARY KEY | Unique identifier (UUID v4) |
| `full_name` | TEXT | NOT NULL | User's full name |
| `mobile_number` | TEXT | NOT NULL, UNIQUE | User's mobile number (Pakistan format) |
| `password` | TEXT | NOT NULL | SHA256 hashed password |
| `user_type` | TEXT | NOT NULL | Either 'driver' or 'passenger' |
| `created_at` | TEXT | - | ISO 8601 timestamp of account creation |
| `updated_at` | TEXT | - | ISO 8601 timestamp of last update |
| `is_active` | INTEGER | DEFAULT 1 | Account status (1 = active, 0 = inactive) |
| `profile_image` | TEXT | - | URL or path to profile image |
| `rating` | REAL | - | User's average rating (0-5) |
| `total_rides` | INTEGER | DEFAULT 0 | Total number of completed rides |

#### Indexes

```sql
CREATE INDEX idx_mobile_number ON users(mobile_number)
CREATE INDEX idx_user_type ON users(user_type)
```

These indexes improve query performance for:
- Looking up users by mobile number (login)
- Filtering users by type (driver/passenger)

## Data Types

### Mobile Number Format
- **Format**: Pakistan mobile numbers
- **Valid Patterns**:
  - `03001234567` (standard format)
  - `923001234567` (with country code)
  - `+923001234567` (with + prefix)
- **Storage**: Normalized to `03001234567` format

### Password Storage
- **Algorithm**: SHA256
- **Format**: Hexadecimal string
- **Example**: `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`

### User Type
- **Possible Values**: 
  - `driver` - User is a taxi driver
  - `passenger` - User is a passenger

### Timestamps
- **Format**: ISO 8601 (e.g., `2026-06-01T10:30:00.000Z`)
- **Timezone**: UTC
- **Example**: `2026-06-01T09:56:00.000Z`

## Sample Data

### Driver User
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "full_name": "Ahmed Khan",
  "mobile_number": "03001234567",
  "password": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  "user_type": "driver",
  "created_at": "2026-06-01T09:56:00.000Z",
  "updated_at": "2026-06-01T09:56:00.000Z",
  "is_active": 1,
  "profile_image": null,
  "rating": 4.8,
  "total_rides": 150
}
```

### Passenger User
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440001",
  "full_name": "Fatima Ali",
  "mobile_number": "03009876543",
  "password": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  "user_type": "passenger",
  "created_at": "2026-06-01T10:00:00.000Z",
  "updated_at": "2026-06-01T10:00:00.000Z",
  "is_active": 1,
  "profile_image": null,
  "rating": 4.5,
  "total_rides": 45
}
```

## Validation Rules

### Full Name
- **Required**: Yes
- **Min Length**: 2 characters
- **Max Length**: 50 characters
- **Allowed Characters**: Letters and spaces only
- **Pattern**: `^[a-zA-Z\s]+$`

### Mobile Number
- **Required**: Yes
- **Format**: Pakistan mobile number
- **Pattern**: `^(\+92|0)?[0-9]{10}$`
- **Unique**: Yes (no duplicate registrations)

### Password
- **Required**: Yes
- **Min Length**: 8 characters
- **Max Length**: 50 characters
- **Hashing**: SHA256

### User Type
- **Required**: Yes
- **Allowed Values**: `driver`, `passenger`

## Future Enhancements

### Planned Tables (Phase 2+)
- `rides` - Store ride information
- `ride_requests` - Store ride requests from passengers
- `ratings` - Store user ratings and reviews
- `payments` - Store payment transactions
- `vehicles` - Store driver vehicle information
- `locations` - Store saved locations for users

### Planned Columns
- `email` - User email address
- `date_of_birth` - User's date of birth
- `gender` - User's gender
- `national_id` - National ID number
- `vehicle_registration` - Vehicle registration number (for drivers)
- `license_number` - Driver's license number
- `bank_account` - Bank account for payments
- `emergency_contact` - Emergency contact information

## Migration Strategy

When upgrading the database version:

1. Increment `databaseVersion` in `app_constants.dart`
2. Add migration logic in `_onUpgrade()` method in `database_helper.dart`
3. Test migrations thoroughly before release

Example migration:
```dart
Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) {
    // Add new column to users table
    await db.execute('ALTER TABLE users ADD COLUMN email TEXT');
  }
}
```

## Backup and Recovery

### Local Backup
- Database file location: `/data/data/com.chalochaly.app/databases/chalo_chaly.db`
- Implement periodic backups to cloud storage

### Data Recovery
- Implement cloud sync for critical user data
- Maintain backup copies on secure servers

## Security Considerations

1. **Password Storage**: Always use SHA256 hashing, never store plain text passwords
2. **Mobile Number**: Validate format before storing
3. **Data Encryption**: Consider encrypting sensitive data at rest
4. **Access Control**: Implement proper authentication before database access
5. **SQL Injection**: Use parameterized queries (already implemented in DatabaseHelper)
6. **Data Privacy**: Comply with Pakistan's data protection regulations

## Performance Optimization

1. **Indexes**: Created on frequently queried columns
2. **Query Optimization**: Use WHERE clauses efficiently
3. **Pagination**: Implement for large result sets
4. **Caching**: Cache frequently accessed data in SharedPreferences

## Testing

### Unit Tests
- Test database CRUD operations
- Test validation rules
- Test error handling

### Integration Tests
- Test complete registration flow
- Test login with various inputs
- Test data persistence

## Troubleshooting

### Common Issues

1. **Database Locked Error**
   - Ensure proper database closure
   - Check for concurrent access

2. **Migration Failures**
   - Verify migration logic
   - Test on clean database first

3. **Data Corruption**
   - Implement regular backups
   - Use transactions for critical operations

## References

- [SQLite Documentation](https://www.sqlite.org/docs.html)
- [sqflite Package](https://pub.dev/packages/sqflite)
- [Flutter Database Best Practices](https://flutter.dev/docs/development/data-and-backend/sqlite)
