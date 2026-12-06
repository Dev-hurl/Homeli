import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

String friendlyAuthError(Object error) {
  // Network failures that Supabase wraps itself
  if (error is AuthRetryableFetchException) {
    return 'Can\'t reach the server. Check your internet connection and try again.';
  }

  if (error is AuthException) {
    // Supabase answered but is having trouble (HTTP 5xx)
    final status = int.tryParse(error.statusCode ?? '');
    if (status != null && status >= 500) {
      return 'Homeli is having trouble right now. Please try again in a few minutes.';
    }

    switch (error.code) {
      case 'invalid_credentials':
        return 'Invalid login credentials';
      case 'email_not_confirmed':
        return 'Please confirm your email before signing in.';
      case 'over_email_send_rate_limit':
        return 'Too many attempts. Please wait a while and try again.';
    }
    return error.message; // other auth messages are already readable
  }

  // Raw network failures that escape unwrapped (this is your "Failed to fetch")
  if (error is http.ClientException ||
      error is SocketException ||
      error is TimeoutException) {
    return 'Can\'t reach the server. Check your internet connection and try again.';
  }

  return 'Something went wrong. Please try again.';
}
