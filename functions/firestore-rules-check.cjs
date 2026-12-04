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
  doc, getDoc, setDoc, updateDoc, deleteDoc, serverTimestamp,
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


test('another account cannot create, update, or delete a private universe', async () => {
  const bob = env.authenticatedContext('bob').firestore();
  const other = doc(bob, 'users/alice/universes/system1');
  await assertFails(updateDoc(other, {title: 'Stolen'}));
  await assertFails(deleteDoc(other));
  await assertFails(setDoc(doc(bob, 'users/alice/universes/spoofed'), {
    title:'Spoofed',star:'Sun',planets:[{
      id:'p1',name:'Mars',color:4294901760,size:1,
      orbitRadius:.5,orbitSpeed:.5,
    }],updatedAt:serverTimestamp(),
  }));
});

test('signed-out accounts cannot read private data or leaderboard', async () => {
  const stranger = env.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(stranger, 'users/alice')));
  await assertFails(getDoc(doc(stranger, 'leaderboard/alice')));
});

test('profile owners cannot overwrite immutable nickname', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  await assertFails(updateDoc(doc(alice, 'users/alice'), {nickname:'Admin'}));
  await assertFails(updateDoc(doc(alice, 'users/alice'), {createdAt:serverTimestamp()}));
});

test('profile validation rejects whitespace-only nicknames', async () => {
  const other = env.authenticatedContext('other').firestore();
  await assertFails(setDoc(doc(other, 'users/other'), {
    nickname:'  ', mode:'junior', createdAt:serverTimestamp(),
  }));
});

test('clients cannot write verified results or challenge keys', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  await assertFails(setDoc(doc(alice,'users/alice/results/order-junior'),{
    points:999999,missionId:'order',mode:'junior',
  }));
  await assertFails(setDoc(doc(alice,'challenges/forged'),{
    title:'Fake',type:'order',points:999999,
  }));
});

test('universes with duplicate planet IDs are rejected', async () => {
  const alice=env.authenticatedContext('alice').firestore();
  const planet={id:'p1',name:'Mars',color:4294901760,size:1,
    orbitRadius:.5,orbitSpeed:.5};
  await assertFails(setDoc(doc(alice,'users/alice/universes/duplicate'),{
    title:'Duplicate',star:'Sun',planets:[planet,{...planet,name:'Venus'}],
    updatedAt:serverTimestamp(),
  }));
});

test('out-of-range planet settings are rejected', async () => {
  const alice=env.authenticatedContext('alice').firestore();
  await assertFails(setDoc(doc(alice,'users/alice/universes/bad-settings'),{
    title:'Unsafe',star:'Sun',planets:[{
      id:'p1',name:'Mars',color:4294901760,size:100000,
      orbitRadius:.5,orbitSpeed:.5,
    }],updatedAt:serverTimestamp(),
  }));
});

test('client cannot set a forged server update timestamp', async () => {
  const alice=env.authenticatedContext('alice').firestore();
  await assertFails(setDoc(doc(alice,'users/alice/universes/forged-time'),{
    title:'Unsafe',star:'Sun',planets:[{
      id:'p1',name:'Mars',color:4294901760,size:1,
      orbitRadius:.5,orbitSpeed:.5,
    }],updatedAt:new Date('2000-01-01T00:00:00Z'),
  }));
});

// These regressions are vital: the approved proposal permits up to 5 planets.
function planet(i) {
  return {
    id: `planet-${i}`, name: `Planet ${i + 1}`,
    color: 4294901760, size: 1.0,
    orbitRadius: 0.3 + i * 0.1, orbitSpeed: 0.5,
  };
}

for (let count = 2; count <= 5; count++) {
  test(`owner can save ${count} valid planets`, async () => {
    const alice = env.authenticatedContext('alice').firestore();
    await assertSucceeds(setDoc(
      doc(alice, `users/alice/universes/${count}-planet-system`),
      {
        title: 'My Solar System', star: 'Sun',
        planets: Array.from({length: count}, (_, i) => planet(i)),
        updatedAt: serverTimestamp(),
      }
    ));
  });
}

test('five planets: rejects invalid last planet', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const planets = Array.from({length: 5}, (_, i) => planet(i));
  planets[4].size = 100000;
  await assertFails(setDoc(doc(alice, 'users/alice/universes/invalid-last'), {
    title: 'Bad last planet', star: 'Sun', planets,
    updatedAt: serverTimestamp(),
  }));
});

test('five planets: rejects duplicate IDs', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const planets = Array.from({length: 5}, (_, i) => planet(i));
  planets[4].id = planets[0].id;
  await assertFails(setDoc(doc(alice, 'users/alice/universes/duplicate-fifth'), {
    title: 'Duplicate last planet', star: 'Sun', planets,
    updatedAt: serverTimestamp(),
  }));
});
