import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
admin.initializeApp();

export const notifyKiss = functions.firestore
  .document("pairs/{pairId}/kisses/{kissId}")
  .onCreate(async (snap, context) => {
    const pairId = context.params.pairId as string;
    const data = snap.data();
    const sender = data.sender as string;
    const tokensSnap = await admin.firestore().collection("pairs").doc(pairId).get();
    const pair = tokensSnap.data() || {} as any;
    const tokens: string[] = (pair.tokens || []).filter((t: any) => t.uid !== sender).map((t: any) => t.token);
    if (!tokens.length) return;
    await admin.messaging().sendEachForMulticast({
      tokens,
      notification: { title: "Daylove", body: "Kiss 💋" },
      data: { type: "kiss", pairId }
    });
  });

export const notifyMoodUpdate = functions.firestore
  .document("moods/{pairId}/entries/{uid}")
  .onWrite(async (change, context) => {
    const pairId = context.params.pairId as string;
    const tokensSnap = await admin.firestore().collection("pairs").doc(pairId).get();
    const pair = tokensSnap.data() || {} as any;
    const tokens: string[] = (pair.tokens || []).map((t: any) => t.token);
    if (!tokens.length) return;
    await admin.messaging().sendEachForMulticast({
      tokens,
      data: { type: "mood_update", pairId },
      apns: { headers: { "apns-push-type": "background", "apns-priority": "5" } }
    });
  });

export const scheduleReminders = functions.pubsub.schedule("every 1 hours").onRun(async () => {
  // Scan upcoming plans and send notifications as needed
  return null;
});