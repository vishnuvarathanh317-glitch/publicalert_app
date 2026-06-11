const functions = require('firebase-functions');
const admin     = require('firebase-admin');
admin.initializeApp();

// Triggered whenever a driver creates a new alert in Firestore
exports.notifyNearbyUsers = functions.firestore
  .document('driver_alerts/{alertId}')
  .onCreate(async (snap, context) => {

    const alert = snap.data();
    if (!alert.active) return null;

    const driverLat = alert.latitude;
    const driverLng = alert.longitude;
    const RADIUS_KM  = 2;

    // Get all registered public users
    const usersSnap = await admin.firestore()
      .collection('public_users').get();

    const tokens = [];

    usersSnap.forEach(doc => {
      const user = doc.data();
      const dist = getDistanceKm(
        driverLat, driverLng,
        user.latitude, user.longitude
      );
      if (dist <= RADIUS_KM && user.fcmToken) {
        tokens.push(user.fcmToken);
      }
    });

    if (tokens.length === 0) return null;

    // Send FCM to all users within 2km
    const message = {
      tokens: tokens,
      notification: {
        title: '🚨 Ambulance Alert!',
        body:  'An ambulance is activating emergency mode near you!',
      },
      android: {
        priority: 'high',
        notification: {
          sound:       'default',
          channelId:   'emergency_channel',
          priority:    'max',
          defaultSound: true,
          defaultVibrateTimings: true,
        },
      },
    };

    const response = await admin.messaging().sendEachForMulticast(message);
    console.log(`Sent to ${response.successCount} users within 2km`);
    return null;
  });

// Haversine formula — calculates distance in km between two GPS points
function getDistanceKm(lat1, lng1, lat2, lng2) {
  const R    = 6371;
  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);
  const a    =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) *
    Math.sin(dLng / 2) * Math.sin(dLng / 2);
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}
function toRad(deg) { return deg * (Math.PI / 180); }
