// Testes das Security Rules (ADRs 0008 e 0009). Rodam só no emulador, num projeto
// "demo-", que o Firebase nunca liga a um banco de verdade.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  arrayRemove,
  arrayUnion,
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  query,
  runTransaction,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';

const CODE = 'ABCD2345';
const OTHER_CODE = 'WXYZ6789';
const days = (n) => Timestamp.fromMillis(Date.now() + n * 86_400_000);

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-lista-da-casa',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});
after(() => env.cleanup());

const as = (uid) => env.authenticatedContext(uid).firestore();
const anonymous = () => env.unauthenticatedContext().firestore();
const house = (db, id = 'casa') => doc(db, 'households', id);
const invite = (db, code = CODE) => doc(db, 'invites', code);
const myHouses = (db, uid) =>
  query(collection(db, 'households'), where('membros', 'array-contains', uid));

/** Casa com dono e membro, gravada sem passar pelas regras. */
async function seed({ expiresInDays = 7, withInvite = true } = {}) {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const joined = Timestamp.now();
    await setDoc(house(db), {
      nome: 'Nossa casa',
      donoUid: 'dono',
      membros: ['dono', 'membro'],
      perfis: {
        dono: { nome: 'Dono', entrouEm: joined },
        membro: { nome: 'Membro', entrouEm: joined },
      },
      ...(withInvite && {
        convite: { codigo: CODE, expiraEm: days(expiresInDays) },
      }),
      criadoEm: joined,
    });
    if (withInvite) await setDoc(invite(db), { casaId: 'casa' });
  });
}

const joinData = (uid, { code = CODE, name = 'Nova pessoa', extra = {} } = {}) => ({
  membros: arrayUnion(uid),
  [`perfis.${uid}`]: {
    nome: name,
    entrouEm: serverTimestamp(),
    ...(code !== null && { convite: code }),
  },
  ...extra,
});

const join = (uid, options) => updateDoc(house(as(uid)), joinData(uid, options));

const newHouse = (uid, changes = {}) => ({
  nome: 'Casa nova',
  donoUid: uid,
  membros: [uid],
  perfis: { [uid]: { nome: 'Alguém', entrouEm: serverTimestamp() } },
  criadoEm: serverTimestamp(),
  ...changes,
});

const without = (uid, extra = {}) => ({
  membros: arrayRemove(uid),
  [`perfis.${uid}`]: deleteField(),
  ...extra,
});

describe('leitura da casa', () => {
  beforeEach(() => seed());

  test('membro lê a casa e a consulta "minha casa"', async () => {
    await assertSucceeds(getDoc(house(as('membro'))));
    await assertSucceeds(getDocs(myHouses(as('membro'), 'membro')));
  });

  test('quem é de fora ou não entrou não lê nem lista', async () => {
    await assertFails(getDoc(house(as('de-fora'))));
    await assertFails(getDoc(house(anonymous())));
    await assertFails(getDocs(collection(as('de-fora'), 'households')));
    await assertFails(getDocs(myHouses(as('de-fora'), 'membro')));
  });

  test('a consulta da própria casa não dá erro para quem não tem', async () => {
    await assertSucceeds(getDocs(myHouses(as('de-fora'), 'de-fora')));
  });
});

describe('criar casa', () => {
  beforeEach(() => env.clearFirestore());

  test('pessoa logada cria a própria casa', async () => {
    await assertSucceeds(setDoc(house(as('de-fora'), 'nova'), newHouse('de-fora')));
  });

  test('recusa plano, outra pessoa, nome inválido e quem não entrou', async () => {
    const db = as('de-fora');
    const bad = [
      newHouse('de-fora', { plano: 'premium' }),
      newHouse('de-fora', { donoUid: 'dono' }),
      newHouse('de-fora', { membros: ['de-fora', 'dono'] }),
      newHouse('de-fora', { nome: '   ' }),
      newHouse('de-fora', { nome: 'x'.repeat(41) }),
      newHouse('de-fora', { convite: { codigo: CODE, expiraEm: days(1) } }),
    ];
    for (const data of bad) await assertFails(setDoc(house(db, 'nova'), data));
    await assertFails(setDoc(house(anonymous(), 'nova'), newHouse('x')));
  });
});

describe('entrar por convite', () => {
  beforeEach(() => seed());

  test('quem tem o código lê o ponteiro e entra por transação', async () => {
    const db = as('de-fora');
    await assertSucceeds(
      runTransaction(db, async (tx) => {
        const pointer = await tx.get(invite(db));
        tx.update(house(db, pointer.data().casaId), joinData('de-fora'));
      }),
    );
    await assertSucceeds(getDoc(house(db)));
  });

  test('sem código ou com código errado não entra', async () => {
    await assertFails(join('de-fora', { code: null }));
    await assertFails(join('de-fora', { code: OTHER_CODE }));
  });

  test('o código usado por um não serve de passe para o próximo', async () => {
    await assertSucceeds(join('de-fora'));
    await assertFails(join('intruso', { code: null }));
  });

  test('convite vencido ou cancelado não vale', async () => {
    await seed({ expiresInDays: -1 });
    await assertFails(join('de-fora'));
    await seed({ withInvite: false });
    await assertFails(join('de-fora'));
  });

  test('não adiciona terceiros, não toma a posse e não grava plano', async () => {
    const attempts = [
      { membros: arrayUnion('de-fora', 'amigo') },
      { donoUid: 'de-fora' },
      { plano: 'premium' },
      { 'perfis.dono.nome': 'Invadido' },
    ];
    for (const extra of attempts) await assertFails(join('de-fora', { extra }));
    await assertFails(updateDoc(house(as('de-fora')), { membros: arrayUnion('amigo') }));
  });

  test('quem não entrou não lê ponteiro; ninguém lista convites', async () => {
    await assertFails(getDoc(invite(anonymous())));
    await assertFails(getDocs(collection(as('de-fora'), 'invites')));
    await assertFails(getDocs(collection(as('dono'), 'invites')));
  });
});

describe('gerar e cancelar convite', () => {
  beforeEach(() => seed({ withInvite: false }));

  const renew = (uid, { code = OTHER_CODE, expiraEm = days(7) } = {}) => {
    const db = as(uid);
    return writeBatch(db)
      .set(invite(db, code), { casaId: 'casa' })
      .update(house(db), { convite: { codigo: code, expiraEm } })
      .commit();
  };

  test('um membro gera e outro cancela', async () => {
    await assertSucceeds(renew('membro'));
    await assertSucceeds(
      updateDoc(house(as('dono')), { convite: deleteField() }),
    );
  });

  test('código cancelado não pode ser apagado nem ir para outra casa', async () => {
    await seed();
    await assertSucceeds(updateDoc(house(as('dono')), { convite: deleteField() }));
    await assertFails(deleteDoc(invite(as('dono'))));
    const db = as('de-fora');
    await assertSucceeds(setDoc(house(db, 'minha'), newHouse('de-fora')));
    await assertFails(
      writeBatch(db)
        .set(invite(db), { casaId: 'minha' })
        .update(house(db, 'minha'), { convite: { codigo: CODE, expiraEm: days(7) } })
        .commit(),
    );
  });

  test('quem é de fora não gera, não cancela e não mexe em ponteiro', async () => {
    await assertFails(renew('de-fora'));
    await seed();
    await assertFails(updateDoc(house(as('de-fora')), { convite: deleteField() }));
    await assertFails(deleteDoc(invite(as('de-fora'))));
    await assertFails(setDoc(invite(as('de-fora'), OTHER_CODE), { casaId: 'casa' }));
  });

  test('ponteiro não pode ser sobrescrito para outra casa', async () => {
    await seed();
    const db = as('de-fora');
    await assertSucceeds(setDoc(house(db, 'minha'), newHouse('de-fora')));
    await assertFails(
      writeBatch(db)
        .set(invite(db), { casaId: 'minha' })
        .update(house(db, 'minha'), { convite: { codigo: CODE, expiraEm: days(7) } })
        .commit(),
    );
  });

  test('recusa validade longa, data passada e código fraco', async () => {
    await assertFails(renew('membro', { expiraEm: days(30) }));
    await assertFails(renew('membro', { expiraEm: days(-1) }));
    await assertFails(renew('membro', { code: '1234' }));
  });
});

describe('sair, remover e passar a posse', () => {
  beforeEach(() => seed());

  test('membro sai e deixa de ler', async () => {
    await assertSucceeds(updateDoc(house(as('membro')), without('membro')));
    await assertFails(getDoc(house(as('membro'))));
  });

  test('membro não remove o dono, não toma a posse nem apaga', async () => {
    const db = as('membro');
    await assertFails(updateDoc(house(db), without('dono', { convite: deleteField() })));
    await assertFails(updateDoc(house(db), { donoUid: 'membro' }));
    await assertFails(deleteDoc(house(db)));
  });

  test('dono remove só se cancelar o convite junto', async () => {
    await assertFails(updateDoc(house(as('dono')), without('membro')));
    await assertSucceeds(
      updateDoc(house(as('dono')), without('membro', { convite: deleteField() })),
    );
    await assertFails(join('membro'));
  });

  test('dono sai só passando a posse para quem fica', async () => {
    const db = as('dono');
    await assertFails(updateDoc(house(db), without('dono')));
    await assertFails(updateDoc(house(db), without('dono', { donoUid: 'de-fora' })));
    await assertFails(deleteDoc(house(db)));
    await assertSucceeds(updateDoc(house(db), without('dono', { donoUid: 'membro' })));
  });

  const closed = { membros: [], perfis: {}, convite: deleteField() };
  const leaveOwnerAlone = () =>
    updateDoc(house(as('dono')), without('membro', { convite: deleteField() }));

  test('dono sozinho fecha a casa e deixa de ler', async () => {
    await leaveOwnerAlone();
    await assertSucceeds(updateDoc(house(as('dono')), closed));
    await assertFails(getDoc(house(as('dono'))));
    const mine = await getDocs(myHouses(as('dono'), 'dono'));
    assert.equal(mine.size, 0);
  });

  test('com outras pessoas na casa, nem o dono fecha', async () => {
    await assertFails(updateDoc(house(as('dono')), closed));
  });

  test('quem não é o dono não fecha a casa', async () => {
    await leaveOwnerAlone();
    await assertFails(updateDoc(house(as('de-fora')), closed));
    await assertFails(updateDoc(house(as('membro')), closed));
  });

  test('fechar não deixa perfil, convite nem outro campo alterado', async () => {
    await leaveOwnerAlone();
    const db = as('dono');
    await updateDoc(house(db), {
      convite: { codigo: OTHER_CODE, expiraEm: days(7) },
    });
    await assertFails(updateDoc(house(db), { membros: [], perfis: {} }));
    await assertFails(updateDoc(house(db), { membros: [], convite: deleteField() }));
    await assertFails(updateDoc(house(db), { ...closed, nome: 'Outra' }));
    await assertFails(updateDoc(house(db), { ...closed, donoUid: 'de-fora' }));
  });

  test('ninguém apaga o documento nem recria o id de uma casa fechada', async () => {
    await leaveOwnerAlone();
    await assertFails(deleteDoc(house(as('dono'))));
    await updateDoc(house(as('dono')), closed);
    for (const uid of ['dono', 'de-fora']) {
      await assertFails(setDoc(house(as(uid)), newHouse(uid)));
      await assertFails(deleteDoc(house(as(uid))));
      await assertFails(getDoc(house(as(uid))));
    }
    await assertFails(join('de-fora'));
    await assertFails(join('dono', { code: null }));
  });

  test('quem sai apaga o próprio perfil, não o reescreve', async () => {
    await assertFails(
      updateDoc(house(as('membro')), {
        membros: arrayRemove('membro'),
        'perfis.membro': { lixo: 'x'.repeat(1000) },
      }),
    );
    await assertFails(
      updateDoc(house(as('dono')), {
        membros: arrayRemove('membro'),
        'perfis.membro': { lixo: 'x' },
        convite: deleteField(),
      }),
    );
  });

  test('quem é de fora não altera nada', async () => {
    const db = as('de-fora');
    await assertFails(updateDoc(house(db), without('membro')));
    await assertFails(updateDoc(house(db), { nome: 'Invadida' }));
    await assertFails(deleteDoc(house(db)));
  });

  test('nem o dono grava plano', async () => {
    await assertFails(updateDoc(house(as('dono')), { plano: 'premium' }));
  });
});

describe('casa fechada com convite ativo', () => {
  // O membro sai e deixa o convite valendo; o dono, sozinho, fecha.
  beforeEach(async () => {
    await seed();
    await updateDoc(house(as('membro')), without('membro'));
    await updateDoc(house(as('dono')), {
      membros: [],
      perfis: {},
      convite: deleteField(),
    });
  });

  test('o código antigo ainda é lido, mas não deixa ninguém entrar', async () => {
    for (const uid of ['dono', 'membro', 'de-fora']) {
      await assertSucceeds(getDoc(invite(as(uid))));
      await assertFails(join(uid));
    }
  });

  test('ninguém gera convite nem aponta código para a casa fechada', async () => {
    for (const uid of ['dono', 'de-fora']) {
      const db = as(uid);
      const renew = writeBatch(db);
      renew.set(invite(db, OTHER_CODE), { casaId: 'casa' });
      renew.update(house(db), {
        convite: { codigo: OTHER_CODE, expiraEm: days(7) },
      });
      await assertFails(renew.commit());
      await assertFails(setDoc(invite(db, OTHER_CODE), { casaId: 'casa' }));
      await assertFails(deleteDoc(invite(db)));
    }
  });

  test('o antigo dono não se recoloca nem reativa o convite', async () => {
    const db = as('dono');
    await assertFails(
      updateDoc(house(db), {
        membros: ['dono'],
        perfis: { dono: { nome: 'Dono', entrouEm: serverTimestamp() } },
      }),
    );
    await assertFails(
      updateDoc(house(db), {
        convite: { codigo: OTHER_CODE, expiraEm: days(7) },
      }),
    );
  });

  test('some de "minha casa" e o antigo dono cria outra', async () => {
    const db = as('dono');
    const before = await getDocs(myHouses(db, 'dono'));
    assert.equal(before.size, 0);
    await assertSucceeds(setDoc(house(db, 'outra'), newHouse('dono')));
    const after = await getDocs(myHouses(db, 'dono'));
    assert.deepEqual(after.docs.map((d) => d.id), ['outra']);
  });
});

describe('o resto continua fechado', () => {
  beforeEach(() => seed());

  test('users e coleções sem regra, até para membro', async () => {
    const db = as('membro');
    await assertFails(getDoc(doc(db, 'users', 'membro')));
    await assertFails(setDoc(doc(db, 'users', 'membro'), { nome: 'x' }));
    await assertFails(setDoc(doc(db, 'households', 'casa', 'lists', 'l1'), { nome: 'x' }));
  });
});
