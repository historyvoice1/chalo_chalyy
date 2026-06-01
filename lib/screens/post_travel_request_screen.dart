import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chalo_chaly/constants/app_colors.dart';
import 'package:chalo_chaly/models/city_model.dart';
import 'package:chalo_chaly/providers/auth_provider.dart';
import 'package:chalo_chaly/providers/ride_provider.dart';
import 'package:chalo_chaly/widgets/custom_text_field.dart';
import 'package:chalo_chaly/widgets/custom_button.dart';
import 'package:chalo_chaly/widgets/city_dropdown.dart';
import 'package:intl/intl.dart';

class PostTravelRequestScreen extends StatefulWidget {
  const PostTravelRequestScreen({Key? key}) : super(key: key);

  @override
  State<PostTravelRequestScreen> createState() => _PostTravelRequestScreenState();
}

class _PostTravelRequestScreenState extends State<PostTravelRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Route
  City? _fromCity;
  City? _toCity;
  
  // Travel Info
  DateTime? _travelDate;
  String? _travelDay;
  TimeOfDay? _travelTime;
  
  // Passenger Contact
  final _mobileController = TextEditingController();
  
  // Passenger Count
  int? _passengerCount;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser != null) {
      _mobileController.text = authProvider.currentUser!.mobileNumber;
    }
    
    // Initialize cities
    context.read<RideProvider>().initializeCities();
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final rideProvider = context.read<RideProvider>();
    final availableDates = rideProvider.getAvailableDates();
    
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: availableDates[0],
      firstDate: availableDates[0],
      lastDate: availableDates.last,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      setState(() {
        _travelDate = selectedDate;
        _travelDay = rideProvider.getDayName(selectedDate);
      });
    }
  }

  Future<void> _selectTime() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedTime != null) {
      setState(() {
        _travelTime = selectedTime;
      });
    }
  }

  void _handlePostRequest() async {
    if (_formKey.currentState!.validate()) {
      if (_fromCity == null || _toCity == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select both cities')),
        );
        return;
      }

      if (_travelDate == null || _travelTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select date and time')),
        );
        return;
      }

      if (_passengerCount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select number of passengers')),
        );
        return;
      }

      final authProvider = context.read<AuthProvider>();
      final rideProvider = context.read<RideProvider>();

      if (authProvider.currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not found')),
        );
        return;
      }

      final success = await rideProvider.postPassengerRequest(
        passengerId: authProvider.currentUser!.id!,
        fromCity: _fromCity!.cityName,
        toCity: _toCity!.cityName,
        travelDate: _travelDate!,
        travelDay: _travelDay!,
        travelTime: '${_travelTime!.hour}:${_travelTime!.minute.toString().padLeft(2, '0')}',
        mobileNumber: _mobileController.text,
        passengerCount: _passengerCount!,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Travel request posted successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(rideProvider.errorMessage ?? 'Failed to post request'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Post Travel Request',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Route Section
                _buildSectionTitle('Route Information'),
                const SizedBox(height: 16),
                Consumer<RideProvider>(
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
                          validator: (city) {
                            if (city == null) {
                              return 'Please select from city';
                            }
                            return null;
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
                          validator: (city) {
                            if (city == null) {
                              return 'Please select to city';
                            }
                            return null;
                          },
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                // Travel Info Section
                _buildSectionTitle('Travel Information'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: _selectDate,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.veryLightGrey,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.lightGrey,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Travel Date',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mediumGrey,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _travelDate != null
                                    ? DateFormat('dd MMM yyyy').format(_travelDate!)
                                    : 'Select Date',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Poppins',
                                  color: _travelDate != null
                                      ? AppColors.darkGrey
                                      : AppColors.mediumGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: _selectTime,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.veryLightGrey,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.lightGrey,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Travel Time',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mediumGrey,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _travelTime != null
                                    ? _travelTime!.format(context)
                                    : 'Select Time',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Poppins',
                                  color: _travelTime != null
                                      ? AppColors.darkGrey
                                      : AppColors.mediumGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Passenger Contact
                _buildSectionTitle('Contact Information'),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Mobile Number',
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone,
                  readOnly: true,
                ),
                const SizedBox(height: 24),
                // Passenger Count
                _buildSectionTitle('Number of Passengers'),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  children: [1, 2, 3, 4, 5].map((count) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _passengerCount = count;
                        });
                      },
                      child: Container(
                        width: 60,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _passengerCount == count
                              ? AppColors.primaryBlue
                              : AppColors.veryLightGrey,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _passengerCount == count
                                ? AppColors.primaryBlue
                                : AppColors.lightGrey,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$count',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _passengerCount == count
                                  ? AppColors.white
                                  : AppColors.darkGrey,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                // Post Button
                Consumer<RideProvider>(
                  builder: (context, rideProvider, _) {
                    return CustomButton(
                      text: 'Post Travel Request',
                      onPressed: _handlePostRequest,
                      isLoading: rideProvider.isLoading,
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        fontFamily: 'Poppins',
        color: AppColors.darkGrey,
      ),
    );
  }
}
