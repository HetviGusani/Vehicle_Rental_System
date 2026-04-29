const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.autoReleaseVehicles = functions.pubsub
  .schedule("30 18 * * *")
  .timeZone("Asia/Kolkata")
  .onRun(async (context) => {
    const db = admin.firestore();
    const now = admin.firestore.Timestamp.now();

    const snapshot = await db
      .collection("Active Bookings")
      .where("endDate", "<", now)
      .where("status", "==", "active")
      .get();

    if (snapshot.empty) {
      console.log("No expired bookings.");
      return null;
    }

    const batch = db.batch();

    for (const doc of snapshot.docs) {
      const booking = doc.data();
      const vehicleId = booking.vehicleId;

      if (vehicleId) {
        const vehicleRef = db.collection("vehicle").doc(vehicleId);
        batch.update(vehicleRef, { availability: "Available" });
      }

      batch.delete(doc.ref);
    }

    await batch.commit();
    console.log(`Released ${snapshot.size} vehicle(s).`);
    return null;
  });