import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:homeli/core/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:homeli/core/features/auth/presentation/screens/registration/otp_verification.dart';
import 'package:homeli/core/features/auth/presentation/screens/registration/role_setup_screen.dart';
import 'package:homeli/core/features/auth/presentation/screens/registration/sign_in_screen.dart';
import 'package:homeli/core/features/auth/presentation/screens/registration/sign_up_screen.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/create_listing_flow_screen.dart';
import 'package:homeli/core/features/shared/identity/presentation/screens/activate_role_screen.dart';
import 'package:homeli/core/features/shared/notifications/widgets/notification_settings.dart';
import 'package:homeli/core/features/shared/settings/presentation/screens/account_settings_screen.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/booking_requests_screen.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/lister_dashboard_screen.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/property_review_screen.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/trust_verification_screen.dart';
import 'package:homeli/core/features/messaging/presentation/screens/chat_screens.dart';
import 'package:homeli/core/features/messaging/presentation/screens/message_list_screen.dart';
import 'package:homeli/core/features/seeker%20role/models/listing_detail_model.dart';
import 'package:homeli/core/features/seeker%20role/presentation/screens/booking_detail_screen.dart';
import 'package:homeli/core/features/seeker%20role/presentation/screens/booking_screen.dart';
import 'package:homeli/core/features/seeker%20role/presentation/screens/leave_review_screen.dart';
import 'package:homeli/core/features/seeker%20role/presentation/screens/listing_details_screen.dart';
import 'package:homeli/core/features/seeker%20role/presentation/screens/saved_santuary_screen.dart';
import 'package:homeli/core/features/seeker%20role/presentation/screens/search_filter_screen.dart';
import 'package:homeli/core/features/seeker%20role/presentation/screens/seeker_home_screen.dart';
import 'package:homeli/core/features/shared/notifications/notification_screen.dart';
import 'package:homeli/core/features/shared/settings/presentation/screens/direct_payout_screen.dart';
import 'package:homeli/core/features/shared/settings/presentation/screens/edit_identity_screen.dart';
import 'package:homeli/core/features/shared/settings/presentation/screens/faq_screen.dart';
import 'package:homeli/core/widgets/app_shell.dart';

enum UserRole { seeker, lister }

class SignUpRouteArguments {
  final UserRole role;

  SignUpRouteArguments({required this.role});
}

class OtpRouteArguments {
  final String firstName;
  final String emailAddress;
  final UserRole role;

  OtpRouteArguments({
    required this.firstName,
    required this.emailAddress,
    required this.role,
  });
}

class SeekerHomeRouteArguments {
  final String firstName;

  SeekerHomeRouteArguments({required this.firstName});
}

class EditIdentityRouteArguments {
  final String fullName;
  final String phoneNumber;
  final String emailAddress;

  EditIdentityRouteArguments({
    required this.fullName,
    required this.phoneNumber,
    required this.emailAddress,
  });
}

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static const onboarding = '/';
  static const hasSeenOnboardingPreferenceKey = 'hasSeenOnboarding';
  static const roleSetup = '/auth/role-setup';
  static const signIn = '/auth/sign-in';
  static const signUp = '/auth/sign-up';
  static const otpVerification = '/auth/otp-verification';
  static const seekerHome = '/seeker/home';
  static const seekerBookings = '/seeker/bookings';
  static const seekerBookingDetail = '/seeker/booking-detail';
  static const seekerLeaveReview = '/seeker/leave-review';
  static const seekerListingDetails = '/seeker/listing-details';
  static const seekerSavedSanctuaries = '/seeker/saved-sanctuaries';
  static const seekerSearchFilters = '/seeker/search-filters';
  static const accountSettings = '/shared/account-settings';
  static const editIdentityScreen = '/shared/edit-identity';
  static const listerHome = '/lister/home';
  static const listerAddListing = '/lister/add-listing';
  static const listerBookingRequests = '/lister/booking-requests';
  static const listerPropertyReviews = '/lister/property-reviews';
  static const listerTrustVerification = '/lister/verification';
  static const messages = '/messaging/messages';
  static const chat = '/messaging/chat';
  static const notifications = '/shared/notifications';
  static const notificationSettings = '/shared/notification-settings';
  static const support = '/shared/support';
  static const activateRole = '/shared/activate-role';
  static const payout = '/shared/payout';
  static const faq = '/shared/faq';
  static String initialLocation = onboarding;

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: onboarding,
        builder: (context, state) => OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth',
        redirect: (context, state) =>
            state.uri.path == '/auth' ? roleSetup : null,
        routes: [
          GoRoute(
            path: 'role-setup',
            builder: (context, state) => RoleSetupScreen(),
          ),
          GoRoute(path: 'sign-in', builder: (context, state) => SignInScreen()),
          GoRoute(
            path: 'sign-up',
            builder: (context, state) {
              final arguments = state.extra is SignUpRouteArguments
                  ? state.extra! as SignUpRouteArguments
                  : SignUpRouteArguments(role: UserRole.seeker);
              return SignUpScreen(roleName: _roleName(arguments.role));
            },
          ),
          GoRoute(
            path: 'otp-verification',
            builder: (context, state) {
              final arguments = state.extra is OtpRouteArguments
                  ? state.extra! as OtpRouteArguments
                  : OtpRouteArguments(
                      firstName: 'User',
                      emailAddress: '',
                      role: UserRole.seeker,
                    );
              return OtpVerification(
                firstName: arguments.firstName,
                emailAddress: arguments.emailAddress,
                roleName: _roleName(arguments.role),
              );
            },
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: seekerHome,
                builder: (context, state) {
                  final arguments = state.extra;
                  final firstName = arguments is SeekerHomeRouteArguments
                      ? arguments.firstName
                      : 'User';
                  return SeekerHomeScreen(firstName: firstName);
                },
              ),
              GoRoute(
                path: listerHome,
                builder: (context, state) => ListerDashboardScreen(),
              ),
              GoRoute(
                path: listerAddListing,
                builder: (context, state) => CreateListingFlowScreen(),
              ),
              GoRoute(
  path: '/lister/edit-listing/:id',
  parentNavigatorKey: _rootNavigatorKey,
  builder: (context, state) => CreateListingFlowScreen(listingId: state.pathParameters['id']),
),
              GoRoute(
                path: listerPropertyReviews,
                builder: (context, state) => PropertyReviewsScreen(),
              ),
              GoRoute(
                path: listerTrustVerification,
                builder: (context, state) => TrustVerificationScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: seekerBookings,
                builder: (context, state) => MyBookingsScreen(),
              ),
              GoRoute(
                path: listerBookingRequests,
                builder: (context, state) => BookingRequestsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: seekerSavedSanctuaries,
                builder: (context, state) => SavedSanctuariesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: messages,
                builder: (context, state) => MessagesListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: accountSettings,
                builder: (context, state) => AccountSettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/seeker/booking-detail',
        builder: (context, state) => BookingDetailScreen(),
      ),

      GoRoute(
        path: '/seeker/leave-review',
        builder: (context, state) => LeaveReviewScreen(),
      ),
      GoRoute(
        path: '/seeker/listing-details',
        builder: (context, state) => ListingDetailScreen(
          listing: state.extra is ListingDetailModel
              ? state.extra! as ListingDetailModel
              : listingDetailData,
        ),
      ),

      GoRoute(
        path: seekerSearchFilters,
        builder: (context, state) => SearchFiltersScreen(),
      ),
      GoRoute(
        path: '/messaging/chat',
        builder: (context, state) => ChatScreen(),
      ),
      GoRoute(
        path: editIdentityScreen,
        builder: (context, state) => EditIdentityScreen(),
      ),
      GoRoute(
        path: '/shared',
        redirect: (context, state) =>
            state.uri.path == '/shared' ? notifications : null,
        routes: [
          GoRoute(
            path: 'notifications',
            builder: (context, state) => NotificationScreen(),
          ),
          GoRoute(
            path: 'notification-settings',
            builder: (context, state) => NotificationSettings(),
          ),
          GoRoute(
            path: payout,
            builder: (context, state) => DirectPayoutScreen(),
          ),
          GoRoute(
            path: 'activate-role',
            builder: (context, state) => ActivateRoleScreen(
              fullName: 'User',
              avatarPath: '',
              memberSince: '2024',
              reviewCount: 0,
              isGovIdVerified: false,
              email: '',
              phone: '',
            ),
          ),
          GoRoute(
            path: faq,
            builder: (context, state) => FaqScreen(),
          ),
        ],
      ),
    ],
  );

  static String _roleName(UserRole role) {
    return role == UserRole.lister ? 'LISTER' : 'SEEKER';
  }
}
