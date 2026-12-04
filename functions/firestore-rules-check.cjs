
'use strict';

const {before, after, test} = require('node:test');
const {readFileSync} = require('node:fs');
const {join} = require('node:path');

const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');

const {
  doc, getDoc, setDoc, updateDoc, serverTimestamp,
} = require('firebase/firestore');

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'cosmokids-728e1',
    firestore: {
      host: '127.0.0.1',
      port: 8080,
      rules: readFileSync(
        join(__dirname, '..', 'firestore.rules'),
        'utf8'
      ),
    },
  });
  await env.clearFirestore();
});

after(async () => {
  if (env) await env.cleanup();
});

test('owner can create a profile; stranger cannot read it', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();

  await assertSucceeds(setDoc(doc(alice, 'users/alice'), {
    nickname: 'SpaceExplorer',
    mode: 'junior',
    createdAt: serverTimestamp(),
  }));

  await assertSucceeds(getDoc(doc(alice, 'users/alice')));
  await assertFails(getDoc(doc(bob, 'users/alice')));

  await assertSucceeds(updateDoc(doc(alice, 'users/alice'), {
    mode: 'explorer',
  }));
});

test('owner can save a valid universe', async () => {
  const alice = env.authenticatedContext('alice').firestore();

  await assertSucceeds(setDoc(
    doc(alice, 'users/alice/universes/system1'),
    {
      title: 'My Solar System',
      star: 'Sun',
      planets: [{
        id: 'planet1',
        name: 'Mars',
        color: 4294901760,
        size: 1.0,
        orbitRadius: 0.5,
        orbitSpeed: 0.5,
      }],
      updatedAt: serverTimestamp(),
    }
  ));
});

test('other users cannot access private universes', async () => {
  const bob = env.authenticatedContext('bob').firestore();

  await assertFails(
    getDoc(doc(bob, 'users/alice/universes/system1'))
  );
});

test('invalid universe data is rejected', async () => {
  const alice = env.authenticatedContext('alice').firestore();

  await assertFails(setDoc(
    doc(alice, 'users/alice/universes/invalid'),
    {
      title: '',
      star: 'Sun',
      planets: [],
      updatedAt: serverTimestamp(),
    }
  ));
});

test('clients cannot modify leaderboard scores', async () => {
  const alice = env.authenticatedContext('alice').firestore();

  await assertFails(setDoc(doc(alice, 'leaderboard/alice'), {
    nickname: 'SpaceExplorer',
    totalPoints: 999999,
  }));
});
