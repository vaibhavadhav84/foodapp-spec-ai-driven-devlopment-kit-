import { getApps, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { AccountError, removeAccount } from '@/lib/accountDeletion';

export const runtime = 'nodejs';

export async function DELETE(request: Request) {
  const config = JSON.parse(process.env.NEXT_PUBLIC_FOODFLOW_CONFIG || '{}');
  const token = request.headers.get('authorization')?.match(/^Bearer (\S+)$/)?.[1];
  if (!token || request.headers.get('origin') !== config.identity) {
    return Response.json({ error: 'Sign in from the approved portal.' }, { status: 403 });
  }
  const input = await request.json().catch(() => null);
  if (!input) return Response.json({ error: 'Missing confirmation.' }, {status: 400});
  try {
    if (!config.projectId || config.emulators || process.env.FIREBASE_AUTH_EMULATOR_HOST ||
        process.env.FIRESTORE_EMULATOR_HOST) {
      throw new AccountError(503, 'Account deletion requires a verified hosted project.');
    }
    const name = 'directory-' + config.projectId;
    const app = getApps().find(a => a.name === name) ?? initializeApp({projectId: config.projectId}, name);
    await removeAccount(getAuth(app), getFirestore(app), token, input);
    return Response.json({ deleted: true });
  } catch (error) {
    if (error instanceof AccountError) return Response.json({ error: error.message }, {status: error.status});
    console.error('Account removal failed', (error as {code?: string})?.code ?? 'server configuration');
    return Response.json({error:'Deletion could not be confirmed. Check server credentials, refresh the directory and retry if the account remains.'}, {status:503});
  }
}
