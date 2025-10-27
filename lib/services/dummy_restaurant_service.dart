import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Restaurant {
  final String id;
  final String name;
  final String image;
  final String cuisine;
  final double rating;
  final String address;
  final int priceLevel;
  final bool isOpen;

  Restaurant({
    required this.id,
    required this.name,
    required this.image,
    required this.cuisine,
    required this.rating,
    required this.address,
    required this.priceLevel,
    this.isOpen = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'image': image,
        'cuisine': cuisine,
        'rating': rating,
        'address': address,
        'priceLevel': priceLevel,
        'isOpen': isOpen,
      };

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
        id: json['id'],
        name: json['name'],
        image: json['image'],
        cuisine: json['cuisine'],
        rating: json['rating'].toDouble(),
        address: json['address'],
        priceLevel: json['priceLevel'],
        isOpen: json['isOpen'] ?? true,
      );

  Map<String, dynamic> toMap() {
    return {
      'placeId': id,
      'name': name,
      'image': image,
      'cuisine': cuisine,
      'rating': rating,
      'address': address,
      'priceLevel': priceLevel,
      'isOpen': isOpen,
    };
  }
}

class DummyRestaurantService {
  static final DummyRestaurantService _instance = DummyRestaurantService._internal();
  factory DummyRestaurantService() => _instance;
  DummyRestaurantService._internal();

  static const String _favoritesKey = 'local_favorites';

  // Comprehensive dummy restaurant data
  final List<Restaurant> _allRestaurants = [
    // Japanese Restaurants
    Restaurant(
      id: 'rest_001',
      name: 'Sushi Zen',
      image: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Japanese',
      rating: 4.7,
      address: '123 Tokyo Street, George Town',
      priceLevel: 3,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_002',
      name: 'Sakura Sushi Bar',
      image: 'https://images.unsplash.com/photo-1553621042-f6e147245754?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Japanese',
      rating: 4.8,
      address: '456 Oak Avenue, Midtown',
      priceLevel: 4,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_003',
      name: 'Ramen House',
      image: 'https://images.unsplash.com/photo-1557872943-16a5ac26437e?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Japanese',
      rating: 4.5,
      address: '789 Noodle Lane, Tanjung Tokong',
      priceLevel: 2,
      isOpen: false,
    ),

    // Italian Restaurants
    Restaurant(
      id: 'rest_004',
      name: 'Pizza Paradiso',
      image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Italian',
      rating: 4.5,
      address: '456 Rome Street, Pulau Tikus',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_005',
      name: 'The Golden Spoon',
      image: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Italian',
      rating: 4.6,
      address: '123 Main Street, Downtown',
      priceLevel: 3,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_006',
      name: 'La Bella Vita',
      image: 'https://images.unsplash.com/photo-1518791841217-8f162f1e1131?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Italian',
      rating: 4.4,
      address: '234 Gurney Drive, Penang',
      priceLevel: 3,
      isOpen: true,
    ),

    // American Restaurants
    Restaurant(
      id: 'rest_007',
      name: 'Burger Bliss',
      image: 'https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=400&q=80',
      cuisine: 'American',
      rating: 4.3,
      address: '789 New York Road, Bayan Lepas',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_008',
      name: 'Burger Paradise',
      image: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=400&q=80',
      cuisine: 'American',
      rating: 4.2,
      address: '789 Pine Road, Uptown',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_009',
      name: 'American Diner',
      image: 'https://images.unsplash.com/photo-1603064752734-4c48eff53d05?auto=format&fit=crop&w=400&q=80',
      cuisine: 'American',
      rating: 4.1,
      address: '567 Liberty Street, Georgetown',
      priceLevel: 2,
      isOpen: false,
    ),

    // Indian Restaurants
    Restaurant(
      id: 'rest_010',
      name: 'Spice Garden',
      image: 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Indian',
      rating: 4.6,
      address: '321 Delhi Boulevard, Little India',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_011',
      name: 'Taj Mahal Restaurant',
      image: 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Indian',
      rating: 4.7,
      address: '456 Spice Lane, Jelutong',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_012',
      name: 'Curry House',
      image: 'https://images.unsplash.com/photo-1588166524941-3bf61a9c41db?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Indian',
      rating: 4.4,
      address: '890 Masala Street, Penang',
      priceLevel: 1,
      isOpen: true,
    ),

    // Chinese Restaurants
    Restaurant(
      id: 'rest_013',
      name: 'Dragon Wok',
      image: 'https://images.unsplash.com/photo-1464306076886-debca5e8a6b0?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Chinese',
      rating: 4.4,
      address: '654 Beijing Road, Komtar',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_014',
      name: 'Golden Dragon',
      image: 'https://images.unsplash.com/photo-1512003867696-6d5ce6835040?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Chinese',
      rating: 4.5,
      address: '234 China Town, Georgetown',
      priceLevel: 3,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_015',
      name: 'Dim Sum Palace',
      image: 'https://images.unsplash.com/photo-1563245372-f21724e3856d?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Chinese',
      rating: 4.6,
      address: '567 Canton Street, Penang',
      priceLevel: 2,
      isOpen: false,
    ),

    // Mexican Restaurants
    Restaurant(
      id: 'rest_016',
      name: 'Taco Fiesta',
      image: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Mexican',
      rating: 4.3,
      address: '987 Cedar Lane, South Side',
      priceLevel: 1,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_017',
      name: 'El Sombrero',
      image: 'https://images.unsplash.com/photo-1599974579688-8dbdd335c77f?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Mexican',
      rating: 4.2,
      address: '345 Tequila Street, Penang',
      priceLevel: 2,
      isOpen: true,
    ),

    // Thai Restaurants
    Restaurant(
      id: 'rest_018',
      name: 'Thai Basil',
      image: 'https://images.unsplash.com/photo-1559314809-0d155014e29e?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Thai',
      rating: 4.7,
      address: '678 Bangkok Street, Penang',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_019',
      name: 'Pad Thai House',
      image: 'https://images.unsplash.com/photo-1562565652-a0d8f0c59eb4?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Thai',
      rating: 4.5,
      address: '901 Thai Lane, Georgetown',
      priceLevel: 2,
      isOpen: true,
    ),

    // French Restaurants
    Restaurant(
      id: 'rest_020',
      name: 'Le Petit Café',
      image: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=400&q=80',
      cuisine: 'French',
      rating: 4.7,
      address: '654 Maple Drive, French Quarter',
      priceLevel: 3,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_021',
      name: 'Café de Paris',
      image: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?auto=format&fit=crop&w=400&q=80',
      cuisine: 'French',
      rating: 4.8,
      address: '123 Eiffel Street, Penang',
      priceLevel: 4,
      isOpen: false,
    ),

    // Korean Restaurants
    Restaurant(
      id: 'rest_022',
      name: 'Seoul Kitchen',
      image: 'https://images.unsplash.com/photo-1498654896293-37aacf113fd9?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Korean',
      rating: 4.6,
      address: '789 K-Pop Street, Penang',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_023',
      name: 'BBQ Seoul',
      image: 'https://images.unsplash.com/photo-1590301157890-4810ed352733?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Korean',
      rating: 4.5,
      address: '456 Gangnam Lane, Georgetown',
      priceLevel: 3,
      isOpen: true,
    ),

    // Vietnamese Restaurants
    Restaurant(
      id: 'rest_024',
      name: 'Pho House',
      image: 'https://images.unsplash.com/photo-1555126634-323283e090fa?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Vietnamese',
      rating: 4.4,
      address: '234 Saigon Street, Penang',
      priceLevel: 1,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_026',
      name: 'Saigon Bistro',
      image: 'https://images.unsplash.com/photo-1559339352-11d035aa65de?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Vietnamese',
      rating: 4.6,
      address: '890 Vietnam Lane, Georgetown',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_027',
      name: 'Banh Mi Cafe',
      image: 'https://images.unsplash.com/photo-1591814468924-caf88d1232e1?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Vietnamese',
      rating: 4.3,
      address: '123 Ho Chi Minh Street, Penang',
      priceLevel: 1,
      isOpen: false,
    ),

    // Greek Restaurants
    Restaurant(
      id: 'rest_028',
      name: 'Athens Taverna',
      image: 'https://images.unsplash.com/photo-1529006557810-274b9b2fc783?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Greek',
      rating: 4.5,
      address: '567 Olympus Road, Penang',
      priceLevel: 3,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_029',
      name: 'Mykonos Grill',
      image: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Greek',
      rating: 4.7,
      address: '456 Santorini Street, Georgetown',
      priceLevel: 3,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_030',
      name: 'Zeus Kitchen',
      image: 'https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Greek',
      rating: 4.4,
      address: '789 Athens Avenue, Pulau Tikus',
      priceLevel: 2,
      isOpen: true,
    ),

    // Turkish Restaurants
    Restaurant(
      id: 'rest_031',
      name: 'Istanbul Kebab House',
      image: 'https://images.unsplash.com/photo-1529042410759-befb1204b468?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Turkish',
      rating: 4.6,
      address: '234 Ankara Street, Penang',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_032',
      name: 'Ottoman Palace',
      image: 'https://images.unsplash.com/photo-1590927937086-f0fc5eb1c946?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Turkish',
      rating: 4.7,
      address: '567 Sultan Lane, Georgetown',
      priceLevel: 3,
      isOpen: false,
    ),
    Restaurant(
      id: 'rest_033',
      name: 'Bosphorus Grill',
      image: 'https://images.unsplash.com/photo-1595777216528-071e0127ccbf?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Turkish',
      rating: 4.5,
      address: '890 Istanbul Road, Tanjung Tokong',
      priceLevel: 2,
      isOpen: true,
    ),

    // Lebanese Restaurants
    Restaurant(
      id: 'rest_034',
      name: 'Beirut Kitchen',
      image: 'https://images.unsplash.com/photo-1589302168068-964664d93dc0?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Lebanese',
      rating: 4.6,
      address: '123 Cedar Street, Penang',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_035',
      name: 'Phoenicia Restaurant',
      image: 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Lebanese',
      rating: 4.8,
      address: '456 Lebanon Lane, Georgetown',
      priceLevel: 3,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_036',
      name: 'Shawarma Palace',
      image: 'https://images.unsplash.com/photo-1603360946369-dc9bb6258143?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Lebanese',
      rating: 4.4,
      address: '789 Falafel Street, Pulau Tikus',
      priceLevel: 1,
      isOpen: true,
    ),

    // Spanish Restaurants
    Restaurant(
      id: 'rest_037',
      name: 'Barcelona Tapas',
      image: 'https://images.unsplash.com/photo-1515443961218-a51367888e4b?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Spanish',
      rating: 4.7,
      address: '234 Madrid Street, Penang',
      priceLevel: 3,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_038',
      name: 'Paella House',
      image: 'https://images.unsplash.com/photo-1534080564583-6be75777b70a?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Spanish',
      rating: 4.6,
      address: '567 Valencia Avenue, Georgetown',
      priceLevel: 3,
      isOpen: false,
    ),
    Restaurant(
      id: 'rest_039',
      name: 'La Rambla',
      image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Spanish',
      rating: 4.5,
      address: '890 Seville Lane, Penang',
      priceLevel: 2,
      isOpen: true,
    ),
    Restaurant(
      id: 'rest_040',
      name: 'Tapas y Vino',
      image: 'https://images.unsplash.com/photo-1559847844-5315695dadae?auto=format&fit=crop&w=400&q=80',
      cuisine: 'Spanish',
      rating: 4.4,
      address: '123 Barcelona Street, Bayan Lepas',
      priceLevel: 2,
      isOpen: true,
    ),
  ];

  // Get all restaurants
  List<Restaurant> getAllRestaurants() {
    return List.from(_allRestaurants);
  }

  // Search restaurants by query
  List<Restaurant> searchRestaurants(String query, {
    List<String>? cuisineFilters,
    String? priceRange,
  }) {
    query = query.toLowerCase();
    var results = _allRestaurants.where((restaurant) {
      // Search by name or cuisine
      bool matchesQuery = restaurant.name.toLowerCase().contains(query) ||
          restaurant.cuisine.toLowerCase().contains(query) ||
          restaurant.address.toLowerCase().contains(query);

      // Filter by cuisine
      bool matchesCuisine = cuisineFilters == null ||
          cuisineFilters.isEmpty ||
          cuisineFilters.any((filter) =>
              restaurant.cuisine.toLowerCase() == filter.toLowerCase());

      // Filter by price
      bool matchesPrice = priceRange == null ||
          priceRange == 'Any' ||
          _matchesPriceLevel(restaurant.priceLevel, priceRange);

      return matchesQuery && matchesCuisine && matchesPrice;
    }).toList();

    return results;
  }

  bool _matchesPriceLevel(int priceLevel, String priceRange) {
    switch (priceRange) {
      case '\$':
        return priceLevel == 1;
      case '\$\$':
        return priceLevel == 2;
      case '\$\$\$':
        return priceLevel == 3;
      case '\$\$\$\$':
        return priceLevel == 4;
      default:
        return true;
    }
  }

  // Get random restaurants
  List<Restaurant> getRandomRestaurants({int count = 10}) {
    var shuffled = List<Restaurant>.from(_allRestaurants)..shuffle();
    return shuffled.take(count).toList();
  }

  // Get restaurants by cuisine
  List<Restaurant> getRestaurantsByCuisine(String cuisine) {
    return _allRestaurants
        .where((r) => r.cuisine.toLowerCase() == cuisine.toLowerCase())
        .toList();
  }

  // Favorites management
  Future<void> addToFavorites(Restaurant restaurant) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    // Check if already exists
    if (!favorites.any((r) => r.id == restaurant.id)) {
      favorites.add(restaurant);
      final jsonList = favorites.map((r) => json.encode(r.toJson())).toList();
      await prefs.setStringList(_favoritesKey, jsonList);
    }
  }

  Future<void> removeFromFavorites(String restaurantId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.removeWhere((r) => r.id == restaurantId);
    final jsonList = favorites.map((r) => json.encode(r.toJson())).toList();
    await prefs.setStringList(_favoritesKey, jsonList);
  }

  Future<List<Restaurant>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_favoritesKey) ?? [];
    return jsonList
        .map((jsonStr) => Restaurant.fromJson(json.decode(jsonStr)))
        .toList();
  }

  Future<bool> isFavorite(String restaurantId) async {
    final favorites = await getFavorites();
    return favorites.any((r) => r.id == restaurantId);
  }

  // Get restaurant by ID
  Restaurant? getRestaurantById(String id) {
    try {
      return _allRestaurants.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }
}

// Global instance
final dummyRestaurantService = DummyRestaurantService();
