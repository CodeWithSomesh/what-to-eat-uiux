import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:what_to_eat/services/dummy_restaurant_service.dart';
import 'package:fluttertoast/fluttertoast.dart';

class RestaurantSearchScreen extends StatefulWidget {
  const RestaurantSearchScreen({Key? key}) : super(key: key);

  @override
  State<RestaurantSearchScreen> createState() => _RestaurantSearchScreenState();
}

class _RestaurantSearchScreenState extends State<RestaurantSearchScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final FocusNode _locationFocusNode = FocusNode();

  List<Map<String, dynamic>> _searchResults = [];
  List<String> _searchHistory = [];
  List<String> _cuisineFilters = [];
  List<Restaurant> _favoriteRestaurants = [];
  String _selectedPriceRange = 'Any';
  double _selectedRadius = 5.0; // km
  bool _isLoading = false;
  bool _hasSearched = false;
  String _error = '';
  String _currentLocation = 'George Town, Penang, Malaysia';

  Timer? _debounceTimer;
  late AnimationController _filterAnimationController;
  late Animation<double> _filterAnimation;
  bool _showFilters = false;

  final List<String> _cuisineOptions = [
    'Italian', 'Chinese', 'Japanese', 'Indian', 'Mexican', 'Thai', 'American',
    'French', 'Greek', 'Korean', 'Vietnamese', 'Turkish', 'Lebanese', 'Spanish'
  ];

  final List<String> _priceOptions = ['Any', '\$', '\$\$', '\$\$\$', '\$\$\$\$'];

  @override
  void initState() {
    super.initState();
    _filterAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _filterAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _filterAnimationController, curve: Curves.easeInOut),
    );
    _locationController.text = _currentLocation;
    _loadSearchHistory();
    _loadFavorites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationController.dispose();
    _searchFocusNode.dispose();
    _locationFocusNode.dispose();
    _debounceTimer?.cancel();
    _filterAnimationController.dispose();
    super.dispose();
  }

//   Future<void> _loadFavorites() async {
//     try {
//         final user = FirebaseAuth.instance.currentUser;
//         if (user != null) {
//         final doc = await FirebaseFirestore.instance
//             .collection('users')
//             .doc(user.uid)
//             .collection('favorites')
//             .get();

//         setState(() {
//             _favoriteRestaurants = doc.docs.map((doc) => doc.id).toList();
//         });
//         }
//     } catch (e) {
//         print('Error loading favorites: $e');
//     }
//   }

// Future<void> _loadFavorites() async {
//     try {
//         setState(() {
//         _isLoading = true;
//         _error = '';
//         });
//
//         // Simulate network delay
//         await Future.delayed(const Duration(seconds: 1));
//
//         // Dummy data instead of Firebase
//         List<Map<String, dynamic>> favorites = [
//         {
//             'placeId': 'dummy_1',
//             'name': 'The Golden Spoon',
//             'cuisine': 'Italian',
//             'rating': 4.5,
//             'address': '123 Main Street, Downtown',
//             'priceLevel': 3,
//             'image': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=400&q=80',
//             'addedAt': DateTime.now().subtract(const Duration(days: 2)),
//         },
//         {
//             'placeId': 'dummy_2',
//             'name': 'Sakura Sushi Bar',
//             'cuisine': 'Japanese',
//             'rating': 4.8,
//             'address': '456 Oak Avenue, Midtown',
//             'priceLevel': 4,
//             'image': 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?auto=format&fit=crop&w=400&q=80',
//             'addedAt': DateTime.now().subtract(const Duration(days: 5)),
//         },
//         {
//             'placeId': 'dummy_3',
//             'name': 'Burger Paradise',
//             'cuisine': 'American',
//             'rating': 4.2,
//             'address': '789 Pine Road, Uptown',
//             'priceLevel': 2,
//             'image': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=400&q=80',
//             'addedAt': DateTime.now().subtract(const Duration(days: 1)),
//         },
//         {
//             'placeId': 'dummy_4',
//             'name': 'Spice Garden',
//             'cuisine': 'Indian',
//             'rating': 4.6,
//             'address': '321 Elm Street, Old Town',
//             'priceLevel': 2,
//             'image': 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?auto=format&fit=crop&w=400&q=80',
//             'addedAt': DateTime.now().subtract(const Duration(days: 3)),
//         },
//         {
//             'placeId': 'dummy_5',
//             'name': 'Le Petit Café',
//             'cuisine': 'French',
//             'rating': 4.7,
//             'address': '654 Maple Drive, French Quarter',
//             'priceLevel': 3,
//             'image': 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=400&q=80',
//             'addedAt': DateTime.now().subtract(const Duration(days: 4)),
//         },
//         {
//             'placeId': 'dummy_6',
//             'name': 'Taco Fiesta',
//             'cuisine': 'Mexican',
//             'rating': 4.3,
//             'address': '987 Cedar Lane, South Side',
//             'priceLevel': 1,
//             'image': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?auto=format&fit=crop&w=400&q=80',
//             'addedAt': DateTime.now().subtract(const Duration(days: 6)),
//         },
//         ];
//
//         setState(() {
//         _favoriteRestaurants = favorites;
//         _isLoading = false;
//         });
//     } catch (e) {
//         setState(() {
//         _error = 'Error loading favorites: $e';
//         _isLoading = false;
//         });
//     }
//     }

  // Future<void> _toggleFavorite(Map<String, dynamic> restaurant) async {
  //     try {
  //         final user = FirebaseAuth.instance.currentUser;
  //         if (user == null) return;

  //         final placeId = restaurant['placeId'];
  //         final isFavorite = _favoriteRestaurants.contains(placeId);

  //         if (isFavorite) {
  //         // Remove from favorites
  //         await FirebaseFirestore.instance
  //             .collection('users')
  //             .doc(user.uid)
  //             .collection('favorites')
  //             .doc(placeId)
  //             .delete();

  //         setState(() {
  //             _favoriteRestaurants.remove(placeId);
  //         });

  //         ScaffoldMessenger.of(context).showSnackBar(
  //             SnackBar(
  //             content: Text('Removed ${restaurant['name']} from favorites'),
  //             backgroundColor: const Color(0xFFFF5FCF),
  //             ),
  //         );
  //         } else {
  //         // Add to favorites
  //         await FirebaseFirestore.instance
  //             .collection('users')
  //             .doc(user.uid)
  //             .collection('favorites')
  //             .doc(placeId)
  //             .set({
  //                 'name': restaurant['name'],
  //                 'cuisine': restaurant['cuisine'],
  //                 'rating': restaurant['rating'],
  //                 'address': restaurant['address'],
  //                 'priceLevel': restaurant['priceLevel'],
  //                 'image': restaurant['image'],
  //                 'addedAt': FieldValue.serverTimestamp(),
  //             });

  //         setState(() {
  //             _favoriteRestaurants.add(placeId);
  //         });

  //         ScaffoldMessenger.of(context).showSnackBar(
  //             SnackBar(
  //             content: Text('Added ${restaurant['name']} to favorites'),
  //             backgroundColor: const Color(0xFF39FF6A),
  //             ),
  //         );
  //         }
  //     } catch (e) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //             content: Text('Error updating favorites: $e'),
  //             backgroundColor: const Color(0xFFFF5FCF),
  //         ),
  //         );
  //     }
  // }

  // Future<void> _toggleFavorite(String placeId, String restaurantName) async {
  //     try {
  //         // Simulate network delay
  //         await Future.delayed(const Duration(milliseconds: 500));

  //         setState(() {
  //         _favoriteRestaurants.removeWhere((restaurant) => restaurant['placeId'] == placeId);
  //         });

  //         ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //             content: Text('Removed $restaurantName from favorites'),
  //             backgroundColor: const Color(0xFFFF5FCF),
  //         ),
  //         );
  //     } catch (e) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //             content: Text('Error removing from favorites: $e'),
  //             backgroundColor: const Color(0xFFFF5FCF),
  //         ),
  //         );
  //     }
  //    }

  // Future<void> _toggleFavorite(Map<String, dynamic> restaurant) async {
  //     try {
  //         String placeId = restaurant['placeId'].toString();
  //
  //         // Check if restaurant is already in favorites
  //         bool isCurrentlyFavorite = _favoriteRestaurants.any((fav) => fav['placeId'].toString() == placeId);
  //
  //         if (isCurrentlyFavorite) {
  //         // Remove from favorites
  //         setState(() {
  //             _favoriteRestaurants.removeWhere((fav) => fav['placeId'].toString() == placeId);
  //         });
  //
  //         ScaffoldMessenger.of(context).showSnackBar(
  //             SnackBar(
  //             content: Text('Removed ${restaurant['name']} from favorites'),
  //             backgroundColor: const Color(0xFFFF5FCF),
  //             ),
  //         );
  //         } else {
  //         // Add to favorites
  //         setState(() {
  //             _favoriteRestaurants.add({
  //             'placeId': restaurant['placeId'],
  //             'name': restaurant['name'],
  //             'cuisine': restaurant['cuisine'] ?? 'Unknown',
  //             'rating': restaurant['rating'] ?? 0.0,
  //             'address': restaurant['address'] ?? 'No address available',
  //             'priceLevel': restaurant['priceLevel'] ?? 2,
  //             'image': restaurant['image'] ?? 'https://via.placeholder.com/400x200',
  //             'addedAt': DateTime.now(),
  //             });
  //         });
  //
  //         ScaffoldMessenger.of(context).showSnackBar(
  //             SnackBar(
  //             content: Text('Added ${restaurant['name']} to favorites'),
  //             backgroundColor: const Color(0xFF39FF6A),
  //             ),
  //         );
  //         }
  //     } catch (e) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //             content: Text('Error updating favorites: $e'),
  //             backgroundColor: const Color(0xFFFF5FCF),
  //         ),
  //         );
  //     }
  // }

  // Load favorites from local storage
  Future<void> _loadFavorites() async {
    try {
      final favorites = await dummyRestaurantService.getFavorites();
      setState(() {
        _favoriteRestaurants = favorites;
      });
    } catch (e) {
      print('Error loading favorites: $e');
    }
  }

// Toggle favorite status
  Future<void> _toggleFavorite(Map<String, dynamic> restaurant) async {
    try {
      final restaurantId = restaurant['placeId'].toString();
      final isFavorite = _favoriteRestaurants.any((fav) => fav.id == restaurantId);

      if (isFavorite) {
        // Remove from favorites
        await dummyRestaurantService.removeFromFavorites(restaurantId);

        setState(() {
          _favoriteRestaurants.removeWhere((fav) => fav.id == restaurantId);
        });

        Fluttertoast.showToast(
          msg: 'Removed ${restaurant['name']} from favorites',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: const Color(0xFFFF5FCF),
          textColor: Colors.white,
          fontSize: 16.0,
        );
      } else {
        // Add to favorites
        final rest = dummyRestaurantService.getRestaurantById(restaurantId);
        if (rest != null) {
          await dummyRestaurantService.addToFavorites(rest);

          setState(() {
            _favoriteRestaurants.add(rest);
          });

          Fluttertoast.showToast(
            msg: 'Added ${restaurant['name']} to favorites',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: const Color(0xFF39FF6A),
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error updating favorites: $e',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: const Color(0xFFFF5FCF),
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }

  // Helper function to check if a restaurant is favorited
  bool _isRestaurantFavorited(String placeId) {
    return _favoriteRestaurants.any((fav) => fav.id == placeId);
  }

  // Location is already set to default in initialization

  void _loadSearchHistory() {
    // In a real app, you'd load this from SharedPreferences or a database
    setState(() {
      _searchHistory = ['Pizza', 'Sushi', 'Burger', 'Thai food', 'Coffee'];
    });
  }

  void _saveSearchHistory(String query) {
    if (query.isNotEmpty && !_searchHistory.contains(query)) {
      setState(() {
        _searchHistory.insert(0, query);
        if (_searchHistory.length > 10) {
          _searchHistory = _searchHistory.take(10).toList();
        }
      });
    }
  }

  void _onSearchChanged(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty) {
        _performSearch(query);
      }
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) query = 'restaurant';

    setState(() {
      _isLoading = true;
      _error = '';
      _hasSearched = true;
    });

    _saveSearchHistory(query);

    try {
      // Simulate loading delay
      await Future.delayed(const Duration(milliseconds: 800));

      // Search using dummy data service
      final results = dummyRestaurantService.searchRestaurants(
        query,
        cuisineFilters: _cuisineFilters.isEmpty ? null : _cuisineFilters,
        priceRange: _selectedPriceRange,
      );

      List<Map<String, dynamic>> searchResults = results.map((restaurant) {
        return {
          'name': restaurant.name,
          'image': restaurant.image,
          'cuisine': restaurant.cuisine,
          'rating': restaurant.rating,
          'address': restaurant.address,
          'priceLevel': restaurant.priceLevel,
          'placeId': restaurant.id,
          'types': [restaurant.cuisine.toLowerCase()],
          'isOpen': restaurant.isOpen,
        };
      }).toList();

      if (mounted) {
        setState(() {
          _searchResults = searchResults;
          _isLoading = false;
        });

        // Show toast with results
        Fluttertoast.showToast(
          msg: 'Found ${searchResults.length} restaurants',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: searchResults.isEmpty
              ? const Color(0xFFFF5FCF)
              : const Color(0xFF39FF6A),
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
          _searchResults = [];
        });
      }
    }
  }


  void _toggleFilters() {
    setState(() {
      _showFilters = !_showFilters;
    });
    if (_showFilters) {
      _filterAnimationController.forward();
    } else {
      _filterAnimationController.reverse();
    }
  }

  void _clearFilters() {
    setState(() {
      _cuisineFilters.clear();
      _selectedPriceRange = 'Any';
      _selectedRadius = 5.0;
    });
    if (_searchController.text.isNotEmpty) {
      _performSearch(_searchController.text);
    }
  }

  Widget _buildNeoButton({
    required String text,
    required Color color,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              offset: const Offset(6, 6),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.black, size: 20),
              const SizedBox(width: 8),
            ],
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: GoogleFonts.fredoka(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantCard(Map<String, dynamic> restaurant) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            offset: const Offset(6, 6),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Restaurant image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(13),
              topRight: Radius.circular(13),
            ),
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(restaurant['image']),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.3),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Restaurant details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        restaurant['name'],
                        style: GoogleFonts.fredoka(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    if (restaurant['isOpen'] != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: restaurant['isOpen']
                              ? const Color(0xFF39FF6A)
                              : const Color(0xFFFF5FCF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                        child: Text(
                          restaurant['isOpen'] ? 'OPEN' : 'CLOSED',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3DDCFF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: Text(
                        restaurant['cuisine'],
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFF4D),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.black,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            restaurant['rating'].toString(),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF39FF6A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: Text(
                        _priceOptions[restaurant['priceLevel'] ?? 2],
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.black,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        restaurant['address'],
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Action buttons
                Row(
                  children: [
                    Flexible(
                      child: _buildNeoButton(
                        text: 'VIEW DETAILS',
                        color: const Color(0xFF3DDCFF),
                        onPressed: () {
                          _showRestaurantDetails(restaurant);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: _buildNeoButton(
                        text: _isRestaurantFavorited(restaurant['placeId']) ? 'REMOVE' : 'ADD',
                        color: _isRestaurantFavorited(restaurant['placeId'])
                            ? const Color(0xFFFF5FCF)
                            : const Color(0xFF39FF6A),
                        onPressed: () {
                          _toggleFavorite(restaurant);
                        },
                        icon: _isRestaurantFavorited(restaurant['placeId']) ? Icons.favorite : Icons.favorite_border,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRestaurantDetails(Map<String, dynamic> restaurant) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  offset: const Offset(8, 8),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        restaurant['name'],
                        style: GoogleFonts.fredoka(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF5FCF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  'Cuisine: ${restaurant['cuisine']}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Rating: ${restaurant['rating']} ⭐',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Price: ${_priceOptions[restaurant['priceLevel'] ?? 2]}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Address: ${restaurant['address']}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: _buildNeoButton(
                    text: _isRestaurantFavorited(restaurant['placeId']) ? 'REMOVE FAVORITE' : 'ADD TO FAVORITE',
                    color: _isRestaurantFavorited(restaurant['placeId'])
                        ? const Color(0xFFFF5FCF)
                        : const Color(0xFF39FF6A),
                    onPressed: () {
                      Navigator.of(context).pop();
                      _toggleFavorite(restaurant);
                    },
                    icon: _isRestaurantFavorited(restaurant['placeId']) ? Icons.favorite : Icons.favorite_border,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

//   void _openDirections(Map<String, dynamic> restaurant) {
//     // This would typically open the maps app with directions
//     // For now, we'll just show a snackbar
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Opening directions to ${restaurant['name']}'),
//         backgroundColor: const Color(0xFF3DDCFF),
//       ),
//     );
//   }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFF4D),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildSearchSection(),
            if (_showFilters) _buildFiltersSection(),
            _buildResultsSection(),
          ],
        ),
      ),
    );
  }

  PreferredSize _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(80),
      child: AppBar(
        backgroundColor: const Color(0xFFFFFF4D),
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF3DDCFF),
            border: Border(
              bottom: BorderSide(color: Colors.black, width: 4),
            ),
          ),
          child: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      'SEARCH RESTAURANTS',
                      style: GoogleFonts.fredoka(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Search input
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  offset: const Offset(6, 6),
                  blurRadius: 0,
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: _onSearchChanged,
              onSubmitted: _performSearch,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Search for restaurants, cuisine, food...',
                hintStyle: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.black, size: 24),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.black),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchResults.clear();
                      _hasSearched = false;
                    });
                  },
                )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Location input
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  offset: const Offset(6, 6),
                  blurRadius: 0,
                ),
              ],
            ),
            child: TextField(
              controller: _locationController,
              focusNode: _locationFocusNode,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Enter location or use current location',
                hintStyle: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                prefixIcon: const Icon(Icons.location_on, color: Colors.black, size: 24),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.my_location, color: Color(0xFFFF5FCF)),
                  onPressed: () {
                    _locationController.text = _currentLocation;
                    Fluttertoast.showToast(
                      msg: 'Using default location: $_currentLocation',
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.BOTTOM,
                      backgroundColor: const Color(0xFF3DDCFF),
                      textColor: Colors.white,
                      fontSize: 16.0,
                    );
                  },
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Filter and search buttons
          Row(
            children: [
              Expanded(
                child: _buildNeoButton(
                  text: 'FILTERS',
                  color: _showFilters ? const Color(0xFFFF5FCF) : const Color(0xFF39FF6A),
                  onPressed: _toggleFilters,
                  icon: Icons.filter_list,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildNeoButton(
                  text: 'SEARCH',
                  color: const Color(0xFF3DDCFF),
                  onPressed: () {
                    if (_searchController.text.isNotEmpty) {
                      _performSearch(_searchController.text);
                    }
                  },
                  icon: Icons.search,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return AnimatedBuilder(
      animation: _filterAnimation,
      builder: (context, child) {
        return SizeTransition(
          sizeFactor: _filterAnimation,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    offset: const Offset(6, 6),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'FILTERS',
                          style: GoogleFonts.fredoka(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _clearFilters,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF5FCF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: Text(
                            'CLEAR',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Price Range Filter
                  Text(
                    'Price Range',
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _priceOptions.map((price) {
                      final isSelected = _selectedPriceRange == price;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPriceRange = price;
                          });
                          // Remove the condition and always perform search
                          _performSearch(_searchController.text.isEmpty ? 'restaurant' : _searchController.text);
                          // if (_searchController.text.isNotEmpty) {
                          //   _performSearch(_searchController.text);
                          // }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF39FF6A) : Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: Text(
                            price,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Search Radius
                  Text(
                    'Search Radius: ${_selectedRadius.toStringAsFixed(1)} km',
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: const Color(0xFF3DDCFF),
                      inactiveTrackColor: Colors.grey[300],
                      thumbColor: const Color(0xFFFF5FCF),
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                      overlayColor: const Color(0xFFFF5FCF).withOpacity(0.2),
                    ),
                    child: Slider(
                      value: _selectedRadius,
                      min: 1.0,
                      max: 20.0,
                      divisions: 19,
                      onChanged: (value) {
                        setState(() {
                          _selectedRadius = value;
                        });
                      },
                      onChangeEnd: (value) {
                        // if (_searchController.text.isNotEmpty) {
                        //   _performSearch(_searchController.text);
                        // }
                        // Remove the condition and always perform search
                        _performSearch(_searchController.text.isEmpty ? 'restaurant' : _searchController.text);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Cuisine Filter
                  Text(
                    'Cuisine Types',
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _cuisineOptions.map((cuisine) {
                      final isSelected = _cuisineFilters.contains(cuisine);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _cuisineFilters.remove(cuisine);
                            } else {
                              _cuisineFilters.add(cuisine);
                            }
                          });
                          // Remove the condition and always perform search
                          _performSearch(_searchController.text.isEmpty ? 'restaurant' : _searchController.text);
                          // if (_searchController.text.isNotEmpty) {
                          //   _performSearch(_searchController.text);
                          // }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF3DDCFF) : Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: Text(
                            cuisine,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

// 2. Complete the _buildResultsSection() method
  Widget _buildResultsSection() {
    if (_isLoading) {
      return Container(
        height: 200,
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
            strokeWidth: 3,
          ),
        ),
      );
    }

    if (_error.isNotEmpty) {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFF5FCF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              offset: const Offset(6, 6),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.black,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: GoogleFonts.fredoka(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _buildNeoButton(
              text: 'TRY AGAIN',
              color: const Color(0xFF39FF6A),
              onPressed: () {
                setState(() {
                  _error = '';
                });
                if (_searchController.text.isNotEmpty) {
                  _performSearch(_searchController.text);
                }
              },
            ),
          ],
        ),
      );
    }

    if (!_hasSearched) {
      return _buildSearchSuggestions();
    }

    if (_searchResults.isEmpty) {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFF4D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              offset: const Offset(6, 6),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off,
              color: Colors.black,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              'No restaurants found',
              style: GoogleFonts.fredoka(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search terms or filters',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _buildNeoButton(
              text: 'CLEAR SEARCH',
              color: const Color(0xFF3DDCFF),
              onPressed: () {
                setState(() {
                  _searchController.clear();
                  _searchResults.clear();
                  _hasSearched = false;
                  _error = '';
                });
              },
            ),
          ],
        ),
      );
    }

    // Calculate available height dynamically
    final screenHeight = MediaQuery.of(context).size.height;
    final appBarHeight = 80.0; // Your app bar height
    final searchSectionHeight = _showFilters ? 400.0 : 200.0; // Approximate heights
    final availableHeight = screenHeight - appBarHeight - searchSectionHeight - 60; // 60 for padding

    return Container(
      height: availableHeight > 300 ? availableHeight : 300, // Minimum height of 300
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        itemCount: _searchResults.length,
        itemBuilder: (context, index) {
          return _buildRestaurantCard(_searchResults[index]);
        },
      ),
    );
  }

// 3. Add the search suggestions widget
  Widget _buildSearchSuggestions() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SEARCH SUGGESTIONS',
            style: GoogleFonts.fredoka(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),

          if (_searchHistory.isNotEmpty) ...[
            Text(
              'Recent Searches',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _searchHistory.map((term) {
                return GestureDetector(
                  onTap: () {
                    _searchController.text = term;
                    _performSearch(term);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3DDCFF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Text(
                      term,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          Text(
            'Popular Cuisines',
            style: GoogleFonts.fredoka(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Pizza', 'Sushi', 'Burger', 'Thai', 'Italian', 'Chinese'].map((cuisine) {
              return GestureDetector(
                onTap: () {
                  _searchController.text = cuisine;
                  _performSearch(cuisine);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF39FF6A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: Text(
                    cuisine,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}