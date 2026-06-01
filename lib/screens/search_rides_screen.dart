import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chalo_chaly/constants/app_colors.dart';
import 'package:chalo_chaly/models/city_model.dart';
import 'package:chalo_chaly/models/ride_post_model.dart';
import 'package:chalo_chaly/providers/ride_provider.dart';
import 'package:chalo_chaly/providers/auth_provider.dart';
import 'package:chalo_chaly/providers/booking_provider.dart';
import 'package:chalo_chaly/widgets/city_dropdown.dart';
import 'package:chalo_chaly/widgets/custom_button.dart';
import 'package:intl/intl.dart';

class SearchRidesScreen extends StatefulWidget {
  const SearchRidesScreen({Key? key}) : super(key: key);

  @override
  State<SearchRidesScreen> createState() => _SearchRidesScreenState();
}

class _SearchRidesScreenState extends State<SearchRidesScreen> {
  City? _fromCity;
  City? _toCity;

  @override
  void initState() {
    super.initState();
    context.read<RideProvider>().initializeCities();
  }

  void _handleSearch() {
    if (_fromCity == null || _toCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both cities')),
      );
      return;
    }

    context.read<RideProvider>().searchRidesByRoute(
      _fromCity!.cityName,
      _toCity!.cityName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search Rides',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Search Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
              ),
              child: Consumer<RideProvider>(
                builder: (context, rideProvider, _) {
                  return Column(
                    children: [
                      CityDropdown(
                        label: 'From City',
                        cities: rideProvider.cities,
                        selectedCity: _fromCity,
                        onCitySelected: (city) {
                          setState(() {
                            _fromCity = city;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      CityDropdown(
                        label: 'To City',
                        cities: rideProvider.cities,
                        selectedCity: _toCity,
                        onCitySelected: (city) {
                          setState(() {
                            _toCity = city;
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        text: 'Search Rides',
                        onPressed: _handleSearch,
                        isLoading: rideProvider.isLoading,
                      ),
                    ],
                  );
                },
              ),
            ),
            // Results Section
            Consumer<RideProvider>(
              builder: (context, rideProvider, _) {
                if (rideProvider.rideSearchResults.isEmpty &&
                    _fromCity != null &&
                    _toCity != null) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.directions_car,
                          size: 64,
                          color: AppColors.lightGrey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No rides found',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.mediumGrey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Try searching for a different route',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.lightGrey,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (rideProvider.rideSearchResults.isNotEmpty)
                        Text(
                          'Found ${rideProvider.rideSearchResults.length} rides',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.darkGrey,
                          ),
                        ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: rideProvider.rideSearchResults.length,
                        itemBuilder: (context, index) {
                          final ride = rideProvider.rideSearchResults[index];
                          return _buildRideCard(context, ride);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRideCard(BuildContext context, RidePost ride) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.lightGrey,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Route & Time
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${ride.fromCity} → ${ride.toCity}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        color: AppColors.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormat('dd MMM').format(ride.travelDate)} • ${ride.travelTime}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mediumGrey,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Rs. ${ride.farePerSeat}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.lightGrey, height: 1),
          const SizedBox(height: 12),
          // Vehicle Info
          Row(
            children: [
              Icon(
                Icons.directions_car,
                color: AppColors.primaryBlue,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ride.vehicleName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                        color: AppColors.darkGrey,
                      ),
                    ),
                    Text(
                      '${ride.vehicleModel} • ${ride.vehicleNumber}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mediumGrey,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Seats & AC
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.event_seat,
                      color: AppColors.success,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${ride.availableSeats} seats',
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'Poppins',
                        color: AppColors.darkGrey,
                      ),
                    ),
                  ],
                ),
              ),
              if (ride.acAvailable)
                Row(
                  children: [
                    Icon(
                      Icons.ac_unit,
                      color: AppColors.info,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'AC',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Poppins',
                        color: AppColors.darkGrey,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.lightGrey, height: 1),
          const SizedBox(height: 12),
          // Driver Info & Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Driver',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.mediumGrey,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ride.mobileNumber,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                        color: AppColors.darkGrey,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 120,
                child: CustomButton(
                  text: 'Request Seat',
                  onPressed: () {
                    _showRequestSeatDialog(context, ride);
                  },
                  height: 40,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showRequestSeatDialog(BuildContext context, RidePost ride) {
    int selectedSeats = 1;
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Request Seat',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGrey,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Route: ${ride.fromCity} → ${ride.toCity}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'Poppins',
                      color: AppColors.mediumGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Available: ${ride.availableSeats} seats',
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'Poppins',
                      color: AppColors.mediumGrey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Select number of seats:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: List.generate(
                      ride.availableSeats > 5 ? 5 : ride.availableSeats,
                      (index) {
                        final seats = index + 1;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedSeats = seats;
                            });
                          },
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: selectedSeats == seats
                                  ? AppColors.primaryBlue
                                  : AppColors.veryLightGrey,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedSeats == seats
                                    ? AppColors.primaryBlue
                                    : AppColors.lightGrey,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '$seats',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: selectedSeats == seats
                                      ? AppColors.white
                                      : AppColors.darkGrey,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Total Fare: Rs. ${ride.farePerSeat * selectedSeats}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.mediumGrey,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _handleRequestSeat(context, ride, selectedSeats);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Request',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _handleRequestSeat(BuildContext context, RidePost ride, int selectedSeats) async {
    final authProvider = context.read<AuthProvider>();
    final bookingProvider = context.read<BookingProvider>();

    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to request a seat')),
      );
      return;
    }

    final result = await bookingProvider.requestSeat(
      passengerId: authProvider.currentUser!.id!,
      driverId: ride.driverId,
      ridePostId: ride.id!,
      requestedSeats: selectedSeats,
      passengerName: authProvider.currentUser!.fullName,
      route: '${ride.fromCity} → ${ride.toCity}',
    );

    if (result['success'] && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking request sent successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to request seat'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
