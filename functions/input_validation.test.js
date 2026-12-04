'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const {validateMissionPayload}=require('./input_validation');

const valid=()=>({missionId:'order',mode:'junior',questionId:'order-j1',
  answer:['Mercury','Venus','Earth','Mars']});
test('accepts a well-formed mission submission',()=>{
  assert.equal(validateMissionPayload(valid()),true);
});
test('rejects privilege and points injection',()=>{
  assert.equal(validateMissionPayload({...valid(),points:1000000}),false);
  assert.equal(validateMissionPayload({...valid(),uid:'someone-else'}),false);
  assert.equal(validateMissionPayload({...valid(),__proto__:'admin',score:100}),false);
});
test('rejects malformed IDs and oversized answer arrays',()=>{
  assert.equal(validateMissionPayload({...valid(),questionId:'constructor'}),false);
  assert.equal(validateMissionPayload({...valid(),questionId:'order-j9999'}),false);
  assert.equal(validateMissionPayload({...valid(),answer:Array(10000).fill('Mars')}),false);
  assert.equal(validateMissionPayload({...valid(),answer:['M'.repeat(100000)]}),false);
  assert.equal(validateMissionPayload({...valid(),mode:'__proto__'}),false);
});
test('rejects arrays, null, and wrong field types',()=>{
  assert.equal(validateMissionPayload(null),false);
  assert.equal(validateMissionPayload([]),false);
  assert.equal(validateMissionPayload({...valid(),answer:'Mercury'}),false);
  assert.equal(validateMissionPayload({...valid(),questionId:null}),false);
});
