'use strict';
const {onCall,HttpsError}=require('firebase-functions/v2/https');
const {initializeApp}=require('firebase-admin/app');
const {getFirestore,FieldValue}=require('firebase-admin/firestore');
const {judge}=require('./mission_logic');
const {validateMissionPayload}=require('./input_validation');
initializeApp();
const db=getFirestore();

// Bound concurrency/timeout to limit runaway invocation costs. App Check
// enforcement requires client-side registration; see docs/SECURITY_AUDIT.md.
exports.submitMission=onCall({region:'us-central1',maxInstances:3,
  concurrency:10,timeoutSeconds:20,memory:'256MiB'},async(request)=>{
  if(!request.auth?.uid) throw new HttpsError('unauthenticated','Adult sign-in is required.');
  const uid=request.auth.uid;
  const data=request.data;
  if(!validateMissionPayload(data)) {
    throw new HttpsError('invalid-argument','Unexpected mission payload.');
  }
  const {missionId,mode,questionId,answer}=data;
  const outcome=judge(missionId,mode,answer,questionId);
  if(!outcome.valid)throw new HttpsError('invalid-argument','Invalid mission, level, or answer.');
  if(!outcome.correct)return {correct:false,earned:0,alreadyCompleted:false};
  const profileRef=db.collection('users').doc(uid);
  const resultRef=profileRef.collection('results').doc(`${missionId}-${mode}`);
  const scoreRef=db.collection('leaderboard').doc(uid);
  const challengeRef=db.collection('challenges').doc(`${missionId}-${mode}`);
  return db.runTransaction(async(tx)=>{
    // Read all documents before any transaction writes.
    const [profileSnap,resultSnap,scoreSnap,challengeSnap]=await Promise.all([
      tx.get(profileRef),tx.get(resultRef),tx.get(scoreRef),tx.get(challengeRef),
    ]);
    if(!profileSnap.exists)throw new HttpsError('failed-precondition','Create a profile before earning points.');
    if(resultSnap.exists)return {correct:true,earned:0,alreadyCompleted:true};
    const nickname=profileSnap.data().nickname;
    if(typeof nickname!=='string'||!(/^[A-Za-z0-9][A-Za-z0-9 _-]{0,18}[A-Za-z0-9]$/).test(nickname)){
      throw new HttpsError('failed-precondition','Invalid public nickname.');
    }
    if(!challengeSnap.exists){
      tx.create(challengeRef,{type:missionId,difficulty:mode,points:outcome.points,title:`${missionId} mission`});
    }
    tx.create(resultRef,{missionId,mode,questionId:questionId??null,points:outcome.points,
      completedAt:FieldValue.serverTimestamp()});
    if(scoreSnap.exists){
      tx.update(scoreRef,{nickname,totalPoints:FieldValue.increment(outcome.points),updatedAt:FieldValue.serverTimestamp()});
    } else {
      tx.create(scoreRef,{nickname,totalPoints:outcome.points,updatedAt:FieldValue.serverTimestamp()});
    }
    return {correct:true,earned:outcome.points,alreadyCompleted:false};
  });
});
