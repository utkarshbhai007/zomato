import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'screens/auth/restaurant_login_screen.dart';
import 'screens/onboarding/restaurant_onboarding_wizard.dart';
import 'screens/onboarding/application_status_screen.dart';
import 'screens/dashboard/restaurant_dashboard_screen.dart';

void main() {
  runApp(const RestaurantApp());
}

enum RestaurantAppFlow {
  auth,
  onboarding,
  status,
  dashboard,
}

class RestaurantApp extends StatefulWidget {
  final RestaurantAppFlow initialFlow;
  final UserModel? initialUser;
  final RestaurantModel? initialRestaurant;

  const RestaurantApp({
    super.key,
    this.initialFlow = RestaurantAppFlow.auth,
    this.initialUser,
    this.initialRestaurant,
  });

  @override
  State<RestaurantApp> createState() => _RestaurantAppState();
}

class _RestaurantAppState extends State<RestaurantApp> {
  final AuthRepository _authRepo = FirestoreAuthRepository();
  final RestaurantRepository _restaurantRepo = FirestoreRestaurantRepository();

  late RestaurantAppFlow _currentFlow;
  UserModel? _currentUser;
  RestaurantModel? _currentRestaurant;

  @override
  void initState() {
    super.initState();
    _currentFlow = widget.initialFlow;
    _currentUser = widget.initialUser;
    _currentRestaurant = widget.initialRestaurant;
  }

  void _handleLoginSuccess(UserModel user) async {
    _currentUser = user;
    final res = await _restaurantRepo.getOwnerRestaurant(user.uid);
    if (res.isSuccess && res.successOrNull != null) {
      final rest = res.successOrNull!;
      _currentRestaurant = rest;
      if (rest.status == RestaurantStatus.approved) {
        setState(() => _currentFlow = RestaurantAppFlow.dashboard);
      } else {
        setState(() => _currentFlow = RestaurantAppFlow.status);
      }
    } else {
      setState(() => _currentFlow = RestaurantAppFlow.onboarding);
    }
  }

  void _handleLogout() async {
    await _authRepo.signOut();
    setState(() {
      _currentUser = null;
      _currentRestaurant = null;
      _currentFlow = RestaurantAppFlow.auth;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restaurant Partner App',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: _buildCurrentFlowWidget(),
    );
  }

  Widget _buildCurrentFlowWidget() {
    switch (_currentFlow) {
      case RestaurantAppFlow.auth:
        return RestaurantLoginScreen(
          authRepo: _authRepo,
          onLoginSuccess: _handleLoginSuccess,
        );

      case RestaurantAppFlow.onboarding:
        return RestaurantOnboardingWizard(
          user: _currentUser ??
              UserModel(
                uid: 'owner_demo',
                role: UserRole.restaurantOwner,
                name: 'Chef Rajesh',
                phone: '+919876543210',
                email: 'rajesh@spicejunction.com',
                createdAt: DateTime.now(),
              ),
          restaurantRepo: _restaurantRepo,
          existingDraft: _currentRestaurant,
          onSubmitted: (submittedRestaurant) {
            setState(() {
              _currentRestaurant = submittedRestaurant;
              _currentFlow = RestaurantAppFlow.status;
            });
          },
        );

      case RestaurantAppFlow.status:
        return ApplicationStatusScreen(
          restaurant: _currentRestaurant ??
              const RestaurantModel(
                id: 'rest_pending_1',
                ownerId: 'owner_demo',
                name: 'Royal Spice Kitchen',
                description: 'Authentic Biryanis & Gravies',
                cuisines: ['Biryani', 'North Indian'],
                lat: 12.9716,
                lng: 77.5946,
                address: '100ft Road, Indiranagar, Bengaluru',
                status: RestaurantStatus.pending,
                openingTime: '09:00',
                closingTime: '23:00',
                fssaiLicense: '11223344556677',
              ),
          onProceedToDashboard: () {
            setState(() => _currentFlow = RestaurantAppFlow.dashboard);
          },
          onEditAndResubmit: () {
            setState(() => _currentFlow = RestaurantAppFlow.onboarding);
          },
          onLogout: _handleLogout,
        );

      case RestaurantAppFlow.dashboard:
        return RestaurantDashboardScreen(
          onLogout: _handleLogout,
          restaurant: _currentRestaurant,
        );
    }
  }
}
