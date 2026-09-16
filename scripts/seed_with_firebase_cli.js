#!/usr/bin/env node
// Idempotent Firestore seed that needs only the Firebase CLI login.
//
// It drives the official `firebase mcp` server (part of firebase-tools 14+)
// over JSON-RPC and upserts every seed document with a stable id, so it can
// be run repeatedly without creating duplicates.
//
// Usage (from the `scripts` folder, no npm install required):
//   firebase login          # once
//   node seed_with_firebase_cli.js
//   node seed_with_firebase_cli.js --dry-run
//
// Only the public catalogue is seeded (vendors, meals, combos, offers,
// projects, events). User data is never touched.

const { spawn } = require('child_process');
const path = require('path');
const { loadSeed } = require('./seed');

const PROJECT_ID = 'christone-f675e';
const PROJECT_DIR = path.resolve(__dirname, '..');
const DOCS_ROOT = `projects/${PROJECT_ID}/databases/(default)/documents`;
const dryRun = process.argv.includes('--dry-run');

// ── Firestore REST value encoding ───────────────────────────────────────────
function encodeValue(value) {
  if (value === null || value === undefined) return { nullValue: null };
  if (value instanceof Date) return { timestampValue: value.toISOString() };
  if (typeof value === 'boolean') return { booleanValue: value };
  if (typeof value === 'number') {
    return Number.isInteger(value) ? { integerValue: String(value) } : { doubleValue: value };
  }
  if (typeof value === 'string') return { stringValue: value };
  if (Array.isArray(value)) return { arrayValue: { values: value.map(encodeValue) } };
  if (typeof value === 'object') {
    return { mapValue: { fields: encodeFields(value) } };
  }
  throw new Error(`Unsupported value type: ${typeof value}`);
}

function encodeFields(obj) {
  return Object.fromEntries(Object.entries(obj).map(([k, v]) => [k, encodeValue(v)]));
}

// ── Minimal MCP JSON-RPC client over stdio ──────────────────────────────────
class McpClient {
  constructor() {
    const command = process.platform === 'win32' ? 'cmd' : 'firebase';
    const args = process.platform === 'win32'
      ? ['/c', 'firebase', 'mcp', '--only', 'firestore,core', '--dir', PROJECT_DIR]
      : ['mcp', '--only', 'firestore,core', '--dir', PROJECT_DIR];
    this.proc = spawn(command, args, { stdio: ['pipe', 'pipe', 'pipe'] });
    this.buffer = '';
    this.pending = new Map();
    this.nextId = 1;
    this.proc.stdout.on('data', (chunk) => this._onData(chunk.toString()));
    this.proc.stderr.on('data', (chunk) => {
      const text = chunk.toString();
      if (/error/i.test(text)) process.stderr.write(`[firebase] ${text}`);
    });
  }

  _onData(text) {
    this.buffer += text;
    let idx;
    while ((idx = this.buffer.indexOf('\n')) >= 0) {
      const line = this.buffer.slice(0, idx).trim();
      this.buffer = this.buffer.slice(idx + 1);
      if (!line) continue;
      try {
        const msg = JSON.parse(line);
        if (msg.id != null && this.pending.has(msg.id)) {
          this.pending.get(msg.id)(msg);
          this.pending.delete(msg.id);
        }
      } catch (_) {
        // Non-JSON output from the CLI (banners); ignore.
      }
    }
  }

  rpc(method, params, timeoutMs = 120000) {
    return new Promise((resolve, reject) => {
      const id = this.nextId++;
      this.pending.set(id, resolve);
      this.proc.stdin.write(`${JSON.stringify({ jsonrpc: '2.0', id, method, params })}\n`);
      setTimeout(() => {
        if (this.pending.has(id)) {
          this.pending.delete(id);
          reject(new Error(`Timed out waiting for ${method}`));
        }
      }, timeoutMs);
    });
  }

  async start() {
    await this.rpc('initialize', {
      protocolVersion: '2024-11-05',
      capabilities: {},
      clientInfo: { name: 'christone-seed', version: '1.0' },
    });
    this.proc.stdin.write(`${JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' })}\n`);
    await this.call('firebase_update_environment', { active_project: PROJECT_ID });
  }

  async call(name, args) {
    const res = await this.rpc('tools/call', { name, arguments: args });
    if (res.error) throw new Error(`${name}: ${JSON.stringify(res.error)}`);
    const text = (res.result?.content || []).map((c) => c.text || '').join('\n');
    if (res.result?.isError || /^error/i.test(text.trim())) {
      throw new Error(`${name}: ${text.trim().slice(0, 400)}`);
    }
    return text;
  }

  stop() {
    this.proc.kill();
  }
}

// ── Seed ────────────────────────────────────────────────────────────────────
async function seed() {
  const collections = loadSeed();
  const summary = Object.entries(collections).map(([name, docs]) => `${name}: ${docs.length}`);
  console.log(`Seed plan → ${summary.join(', ')}`);
  if (dryRun) {
    console.log('Dry run; nothing written.');
    return;
  }

  const client = new McpClient();
  try {
    await client.start();
    for (const [name, docs] of Object.entries(collections)) {
      let done = 0;
      for (const doc of docs) {
        const { id, ...fields } = doc;
        const data = { ...fields, id, seededAt: new Date() };
        if (!fields.createdAt) data.createdAt = new Date();
        await client.call('firestore_update_document', {
          document: {
            name: `${DOCS_ROOT}/${name}/${id}`,
            fields: encodeFields(data),
          },
        });
        done += 1;
      }
      console.log(`  ✔ ${name}: ${done} documents upserted`);
    }
    console.log('Seeding complete.');
  } finally {
    client.stop();
  }
}

seed()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error('Seed failed:', err.message || err);
    process.exit(1);
  });
