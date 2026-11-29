const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { logger } = require('firebase-functions');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

const { recipientOf, buildPush, invalidTokens } = require('./push');

initializeApp();

/** Sends a push to the other chat member whenever a message is created. */
exports.notifyNewMessage = onDocumentCreated(
  'chats/{chatId}/messages/{messageId}',
  async (event) => {
    const message = event.data && event.data.data();
    if (!message) return;

    const { chatId } = event.params;
    const senderId = message.senderId;
    const recipientId = recipientOf(chatId, senderId);
    if (!recipientId) {
      logger.warn('Unexpected chat id or sender', { chatId, senderId });
      return;
    }

    const db = getFirestore();
    const [recipient, sender] = await Promise.all([
      db.doc(`users/${recipientId}`).get(),
      db.doc(`users/${senderId}`).get(),
    ]);
    const tokens = (recipient.get('fcmTokens') || []).filter(Boolean);
    if (tokens.length === 0) return;

    const response = await getMessaging().sendEachForMulticast(
      buildPush({
        tokens,
        chatId,
        senderId,
        senderName: sender.get('name'),
        message,
      }),
    );

    const dead = invalidTokens(tokens, response.responses);
    if (dead.length > 0) {
      await recipient.ref.update({ fcmTokens: FieldValue.arrayRemove(...dead) });
      logger.info(`Removed ${dead.length} stale token(s)`, { recipientId });
    }
  },
);
