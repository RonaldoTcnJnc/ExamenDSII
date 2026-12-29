import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { after, before, beforeEach, describe, it } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';

const projectId = 'demo-wallet-unsaac-rules';
let testEnvironment;

before(async () => {
  const rules = await readFile(new URL('../../firestore.rules', import.meta.url), 'utf8');
  testEnvironment = await initializeTestEnvironment({
    projectId,
    firestore: { rules },
  });
});

after(async () => {
  await testEnvironment?.cleanup();
});

beforeEach(async () => {
  await testEnvironment.clearFirestore();
});

describe('firestore.rules · movimientos privados', () => {
  it('permite al usuario crear, leer, actualizar y borrar sus movimientos', async () => {
    const db = testEnvironment.authenticatedContext('alice').firestore();
    const movement = doc(db, 'users/alice/transactions/tx-1');

    await assertSucceeds(setDoc(movement, { amount: 18.5, description: 'Prueba' }));
    const snapshot = await assertSucceeds(getDoc(movement));
    assert.equal(snapshot.data()?.amount, 18.5);
    await assertSucceeds(updateDoc(movement, { amount: 20 }));
    await assertSucceeds(deleteDoc(movement));
  });

  it('deniega que otro usuario lea o escriba movimientos ajenos', async () => {
    const ownerDb = testEnvironment.authenticatedContext('alice').firestore();
    const otherDb = testEnvironment.authenticatedContext('bob').firestore();
    const ownerMovement = doc(ownerDb, 'users/alice/transactions/tx-1');
    const foreignMovement = doc(otherDb, 'users/alice/transactions/tx-1');
    const foreignNewMovement = doc(otherDb, 'users/alice/transactions/tx-2');

    await assertSucceeds(setDoc(ownerMovement, { amount: 18.5 }));
    await assertFails(getDoc(foreignMovement));
    await assertFails(setDoc(foreignNewMovement, { amount: 999 }));
    await assertFails(updateDoc(foreignMovement, { amount: 999 }));
  });

  it('deniega lectura y escritura sin una sesión autenticada', async () => {
    const db = testEnvironment.unauthenticatedContext().firestore();
    const movement = doc(db, 'users/alice/transactions/tx-1');

    await assertFails(getDoc(movement));
    await assertFails(setDoc(movement, { amount: 999 }));
  });
});
