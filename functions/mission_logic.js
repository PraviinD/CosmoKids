'use strict';
// Trusted question IDs and answer keys. Never rely on the client's answer key.
// Ranked points remain limited to one successful award per mission type + mode.
const challenges = Object.freeze({
  junior: Object.freeze({
    order: Object.freeze([
      {id:'order-j1', correct:['Mercury','Venus','Earth','Mars']},
    ]),
    match: Object.freeze([
      {id:'match-j1', correct:['Saturn']},
      {id:'match-j2', correct:['Mars']},
      {id:'match-j3', correct:['Earth']},
      {id:'match-j4', correct:['Jupiter']},
      {id:'match-j5', correct:['Mercury']},
    ]),
    orbit: Object.freeze([
      {id:'orbit-j1', correct:['Mars']},
      {id:'orbit-j2', correct:['Venus']},
      {id:'orbit-j3', correct:['Neptune']},
      {id:'orbit-j4', correct:['Earth']},
      {id:'orbit-j5', correct:['Uranus']},
    ]),
  }),
  explorer: Object.freeze({
    order: Object.freeze([
      {id:'order-e1', correct:['Mercury','Venus','Earth','Mars','Jupiter','Saturn','Uranus','Neptune']},
    ]),
    match: Object.freeze([
      {id:'match-e1', correct:['Jupiter']},
      {id:'match-e2', correct:['Saturn']},
      {id:'match-e3', correct:['Jupiter']},
      {id:'match-e4', correct:['Venus']},
      {id:'match-e5', correct:['Neptune']},
    ]),
    orbit: Object.freeze([
      {id:'orbit-e1', correct:['Uranus']},
      {id:'orbit-e2', correct:['Neptune']},
      {id:'orbit-e3', correct:['Mercury']},
      {id:'orbit-e4', correct:['Mars']},
      {id:'orbit-e5', correct:['Uranus']},
    ]),
  }),
});

// Freeze nested answer arrays and individual questions, not only the banks.
// This prevents accidental in-process mutation of trusted answer keys.
for (const kinds of Object.values(challenges)) {
  for (const bank of Object.values(kinds)) {
    for (const question of bank) {
      Object.freeze(question.correct);
      Object.freeze(question);
    }
  }
}

/**
 * Check one answer. The questionId is required and checked against the
 * server-owned bank for this mission and difficulty.
 */
function judge(missionId,mode,answer,questionId){
  if (typeof missionId !== 'string' || typeof mode !== 'string' || !Array.isArray(answer)) {
    return {valid:false,correct:false,points:0};
  }
  const level = Object.hasOwn(challenges, mode)
  ? challenges[mode]
  : null;

const bank = level && Object.hasOwn(level, missionId)
  ? level[missionId]
  : null;

const selected = Array.isArray(bank) && typeof questionId === 'string'
  ? bank.find(q => q.id === questionId)
  : undefined;
  if(!selected || answer.length!==selected.correct.length ||
     answer.some(v=>typeof v!=='string'||v.length>30)) {
    return {valid:false,correct:false,points:0};
  }
  const correct=selected.correct.every((v,i)=>v===answer[i]);
  return {valid:true,correct,points:correct?(mode==='explorer'?80:50):0};
}

module.exports={judge,challenges};
