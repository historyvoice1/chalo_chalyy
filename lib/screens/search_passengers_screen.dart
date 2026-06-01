import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chalo_chaly/constants/app_colors.dart';
import 'package:chalo_chaly/models/city_model.dart';
import 'package:chalo_chaly/models/passenger_request_model.dart';
import 'package:chalo_chaly/providers/ride_provider.dart';
import 'package:chalo_chaly/providers/auth_provider.dart';
import 'package:chalo_chaly/providers/booking_provider.dart';
import 'package:chalo_chaly/widgets/city_dropdown.dart';
import 'package:chalo_chaly/widgets/custom_button.dart';
import 'package:intl/intl.dart';

class SearchPassengersScreen extends StatefulWidget {
  const SearchPassengersScreen({Key? key}) : super(key: key);

  @override
  State<SearchPassengersScreen> createState() => _SearchPassengersScreenState();
}

class _SearchPassengersScreenState extends State<SearchPassengersScreen> {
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

    context.read<RideProvider>().searchPassengerRequestsByRoute(
      _fromCity!.cityName,
      _toCity!.cityName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search Passengers',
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
                        text: 'Search Passengers',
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
                if (rideProvider.passengerSearchResults.isEmpty &&
                    _fromCity != null &&
                    _toCity != null) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_search,
                          size: 64,
                          color: AppColors.lightGrey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No passenger requests found',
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
                      if (rideProvider.passengerSearchResults.isNotEmpty)
                        Text(
                          'Found ${rideProvider.passengerSearchResults.length} requests',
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
                        itemCount: rideProvider.passengerSearchResults.length,
                        itemBuilder: (context, index) {
                          final request = rideProvider.passengerSearchResults[index];
                          return _buildPassengerCard(context, request);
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

  Widget _buildPassengerCard(BuildContext context, PassengerRequest request) {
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
                      '${request.fromCity} → ${request.toCity}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        color: AppColors.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormat('dd MMM').format(request.travelDate)} • ${request.travelTime}',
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
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.person,
                      size: 16,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${request.passengerCount}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.lightGrey, height: 1),
          const SizedBox(height: 12),
          // Passenger Info
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.person,
                  color: AppColors.primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Passenger',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.mediumGrey,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.info.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Passenger Badge',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                              color: AppColors.info,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Contact Info
          Row(
            children: [
              Icon(
                Icons.phone,
                color: AppColors.primaryBlue,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                request.mobileNumber,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: AppColors.darkGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.lightGrey, height: 1),
          const SizedBox(height: 12),
          // Action Button
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: 'Offer Ride',
              onPressed: () {
                _handleOfferRide(context, request);
              },
              height: 40,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _handleOfferRide(BuildContext context, PassengerRequest request) async {
    final authProvider = context.read<AuthProvider>();
    final bookingProvider = context.read<BookingProvider>();

    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to offer a ride')),
      );
      return;
    }

    final result = await bookingProvider.offerRide(
      driverId: authProvider.currentUser!.id!,
      passengerId: request.passengerId,
      passengerRequestId: request.id!,
      requestedSeats: request.passengerCount,
      driverName: authProvider.currentUser!.fullName,
      route: '${request.fromCity} → ${request.toCity}',
    );

    if (result['success'] && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ride offer sent successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to offer ride'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
