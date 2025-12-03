import * as functions from 'firebase-functions';
import Stripe from 'stripe';
import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

initializeApp();

const db = getFirestore();

// Set your Stripe secret key via environment config:
// firebase functions:config:set stripe.secret="sk_test_..."
const stripeSecret = functions.config().stripe?.secret as string | undefined;

if (!stripeSecret) {
  // eslint-disable-next-line no-console
  console.warn('Stripe secret key is not configured. Set functions.config().stripe.secret');
}

const stripe = new Stripe(stripeSecret || '', {
  apiVersion: '2023-10-16',
});

interface CreatePaymentIntentData {
  amount: number; // in smallest currency unit (e.g. cents)
  currency: string;
  userId: string;
  type: 'reservation' | 'restaurant';
  relatedReservationId?: string;
  restaurantOrderId?: string;
}

export const createPaymentIntent = functions.https.onCall(
  async (data: CreatePaymentIntentData, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'Authentication is required.'
      );
    }

    const { amount, currency, userId, type, relatedReservationId, restaurantOrderId } =
      data;

    if (!stripeSecret) {
      throw new functions.https.HttpsError(
        'failed-precondition',
        'Stripe is not configured on the backend.'
      );
    }

    if (context.auth.uid !== userId) {
      throw new functions.https.HttpsError(
        'permission-denied',
        'You can only create payments for your own user.'
      );
    }

    if (!amount || amount <= 0) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Amount must be greater than zero.'
      );
    }

    try {
      const paymentIntent = await stripe.paymentIntents.create({
        amount,
        currency,
        metadata: {
          userId,
          type,
          relatedReservationId: relatedReservationId ?? '',
          restaurantOrderId: restaurantOrderId ?? '',
        },
      });

      const paymentDocRef = await db.collection('payments').add({
        userId,
        amount,
        currency,
        status: 'created',
        timestamp: new Date(),
        paymentMethod: null,
        relatedReservationId: relatedReservationId ?? null,
        restaurantOrderId: restaurantOrderId ?? null,
        paymentIntentId: paymentIntent.id,
      });

      return {
        clientSecret: paymentIntent.client_secret,
        paymentId: paymentDocRef.id,
      };
    } catch (error: any) {
      // eslint-disable-next-line no-console
      console.error('Error creating payment intent', error);
      throw new functions.https.HttpsError(
        'internal',
        error?.message || 'Failed to create Stripe payment intent.'
      );
    }
  }
);


