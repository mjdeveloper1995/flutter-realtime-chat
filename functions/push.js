// Pure helpers for the push function, kept separate so they are easy to test.

/** The other member of a 1:1 chat id like "uidA_uidB". */
function recipientOf(chatId, senderId) {
  const members = chatId.split('_');
  if (members.length !== 2 || !members.includes(senderId)) return null;
  return members[0] === senderId ? members[1] : members[0];
}

/** Notification text for a message document. */
function previewOf(message) {
  if (message.imageUrl) return '📷 Photo';
  const text = (message.text || '').trim();
  return text.length > 120 ? `${text.slice(0, 117)}...` : text;
}

/** FCM multicast payload for one chat message. */
function buildPush({ tokens, chatId, senderId, senderName, message }) {
  return {
    tokens,
    notification: { title: senderName || 'New message', body: previewOf(message) },
    data: { chatId, senderId },
    android: {
      priority: 'high',
      notification: { tag: chatId },
    },
    apns: { payload: { aps: { sound: 'default', 'thread-id': chatId } } },
  };
}

/** Tokens FCM says are no longer valid, so we can clean them up. */
function invalidTokens(tokens, responses) {
  const dead = new Set([
    'messaging/invalid-registration-token',
    'messaging/registration-token-not-registered',
  ]);
  return tokens.filter((_, i) => {
    const r = responses[i];
    return r && !r.success && r.error && dead.has(r.error.code);
  });
}

module.exports = { recipientOf, previewOf, buildPush, invalidTokens };
