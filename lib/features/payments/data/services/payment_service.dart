import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import '../../domain/entities/payment_record.dart';

/// High-level payment service responsible for orchestrating payments with Stripe.
///
/// It calls a Firebase Cloud Function to create a PaymentIntent, then presents
/// Stripe's payment UI and updates the payment record in Firestore.
class PaymentService {
  PaymentService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  /// Initializes Stripe. Call this once on app start.
  static Future<void> initialize() async {
    // TODO: Replace with your real Stripe publishable key (test mode).
    // Stripe.publishableKey = 'pk_test_XXXX';
    await Stripe.instance.applySettings();
  }

  /// Creates and confirms a payment for a reservation.
  Future<PaymentResult> payForReservation({
    required String reservationId,
    required int amount,
    required String currency,
  }) async {
    return _createAndConfirmPayment(
      amount: amount,
      currency: currency,
      type: 'reservation',
      relatedReservationId: reservationId,
    );
  }

  /// Creates and confirms a payment for a restaurant order.
  Future<PaymentResult> payForRestaurantOrder({
    required String orderId,
    required int amount,
    required String currency,
  }) async {
    return _createAndConfirmPayment(
      amount: amount,
      currency: currency,
      type: 'restaurant',
      restaurantOrderId: orderId,
    );
  }

  Future<PaymentResult> _createAndConfirmPayment({
    required int amount,
    required String currency,
    required String type,
    String? relatedReservationId,
    String? restaurantOrderId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User must be signed in to perform payments.');
    }

    final callable = _functions.httpsCallable('createPaymentIntent');
    final response = await callable.call(<String, dynamic>{
      'amount': amount,
      'currency': currency,
      'userId': user.uid,
      'type': type,
      'relatedReservationId': relatedReservationId,
      'restaurantOrderId': restaurantOrderId,
    });

    final data = response.data;
    final clientSecret = data['clientSecret'] as String;
    final paymentId = data['paymentId'] as String;

    try {
      // Use the PaymentSheet for a smooth card entry experience.
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'GrandStay Hotel',
          style: ThemeMode.system,
        ),
      );

      await Stripe.instance.presentPaymentSheet();

      // Update Firestore payment record to success.
      await _firestore.collection('payments').doc(paymentId).update(<String, dynamic>{
        'status': 'success',
        'timestamp': FieldValue.serverTimestamp(),
        // For a full implementation, you can use webhooks or additional API
        // calls to retrieve the final payment method details.
        'paymentMethod': 'card',
      });

      return PaymentResult(
        success: true,
        paymentId: paymentId,
        clientSecret: clientSecret,
      );
    } on StripeException catch (e) {
      await _firestore.collection('payments').doc(paymentId).update(<String, dynamic>{
        'status': 'failed',
        'timestamp': FieldValue.serverTimestamp(),
        'paymentMethod': null,
      });

      return PaymentResult(
        success: false,
        paymentId: paymentId,
        clientSecret: clientSecret,
        errorMessage: e.error.message,
      );
    } catch (e) {
      await _firestore.collection('payments').doc(paymentId).update(<String, dynamic>{
        'status': 'failed',
        'timestamp': FieldValue.serverTimestamp(),
        'paymentMethod': null,
      });

      return PaymentResult(
        success: false,
        paymentId: paymentId,
        clientSecret: clientSecret,
        errorMessage: e.toString(),
      );
    }
  }
}


