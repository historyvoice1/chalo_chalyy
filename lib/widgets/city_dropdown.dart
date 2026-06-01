import 'package:flutter/material.dart';
import 'package:chalo_chaly/constants/app_colors.dart';
import 'package:chalo_chaly/models/city_model.dart';

class CityDropdown extends StatefulWidget {
  final String label;
  final List<City> cities;
  final City? selectedCity;
  final Function(City?) onCitySelected;
  final String? Function(City?)? validator;

  const CityDropdown({
    Key? key,
    required this.label,
    required this.cities,
    this.selectedCity,
    required this.onCitySelected,
    this.validator,
  }) : super(key: key);

  @override
  State<CityDropdown> createState() => _CityDropdownState();
}

class _CityDropdownState extends State<CityDropdown> {
  late TextEditingController _searchController;
  late FocusNode _focusNode;
  List<City> _filteredCities = [];
  bool _showDropdown = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _focusNode = FocusNode();
    _filteredCities = widget.cities;
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _showDropdown = _focusNode.hasFocus;
    });
  }

  void _filterCities(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCities = widget.cities;
      } else {
        _filteredCities = widget.cities
            .where((city) =>
                city.cityName.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.darkGrey,
              fontFamily: 'Poppins',
            ),
          ),
        ),
        // Search Field
        TextFormField(
          controller: _searchController,
          focusNode: _focusNode,
          onChanged: _filterCities,
          validator: widget.validator != null 
            ? (value) => widget.validator!(widget.selectedCity)
            : null,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'Poppins',
            color: AppColors.black,
          ),
          decoration: InputDecoration(
            hintText: 'Search city...',
            hintStyle: const TextStyle(
              fontSize: 14,
              color: AppColors.lightGrey,
              fontFamily: 'Poppins',
            ),
            prefixIcon: const Icon(
              Icons.location_city,
              color: AppColors.primaryBlue,
            ),
            suffixIcon: widget.selectedCity != null
                ? GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      widget.onCitySelected(null);
                      setState(() {
                        _filteredCities = widget.cities;
                      });
                    },
                    child: const Icon(
                      Icons.clear,
                      color: AppColors.mediumGrey,
                    ),
                  )
                : null,
            filled: true,
            fillColor: AppColors.veryLightGrey,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.lightGrey,
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.lightGrey,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primaryBlue,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        // Dropdown List
        if (_showDropdown && _filteredCities.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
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
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _filteredCities.length,
                itemBuilder: (context, index) {
                  final city = _filteredCities[index];
                  final isSelected = widget.selectedCity?.cityName == city.cityName;

                  return GestureDetector(
                    onTap: () {
                      widget.onCitySelected(city);
                      _searchController.text = city.cityName;
                      _focusNode.unfocus();
                      setState(() {
                        _showDropdown = false;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryBlue.withOpacity(0.1)
                            : AppColors.white,
                        border: index < _filteredCities.length - 1
                            ? Border(
                                bottom: BorderSide(
                                  color: AppColors.lightGrey.withOpacity(0.5),
                                  width: 0.5,
                                ),
                              )
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 18,
                            color: isSelected
                                ? AppColors.primaryBlue
                                : AppColors.mediumGrey,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  city.cityName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    fontFamily: 'Poppins',
                                    color: isSelected
                                        ? AppColors.primaryBlue
                                        : AppColors.darkGrey,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  city.province,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.mediumGrey,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check,
                              color: AppColors.primaryBlue,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        // No results message
        if (_showDropdown && _filteredCities.isEmpty && _searchController.text.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.veryLightGrey,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.lightGrey,
                width: 1,
              ),
            ),
            child: const Text(
              'No cities found',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.mediumGrey,
                fontFamily: 'Poppins',
              ),
            ),
          ),
      ],
    );
  }
}
