'use strict';

// Reject extra fields and oversized/malformed callable requests before touching
// Firestore or awarding points. Keep this dependency-free for fast Node tests.
function validateMissionPayload(data) {
  if (!data || typeof data !== 'object' || Array.isArray(data)) return false;
  const keys = ['missionId', 'mode', 'questionId', 'answer'];
  if (Object.keys(data).length !== keys.length ||
      !keys.every(k => Object.hasOwn(data, k))) return false;
  if (!['order','match','orbit'].includes(data.missionId) ||
      !['junior','explorer'].includes(data.mode) ||
      typeof data.questionId !== 'string' ||
      !/^(order|match|orbit)-[je][1-9][0-9]?$/.test(data.questionId) ||
      !Array.isArray(data.answer) || data.answer.length < 1 ||
      data.answer.length > 8 ||
      !data.answer.every(v => typeof v === 'string' && v.length >= 1 && v.length <= 30)) {
    return false;
  }
  return true;
}

module.exports = { validateMissionPayload };
