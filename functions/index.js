const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

// Send notification when user is added to a trip
exports.sendTripInvitation = functions.firestore
  .document('trips/{tripId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    const newParticipants = after.participants.filter(
      id => !before.participants.includes(id)
    );

    if (newParticipants.length === 0) return;

    const tripName = after.name;
    const tripId = context.params.tripId;

    // Get FCM tokens for new participants
    const usersSnapshot = await admin.firestore()
      .collection('users')
      .where(admin.firestore.FieldPath.documentId(), 'in', newParticipants)
      .get();

    const tokens = [];
    usersSnapshot.forEach(doc => {
      const fcmToken = doc.data().fcmToken;
      if (fcmToken) tokens.push(fcmToken);
    });

    if (tokens.length === 0) return;

    // Send notification
    const message = {
      notification: {
        title: 'Trip Invitation',
        body: `You've been invited to ${tripName}!`
      },
      data: {
        tripId: tripId,
        type: 'trip_invitation'
      },
      tokens: tokens
    };

    try {
      await admin.messaging().sendMulticast(message);
      console.log('Notifications sent successfully');
    } catch (error) {
      console.error('Error sending notifications:', error);
    }
  });

// Send notification when new expense is added
exports.notifyExpenseAdded = functions.firestore
  .document('expenses/{expenseId}')
  .onCreate(async (snap, context) => {
    const expense = snap.data();
    const tripId = expense.tripId;

    // Get trip details
    const tripDoc = await admin.firestore()
      .collection('trips')
      .doc(tripId)
      .get();

    if (!tripDoc.exists) return;

    const trip = tripDoc.data();
    const paidByUserId = expense.paidBy;

    // Get payer's name
    const payerDoc = await admin.firestore()
      .collection('users')
      .doc(paidByUserId)
      .get();

    const payerName = payerDoc.exists ? payerDoc.data().displayName : 'Someone';

    // Notify all participants except the payer
    const participantsToNotify = trip.participants.filter(id => id !== paidByUserId);

    if (participantsToNotify.length === 0) return;

    // Get FCM tokens
    const usersSnapshot = await admin.firestore()
      .collection('users')
      .where(admin.firestore.FieldPath.documentId(), 'in', participantsToNotify)
      .get();

    const tokens = [];
    usersSnapshot.forEach(doc => {
      const fcmToken = doc.data().fcmToken;
      if (fcmToken) tokens.push(fcmToken);
    });

    if (tokens.length === 0) return;

    // Send notification
    const message = {
      notification: {
        title: 'New Expense Added',
        body: `${payerName} added a $${expense.amount} expense to ${trip.name}`
      },
      data: {
        tripId: tripId,
        expenseId: context.params.expenseId,
        type: 'expense_added'
      },
      tokens: tokens
    };

    try {
      await admin.messaging().sendMulticast(message);
      console.log('Expense notifications sent successfully');
    } catch (error) {
      console.error('Error sending expense notifications:', error);
    }
  });

// Send notification when trip is updated
exports.notifyTripUpdate = functions.firestore
  .document('trips/{tripId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    // Only notify if days/places were updated (not on every update)
    const daysChanged = JSON.stringify(before.days) !== JSON.stringify(after.days);

    if (!daysChanged) return;

    const tripId = context.params.tripId;
    const tripName = after.name;

    // Get all participants
    const usersSnapshot = await admin.firestore()
      .collection('users')
      .where(admin.firestore.FieldPath.documentId(), 'in', after.participants)
      .get();

    const tokens = [];
    usersSnapshot.forEach(doc => {
      const fcmToken = doc.data().fcmToken;
      if (fcmToken) tokens.push(fcmToken);
    });

    if (tokens.length === 0) return;

    // Send notification
    const message = {
      notification: {
        title: 'Trip Updated',
        body: `${tripName} itinerary has been updated`
      },
      data: {
        tripId: tripId,
        type: 'trip_updated'
      },
      tokens: tokens
    };

    try {
      await admin.messaging().sendMulticast(message);
      console.log('Trip update notifications sent successfully');
    } catch (error) {
      console.error('Error sending trip update notifications:', error);
    }
  });

// Clean up old trips (scheduled function)
exports.cleanupOldTrips = functions.pubsub
  .schedule('every 24 hours')
  .onRun(async (context) => {
    const cutoffDate = new Date();
    cutoffDate.setMonth(cutoffDate.getMonth() - 6); // 6 months ago

    const oldTripsSnapshot = await admin.firestore()
      .collection('trips')
      .where('endDate', '<', cutoffDate)
      .where('archived', '==', true)
      .get();

    const batch = admin.firestore().batch();

    oldTripsSnapshot.forEach(doc => {
      batch.delete(doc.ref);
    });

    await batch.commit();

    console.log(`Cleaned up ${oldTripsSnapshot.size} old trips`);
  });
