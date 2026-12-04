const {test}=require('node:test');
const assert=require('node:assert/strict');
const {judge}=require('./mission_logic');
test('junior solar order earns 50',()=>{
  assert.deepEqual(judge('order','junior',['Mercury','Venus','Earth','Mars'],'order-j1'),{valid:true,correct:true,points:50});
});
test('a forged wrong answer does not earn points',()=>{
  assert.equal(judge('order','junior',['Mars','Earth','Mercury','Venus'],'order-j1').points,0);
});
test('unknown missions and invalid levels are rejected',()=>{
  assert.equal(judge('fake','junior',['Saturn'],'fake-j1').valid,false);
  assert.equal(judge('match','admin',['Saturn'],'match-j1').valid,false);
});
test('explorer challenge verifies the actual correct planet',()=>{
  assert.equal(judge('match','explorer',['Jupiter'],'match-e1').points,80);
  assert.equal(judge('orbit','explorer',['Earth'],'orbit-e1').correct,false);
});
test('each question variation has a server-owned answer key',()=>{
  const {challenges}=require('./mission_logic');
  for (const [mode, kinds] of Object.entries(challenges)) {
    for (const [kind, bank] of Object.entries(kinds)) {
      const ids=new Set();
      for (const q of bank) {
        assert.equal(ids.has(q.id),false,'duplicate id '+q.id);
        ids.add(q.id);
        assert.equal(judge(kind,mode,q.correct,q.id).correct,true,q.id);
        assert.equal(judge(kind,mode,['NoSuchPlanet'],q.id).correct,false,q.id);
      }
      if(kind==='match'||kind==='orbit') assert.equal(bank.length>=5,true);
    }
  }
});
test('an unknown question ID is rejected, not awarded',()=>{
  assert.equal(judge('match','junior',['Saturn'],'match-untrusted').valid,false);
  assert.equal(judge('orbit','explorer',['Uranus'],'orbit-untrusted').points,0);
});


test('missing question ID is invalid', () => {
  assert.equal(
    judge('match', 'junior', ['Saturn']).valid,
    false
  );
});

test('JavaScript inherited property names are rejected', () => {
  assert.equal(
    judge('toString', 'junior', ['Saturn'], 'match-j1').valid,
    false
  );

  assert.equal(
    judge('match', 'toString', ['Saturn'], 'match-j1').valid,
    false
  );

  assert.equal(
    judge('__proto__', 'junior', ['Saturn'], 'match-j1').valid,
    false
  );
});

test('server answer keys are deeply immutable', () => {
  const {challenges}=require('./mission_logic');
  assert.equal(Object.isFrozen(challenges.junior.order[0]),true);
  assert.equal(Object.isFrozen(challenges.explorer.match[0].correct),true);
});
