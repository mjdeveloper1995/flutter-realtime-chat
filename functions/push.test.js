const test = require('node:test');
const assert = require('node:assert/strict');
const { recipientOf, previewOf, buildPush, invalidTokens } = require('./push');

test('recipientOf returns the other member', () => {
  assert.equal(recipientOf('a_b', 'a'), 'b');
  assert.equal(recipientOf('a_b', 'b'), 'a');
  assert.equal(recipientOf('a_b', 'c'), null);
  assert.equal(recipientOf('abc', 'abc'), null);
});

test('previewOf handles photos and long text', () => {
  assert.equal(previewOf({ imageUrl: 'x', text: '' }), '📷 Photo');
  assert.equal(previewOf({ text: '  hi  ' }), 'hi');
  assert.equal(previewOf({ text: 'x'.repeat(200) }).length, 120);
});

test('buildPush carries chat data for deep links', () => {
  const p = buildPush({
    tokens: ['t1'],
    chatId: 'a_b',
    senderId: 'a',
    senderName: 'Asha',
    message: { text: 'Hello' },
  });
  assert.deepEqual(p.data, { chatId: 'a_b', senderId: 'a' });
  assert.equal(p.notification.title, 'Asha');
  assert.equal(p.notification.body, 'Hello');
});

test('invalidTokens keeps only dead tokens', () => {
  const tokens = ['ok', 'dead', 'flaky'];
  const responses = [
    { success: true },
    { success: false, error: { code: 'messaging/registration-token-not-registered' } },
    { success: false, error: { code: 'messaging/internal-error' } },
  ];
  assert.deepEqual(invalidTokens(tokens, responses), ['dead']);
});
