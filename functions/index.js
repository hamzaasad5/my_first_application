const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

// Cloud Function: Send notification when appointment status changes
exports.sendAppointmentNotification = functions.firestore
    .document("appointments/{appointmentId}")
    .onUpdate(async (change, context) => {
      const beforeData = change.before.data();
      const afterData = change.after.data();

      // Only send if status changed
      if (beforeData.status === afterData.status) {
        return null;
      }

      const patientId = afterData.patientId;
      const doctorName = afterData.doctorName || "Doctor";
      const status = afterData.status;

      const title = "Appointment Update";
      let body = "";

      if (status === "confirmed") {
        body = `Your appointment with ${doctorName} is confirmed.`;
      } else if (status === "rejected") {
        body = `Your appointment with ${doctorName} was rejected.`;
      } else {
        return null; // Ignore other status changes
      }

      // Get patient FCM token
      const patientDoc = await admin
          .firestore()
          .collection("users")
          .doc(patientId)
          .get();

      if (!patientDoc.exists) {
        console.log("Patient not found");
        return null;
      }

      const fcmToken = patientDoc.data().fcmToken;
      if (!fcmToken) {
        console.log("No FCM token for patient");
        return null;
      }

      // Send push notification
      const payload = {
        notification: {
          title: title,
          body: body,
        },
        data: {
          type: "appointment",
          appointmentId: context.params.appointmentId,
          click_action: "FLUTTER_NOTIFICATION_CLICK",
        },
      };

      try {
        await admin.messaging().sendToDevice(fcmToken, payload);
        console.log("Notification sent to", patientId);

        // Store in Firestore "notifications" collection
        await admin.firestore().collection("notifications").add({
          userId: patientId,
          title: title,
          body: body,
          type: "appointment",
          appointmentId: context.params.appointmentId,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
          isRead: false,
        });

        return null;
      } catch (error) {
        console.error("Error sending notification:", error);
        return null;
      }
    });
