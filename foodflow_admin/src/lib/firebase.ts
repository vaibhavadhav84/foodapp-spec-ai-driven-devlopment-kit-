import { initializeApp } from 'firebase/app';
import { connectFirestoreEmulator, getFirestore, type Firestore } from 'firebase/firestore';
import { connectAuthEmulator, getAuth, type Auth } from 'firebase/auth';

// AdminAccess initializes these bindings before mounting any protected child.
export let auth: Auth;
export let db: Firestore;

export function initializeServices() {
  const { identity, environment, emulators, ...config } =
    JSON.parse(process.env.NEXT_PUBLIC_FOODFLOW_CONFIG || '{}');
  if (identity !== window.location.origin ||
      !['local', 'development', 'test', 'production'].includes(environment) ||
      emulators !== (environment === 'local') ||
      emulators !== config.projectId.startsWith('demo-')) {
    throw new Error('Invalid Firebase destination');
  }
  const app = initializeApp(config);
  const state = globalThis as typeof globalThis & { foodflowEmulatorsConnected?: boolean };
  const session = getAuth(app);
  const store = getFirestore(app);
  if (emulators && !state.foodflowEmulatorsConnected) {
    connectAuthEmulator(session, 'http://127.0.0.1:9099');
    connectFirestoreEmulator(store, '127.0.0.1', 8080);
    state.foodflowEmulatorsConnected = true;
  }
  auth = session;
  db = store;
}
