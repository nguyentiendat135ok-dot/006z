// ============================================================
// botobf.js — OBF Bot Web Backend — Final Build v2.1
// 7-color crown + slime UI + ZingMP3 playlist + auto-install
// Flow: /obf → type → upload → key y/n → obf type → download
// by 006 dz - deep seek bypass
// ============================================================
'use strict';

// ==================== AUTO-INSTALL ====================
const { execSync, spawnSync } = require('child_process');
const path = require('path');
const fs = require('fs');

const REQUIRED_DEPS = ['express', 'multer', 'javascript-obfuscator', 'jsfuck'];

function ensureDeps() {
  const missing = [];
  for (const dep of REQUIRED_DEPS) {
    try { require.resolve(dep); }
    catch (e) { missing.push(dep); }
  }
  if (!missing.length) return;

  console.log(`\n📦 Thiếu ${missing.length} module: ${missing.join(', ')}`);
  console.log(`🔄 Đang tự động cài đặt...\n`);

  for (const dep of missing) {
    try {
      console.log(`  → npm install ${dep} ...`);
      execSync(`npm install ${dep} --no-save --silent`, {
        stdio: 'inherit',
        timeout: 180000,
        cwd: __dirname,
        env: { ...process.env, npm_config_loglevel: 'error' },
      });
      console.log(`  ✅ ${dep} OK`);
    } catch (err) {
      console.error(`  ❌ Không cài được ${dep}: ${err.message}`);
      console.error(`     Thử thủ công: npm install ${dep}`);
      process.exit(1);
    }
  }
  console.log(`\n✅ Đã cài xong. Khởi động bot...\n`);
}
ensureDeps();

// ==================== IMPORTS ====================
const express = require('express');
const multer = require('multer');
const crypto = require('crypto');
const zlib = require('zlib');

const app = express();
const PORT = process.env.PORT || 3000;

// ==================== DIRS ====================
const TMP = path.join(__dirname, '.tmp_obf');
if (!fs.existsSync(TMP)) fs.mkdirSync(TMP, { recursive: true });

setInterval(() => {
  try {
    const now = Date.now();
    for (const f of fs.readdirSync(TMP)) {
      const fp = path.join(TMP, f);
      try {
        const st = fs.statSync(fp);
        if (now - st.mtimeMs > 3600000) fs.unlinkSync(fp);
      } catch (_) {}
    }
  } catch (_) {}
}, 600000);

// ==================== MIDDLEWARE ====================
app.use(express.json({ limit: '30mb' }));
app.use(express.urlencoded({ extended: true, limit: '30mb' }));
app.use(express.static(__dirname, { index: false }));

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 20 * 1024 * 1024 },
});

// ==================== SESSION ====================
const sessions = new Map();
const COOLDOWN_MS = 10000;

function getSession(id) {
  if (!sessions.has(id)) {
    sessions.set(id, {
      state: 'idle',
      cooldownUntil: 0,
      ft: null,
      code: null,
      name: null,
      addKey: false,
      key: null,
      outPath: null,
      outName: null,
    });
  }
  return sessions.get(id);
}

// ==================== HELPERS ====================
const EMOJIS = ['🔴','🟠','🟡','🟢','🔵','🟣','🟤','⚫','⚪','🟥','🟧','🟨','🟩','🟦','🟪','⬛'];

function findPython() {
  for (const cmd of ['python', 'python3', 'py']) {
    try {
      const r = spawnSync(cmd, ['--version'], { timeout: 3000 });
      if (r.status === 0) return cmd;
    } catch (_) {}
  }
  return null;
}
const PYTHON = findPython();

// ==================== KEY INJECTION ====================
function sha256(k) { return crypto.createHash('sha256').update(k).digest('hex'); }

function encodeHash(h) {
  const xk = crypto.randomBytes(16);
  const hb = Buffer.from(h, 'utf8');
  const xo = Buffer.alloc(hb.length);
  for (let i = 0; i < hb.length; i++) xo[i] = hb[i] ^ xk[i % xk.length];
  return { b64: xo.toString('base64'), xHex: xk.toString('hex') };
}

function findInsert(lines, lang) {
  let idx = -1;
  if (lang === 'js') {
    for (let i = lines.length - 1; i >= 0; i--) {
      if (/\bmain\s*\(/.test(lines[i]) ||
          /^\s*\(function\s*\(/.test(lines[i]) ||
          /^\s*\(\(\)\s*=>/.test(lines[i])) {
        idx = i;
        break;
      }
    }
  } else {
    for (let i = lines.length - 1; i >= 0; i--) {
      if (/^if\s+__name__\s*==\s*['"]__main__['"]/.test(lines[i])) {
        idx = i;
        break;
      }
    }
  }
  if (idx !== -1) return idx;
  return Math.floor(lines.length * 2 / 3);
}

function buildKeyJS(b64, xHex, prompt) {
  return `;void function(){
  try {
    var _c=require("crypto"),_f=require("fs");
    var _p="${b64}",_x=Buffer.from("${xHex}","hex");
    var _bb=Buffer.from(_p,"base64"),_h="";
    for(var _i=0;_i<_bb.length;_i++)_h+=String.fromCharCode(_bb[_i]^_x[_i%_x.length]);
    process.stdout.write("\\x1b[1;38;5;213m\\uD83D\\uDD11 "+${JSON.stringify(prompt)}+" \\x1b[0m");
    var _buf=Buffer.alloc(1024),_n=_f.readSync(0,_buf,0,1024,null);
    var _k=_buf.slice(0,_n).toString("utf8").trim();
    if(!_k){process.stdout.write("\\x1b[1;38;5;196m\\u274C Ch\\u01B0a nh\\u1EADp key!\\x1b[0m\\n");process.exit(1);}
    var _calc=_c.createHash("sha256").update(_k).digest("hex");
    if(_calc!==_h){process.stdout.write("\\x1b[1;38;5;196m\\u274C Key kh\\u00F4ng h\\u1EE3p l\\u1EC7!\\x1b[0m\\n");process.exit(1);}
    process.stdout.write("\\x1b[1;38;5;46m\\u2705 Key h\\u1EE3p l\\u1EC7!\\x1b[0m\\n\\n");
  } catch(_e){process.exit(1);}
}();`;
}

function buildKeyPY(b64, xHex, prompt) {
  return `# Key check
import sys as _s, hashlib as _hl, base64 as _b64
try:
    _p = "${b64}"
    _x = bytes.fromhex("${xHex}")
    _h = bytes(b ^ _x[i % len(_x)] for i, b in enumerate(_b64.b64decode(_p))).decode()
    _s.stdout.write("\\x1b[1;38;5;213m\\U0001F511 " + ${JSON.stringify(prompt)} + " \\x1b[0m"); _s.stdout.flush()
    _k = _s.stdin.readline().strip()
    if not _k: _s.stdout.write("\\x1b[1;38;5;196m\\u274C Ch\\u01B0a nh\\u1EADp key!\\x1b[0m\\n"); _s.exit(1)
    if _hl.sha256(_k.encode()).hexdigest() != _h: _s.stdout.write("\\x1b[1;38;5;196m\\u274C Key kh\\u00F4ng h\\u1EE3p l\\u1EC7!\\x1b[0m\\n"); _s.exit(1)
    _s.stdout.write("\\x1b[1;38;5;46m\\u2705 Key h\\u1EE3p l\\u1EC7!\\x1b[0m\\n\\n")
except SystemExit: raise
except Exception: _s.exit(1)`;
}

function injectKey(code, lang, key, prompt) {
  const { b64, xHex } = encodeHash(sha256(key));
  const lines = code.split('\n');
  const idx = findInsert(lines, lang);
  const chk = lang === 'js' ? buildKeyJS(b64, xHex, prompt) : buildKeyPY(b64, xHex, prompt);
  return lines.slice(0, idx).join('\n') + '\n' + chk + '\n' + lines.slice(idx).join('\n');
}

// ==================== JS OBF ====================
const jsHex = c => `eval(Buffer.from("${Buffer.from(c,'utf8').toString('hex')}","hex").toString("utf8"));\n`;
const jsUnicode = c => {
  let o = '';
  for (const ch of c) {
    const cp = ch.codePointAt(0);
    if (cp > 0xFFFF) {
      o += '\\u' + ch.charCodeAt(0).toString(16).padStart(4, '0');
      o += '\\u' + ch.charCodeAt(1).toString(16).padStart(4, '0');
    } else o += '\\u' + cp.toString(16).padStart(4, '0');
  }
  return `eval("${o}");\n`;
};
const jsBase64 = c => `eval(Buffer.from("${Buffer.from(c,'utf8').toString('base64')}","base64").toString("utf8"));\n`;
const jsEmoji = c => {
  const hex = Buffer.from(c, 'utf8').toString('hex');
  const enc = hex.split('').map(x => EMOJIS[parseInt(x, 16)]).join('');
  return `const M=${JSON.stringify(EMOJIS)},E=${JSON.stringify(enc)};let h="";for(const e of E)h+=M.indexOf(e).toString(16);const b=[];for(let i=0;i<h.length;i+=2)b.push(parseInt(h.substr(i,2),16));eval(Buffer.from(b).toString("utf8"));\n`;
};
const jsStrArray = c => {
  const p = [];
  for (let i = 0; i < c.length; i += 50) p.push(c.substr(i, 50));
  return `eval(${JSON.stringify(p)}.join(""));\n`;
};
const jsCharCodes = c => `eval(Buffer.from([${Array.from(Buffer.from(c,'utf8')).join(',')}]).toString("utf8"));\n`;
const jsReversed = c => `eval([...${JSON.stringify([...c].reverse().join(''))}].reverse().join(""));\n`;
const jsZlibB64 = c => {
  const z = zlib.deflateSync(Buffer.from(c, 'utf8')).toString('base64');
  return `eval(require("zlib").inflateSync(Buffer.from("${z}","base64")).toString("utf8"));\n`;
};
const jsXOR = c => {
  const k = '006dz';
  const b = Buffer.from(c, 'utf8');
  const kb = Buffer.from(k, 'utf8');
  const e = Buffer.alloc(b.length);
  for (let i = 0; i < b.length; i++) e[i] = b[i] ^ kb[i % kb.length];
  return `const K="${k}",X=Buffer.from("${e.toString('hex')}","hex"),B=Buffer.from(K),R=Buffer.alloc(X.length);for(let i=0;i<X.length;i++)R[i]=X[i]^B[i%B.length];eval(R.toString("utf8"));\n`;
};
const jsAES = c => {
  const k = crypto.randomBytes(16), iv = crypto.randomBytes(16);
  const ci = crypto.createCipheriv('aes-128-cbc', k, iv);
  let e = ci.update(c, 'utf8', 'base64');
  e += ci.final('base64');
  return `const c=require("crypto"),d=c.createDecipheriv("aes-128-cbc",Buffer.from("${k.toString('hex')}","hex"),Buffer.from("${iv.toString('hex')}","hex"));let o=d.update("${e}","base64","utf8");o+=d.final("utf8");eval(o);\n`;
};
const jsROT47 = c => {
  const a = [];
  for (let i = 0; i < c.length; i++) {
    const x = c.charCodeAt(i);
    a.push(x >= 33 && x <= 126 ? 33 + ((x - 33 + 47) % 94) : x);
  }
  return `let a=${JSON.stringify(a)},o="";for(const x of a)o+=x>=33&&x<=126?String.fromCharCode(33+((x-33+47)%94)):String.fromCharCode(x);eval(o);\n`;
};
const jsBinary = c => {
  let b = '';
  for (const x of Buffer.from(c, 'utf8')) b += x.toString(2).padStart(8, '0');
  return `const s="${b}",a=[];for(let i=0;i<s.length;i+=8)a.push(parseInt(s.substr(i,8),2));eval(Buffer.from(a).toString("utf8"));\n`;
};
const jsFullObf = c => {
  try {
    const o = require('javascript-obfuscator');
    return o.obfuscate(c, {
      compact: true,
      controlFlowFlattening: true,
      controlFlowFlatteningThreshold: 0.75,
      deadCodeInjection: true,
      deadCodeInjectionThreshold: 0.4,
      stringArray: true,
      stringArrayEncoding: ['base64'],
      stringArrayThreshold: 0.75,
      rotateStringArray: true,
      selfDefending: true,
    }).getObfuscatedCode() + '\n';
  } catch (e) {
    return jsHex(jsBase64(c));
  }
};
const jsHighProtect = c => {
  try {
    const o = require('javascript-obfuscator');
    return o.obfuscate(c, {
      compact: true,
      controlFlowFlattening: true,
      controlFlowFlatteningThreshold: 1,
      deadCodeInjection: true,
      deadCodeInjectionThreshold: 1,
      debugProtection: true,
      debugProtectionInterval: 4000,
      disableConsoleOutput: true,
      identifierNamesGenerator: 'hexadecimal',
      selfDefending: true,
      simplify: true,
      splitStrings: true,
      splitStringsChunkLength: 5,
      stringArray: true,
      stringArrayCallsTransform: true,
      stringArrayEncoding: ['rc4'],
      stringArrayIndexShift: true,
      stringArrayRotate: true,
      stringArrayShuffle: true,
      stringArrayWrappersCount: 5,
      stringArrayWrappersChainedCalls: true,
      stringArrayWrappersParametersMaxCount: 5,
      stringArrayWrappersType: 'function',
      stringArrayThreshold: 1,
      transformObjectKeys: true,
    }).getObfuscatedCode() + '\n';
  } catch (e) {
    return jsFullObf(c);
  }
};
const jsJSFuck = c => {
  try { return require('jsfuck').encode(c, false) + '\n'; }
  catch (e) { return jsBase64(c); }
};
const jsMulti3 = c => `// 3 layers\n` + jsXOR(jsHex(jsBase64(c)));
const jsMulti5 = c => `// 5 layers\n` + jsZlibB64(jsXOR(jsHex(jsBase64(jsBinary(c)))));

const JS_OBF = {
  'hex':       { name: 'Hex', fn: jsHex },
  'unicode':   { name: 'Unicode', fn: jsUnicode },
  'base64':    { name: 'Base64', fn: jsBase64 },
  'emoji':     { name: 'Emoji (16 màu)', fn: jsEmoji },
  'strarray':  { name: 'String Array', fn: jsStrArray },
  'charcodes': { name: 'Char Codes', fn: jsCharCodes },
  'reversed':  { name: 'Reversed', fn: jsReversed },
  'zlib':      { name: 'Zlib + Base64', fn: jsZlibB64 },
  'full':      { name: 'Full Obfuscator', fn: jsFullObf },
  'high':      { name: 'High Protection', fn: jsHighProtect },
  'jsfuck':    { name: 'JSFuck', fn: jsJSFuck },
  'xor':       { name: 'XOR Encrypt', fn: jsXOR },
  'aes':       { name: 'AES-128-CBC', fn: jsAES },
  'rot47':     { name: 'ROT47', fn: jsROT47 },
  'binary':    { name: 'Binary', fn: jsBinary },
  'multi3':    { name: 'Multi-layer (3)', fn: jsMulti3 },
  'multi5':    { name: 'Multi-layer (5)', fn: jsMulti5 },
};

// ==================== PY OBF ====================
const pyBase64 = c => `import base64;exec(base64.b64decode("${Buffer.from(c,'utf8').toString('base64')}").decode("utf-8"))\n`;
const pyHex = c => `exec(bytes.fromhex("${Buffer.from(c,'utf8').toString('hex')}").decode("utf-8"))\n`;
const pyUnicode = c => {
  let o = '';
  for (const ch of c) {
    const cp = ch.codePointAt(0);
    if (cp > 0xFFFF) o += '\\U' + cp.toString(16).padStart(8, '0');
    else o += '\\u' + cp.toString(16).padStart(4, '0');
  }
  return `exec("${o}")\n`;
};
const pyEmoji = c => {
  const hex = Buffer.from(c, 'utf8').toString('hex');
  const enc = hex.split('').map(x => EMOJIS[parseInt(x, 16)]).join('');
  const list = '[' + EMOJIS.map(e => `'${e}'`).join(',') + ']';
  return `M=${list};E="${enc}";h=''.join(format(M.index(e),'x') for e in E);exec(bytes.fromhex(h).decode('utf-8'))\n`;
};
const pyZlibB64 = c => {
  const z = zlib.deflateSync(Buffer.from(c, 'utf8')).toString('base64');
  return `import zlib,base64;exec(zlib.decompress(base64.b64decode("${z}")).decode("utf-8"))\n`;
};
const pyXOR = c => {
  const k = '006dz';
  const b = Buffer.from(c, 'utf8');
  const kb = Buffer.from(k, 'utf8');
  const e = Buffer.alloc(b.length);
  for (let i = 0; i < b.length; i++) e[i] = b[i] ^ kb[i % kb.length];
  return `K=b'${k}';X=bytes.fromhex("${e.toString('hex')}");R=bytes(x^K[i%len(K)] for i,x in enumerate(X));exec(R.decode('utf-8'))\n`;
};
const pyROT47 = c => {
  const a = [];
  for (let i = 0; i < c.length; i++) {
    const x = c.charCodeAt(i);
    a.push(x >= 33 && x <= 126 ? 33 + ((x - 33 + 47) % 94) : x);
  }
  return `a=${JSON.stringify(a)};o=''.join(chr(33+((x-33+47)%94)) if 33<=x<=126 else chr(x) for x in a);exec(o)\n`;
};
const pyExecChain = c => `exec(compile(__import__('base64').b64decode("${Buffer.from(c,'utf8').toString('base64')}").decode(),'<o>','exec'))\n`;
const pyMulti3 = c => `# 3 layers\n` + pyXOR(pyHex(pyBase64(c)));
const pyMulti5 = c => `# 5 layers\n` + pyZlibB64(pyXOR(pyHex(pyBase64(c))));

function pyMarshal(c) {
  if (!PYTHON) return pyBase64(c);
  const sp = path.join(TMP, `.m_${Date.now()}_${Math.random().toString(36).slice(2, 6)}.py`);
  try {
    fs.writeFileSync(sp, `import marshal,base64,sys\nc=compile(sys.stdin.buffer.read(),'<o>','exec')\nprint(base64.b64encode(marshal.dumps(c)).decode())\n`, 'utf8');
    const r = spawnSync(PYTHON, [sp], { input: Buffer.from(c, 'utf8'), encoding: 'utf8', timeout: 15000 });
    try { fs.unlinkSync(sp); } catch (_) {}
    if (r.status !== 0) throw new Error('marshal fail');
    return `import marshal,base64;exec(marshal.loads(base64.b64decode("${r.stdout.trim()}"))) \n`;
  } catch (e) {
    try { fs.unlinkSync(sp); } catch (_) {}
    return pyBase64(c);
  }
}

const PY_OBF = {
  'base64':    { name: 'Base64', fn: pyBase64 },
  'hex':       { name: 'Hex', fn: pyHex },
  'unicode':   { name: 'Unicode', fn: pyUnicode },
  'emoji':     { name: 'Emoji (16 màu)', fn: pyEmoji },
  'zlib':      { name: 'Zlib + Base64', fn: pyZlibB64 },
  'marshal':   { name: 'Marshal + Base64', fn: pyMarshal },
  'xor':       { name: 'XOR Encrypt', fn: pyXOR },
  'rot47':     { name: 'ROT47', fn: pyROT47 },
  'execchain': { name: 'Exec Chain', fn: pyExecChain },
  'multi3':    { name: 'Multi-layer (3)', fn: pyMulti3 },
  'multi5':    { name: 'Multi-layer (5)', fn: pyMulti5 },
};

// ==================== API ROUTES ====================

// --- /obf start ---
app.post('/api/obf/start', (req, res) => {
  const { clientId } = req.body;
  if (!clientId) return res.json({ ok: false, msg: 'Missing clientId' });

  const s = getSession(clientId);
  const now = Date.now();
  if (s.cooldownUntil && now < s.cooldownUntil) {
    const remaining = Math.ceil((s.cooldownUntil - now) / 1000);
    return res.json({
      ok: false,
      cooldown: true,
      remaining,
      msg: `⏳ Còn **${remaining}s** nữa mới có thể obf tiếp.`,
    });
  }

  Object.assign(s, {
    state: 'awaiting_type',
    ft: null,
    code: null,
    name: null,
    addKey: false,
    key: null,
    outPath: null,
    outName: null,
  });

  res.json({
    ok: true,
    step: 'type',
    msg: '📁 **Chọn loại file** — Bạn muốn obfuscate file gì?',
    options: [
      { value: 'js', label: '🟨 JavaScript (.js)' },
      { value: 'py', label: '🐍 Python (.py)' },
    ],
  });
});

// --- Chọn loại file ---
app.post('/api/obf/type', (req, res) => {
  const { clientId, type } = req.body;
  const s = getSession(clientId);
  if (s.state !== 'awaiting_type') return res.json({ ok: false, msg: 'Sai bước' });
  if (type !== 'js' && type !== 'py') return res.json({ ok: false, msg: 'Loại không hợp lệ' });

  s.ft = type;
  s.state = 'awaiting_upload';

  res.json({
    ok: true,
    step: 'upload',
    msg: `✅ Đã chọn **${type.toUpperCase()}**\n\n📤 **Upload file** — Kéo thả hoặc bấm để chọn file \`.${type}\`\n*(Tối đa 20 MB)*`,
    upload: { ext: type, maxSize: 20 * 1024 * 1024 },
  });
});

// --- Upload file ---
app.post('/api/obf/upload', (req, res, next) => {
  upload.single('file')(req, res, err => {
    if (err) {
      if (err.code === 'LIMIT_FILE_SIZE') {
        return res.json({ ok: false, msg: '❌ File quá lớn! Tối đa 20 MB.' });
      }
      return res.json({ ok: false, msg: '❌ Upload lỗi: ' + err.message });
    }
    next();
  });
}, (req, res) => {
  const { clientId } = req.body;
  const s = getSession(clientId);
  if (s.state !== 'awaiting_upload') return res.json({ ok: false, msg: 'Sai bước' });
  if (!req.file) return res.json({ ok: false, msg: 'Không có file' });
  if (!req.file.originalname.toLowerCase().endsWith('.' + s.ft)) {
    return res.json({ ok: false, msg: `File phải có đuôi .${s.ft}` });
  }

  s.code = req.file.buffer.toString('utf8');
  s.name = req.file.originalname;
  s.state = 'awaiting_key';

  const size = s.code.length.toLocaleString();
  res.json({
    ok: true,
    step: 'key',
    msg: `✅ Đã nhận file **${s.name}** (${size} ký tự)\n\n🔐 **Thêm key bảo vệ?**\nKey check sẽ được chèn ở vị trí 2/3 file, băm SHA256 + XOR ẩn.`,
    options: [
      { value: 'y', label: '🔐 Có — thêm key' },
      { value: 'n', label: '⏭️ Không — bỏ qua' },
    ],
  });
});

// --- Chọn key ---
app.post('/api/obf/key', (req, res) => {
  const { clientId, choice, key } = req.body;
  const s = getSession(clientId);
  if (s.state !== 'awaiting_key') return res.json({ ok: false, msg: 'Sai bước' });

  if (choice === 'y') {
    if (!key || !key.trim()) return res.json({ ok: false, msg: 'Key không được trống' });
    s.addKey = true;
    s.key = key.trim();
  } else {
    s.addKey = false;
    s.key = null;
  }

  s.state = 'awaiting_obf';
  const obfList = s.ft === 'js' ? JS_OBF : PY_OBF;

  res.json({
    ok: true,
    step: 'obftype',
    msg: `✅ Key: **${s.addKey ? 'CÓ' : 'KHÔNG'}**\n\n⚙️ **Chọn kiểu obfuscation:**`,
    options: Object.entries(obfList).map(([k, v]) => ({ value: k, label: v.name })),
  });
});

// --- Chọn obf type & chạy ---
app.post('/api/obf/run', async (req, res) => {
  const { clientId, type } = req.body;
  const s = getSession(clientId);
  if (s.state !== 'awaiting_obf') return res.json({ ok: false, msg: 'Sai bước' });

  const now = Date.now();
  if (s.cooldownUntil && now < s.cooldownUntil) {
    const remaining = Math.ceil((s.cooldownUntil - now) / 1000);
    return res.json({ ok: false, cooldown: true, remaining, msg: `⏳ Còn **${remaining}s** mới được obf tiếp.` });
  }

  const list = s.ft === 'js' ? JS_OBF : PY_OBF;
  if (!list[type]) return res.json({ ok: false, msg: 'Kiểu không hợp lệ' });

  try {
    let working = s.code;
    if (s.addKey) {
      working = injectKey(working, s.ft, s.key, 'Nhập key:');
    }

    const outCode = list[type].fn(working);

    let verifyOk = true;
    let verifyErr = null;
    const vp = path.join(TMP, `.v_${Date.now()}_${Math.random().toString(36).slice(2, 6)}.${s.ft}`);
    fs.writeFileSync(vp, outCode, 'utf8');

    try {
      if (s.ft === 'js') {
        const r = spawnSync('node', ['--check', vp], { timeout: 10000 });
        if (r.status !== 0) {
          verifyOk = false;
          verifyErr = (r.stderr || '').toString().slice(0, 200);
        }
      } else if (PYTHON) {
        const r = spawnSync(PYTHON, ['-m', 'py_compile', vp], { timeout: 10000 });
        if (r.status !== 0) {
          verifyOk = false;
          verifyErr = (r.stderr || '').toString().slice(0, 200);
        }
      }
    } catch (e) {
      verifyOk = false;
      verifyErr = e.message;
    }
    try { fs.unlinkSync(vp); } catch (_) {}

    let finalCode = outCode;
    if (!verifyOk) {
      const fb = s.ft === 'js' ? jsBase64(working) : pyBase64(working);
      finalCode = fb;
      verifyErr = 'Fallback Base64 (obf gốc lỗi cú pháp)';
    }

    const token = crypto.randomBytes(8).toString('hex');
    const outName = s.name.replace(new RegExp(`\\.${s.ft}$`, 'i'), `_obf.${s.ft}`);
    const outPath = path.join(TMP, `${token}_${outName}`);
    fs.writeFileSync(outPath, finalCode, 'utf8');

    s.outPath = outPath;
    s.outName = outName;
    s.state = 'done';
    s.cooldownUntil = Date.now() + COOLDOWN_MS;

    const oLen = s.code.length;
    const nLen = finalCode.length;
    const ratio = oLen === 0 ? 0 : ((nLen / oLen) * 100).toFixed(1);

    res.json({
      ok: true,
      step: 'done',
      msg: `✅ **Hoàn tất!**\n\n📊 Từ **${oLen.toLocaleString()}** → **${nLen.toLocaleString()}** ký tự (${ratio}%)\n📝 File ra: \`${outName}\`${verifyErr ? '\n⚠️ ' + verifyErr : ''}\n\n⏳ **Chờ 10s để obf tiếp...**`,
      download: { token, name: outName },
      cooldownMs: COOLDOWN_MS,
    });
  } catch (e) {
    res.json({ ok: false, msg: 'Lỗi obf: ' + e.message });
  }
});

// --- Download ---
app.get('/api/obf/download/:token', (req, res) => {
  const { token } = req.params;
  if (!token || !/^[a-f0-9]{16}$/.test(token)) return res.status(400).send('Invalid token');
  const files = fs.readdirSync(TMP).filter(f => f.startsWith(token + '_'));
  if (!files.length) return res.status(404).send('Not found');
  const fp = path.join(TMP, files[0]);
  const name = files[0].replace(token + '_', '');
  res.setHeader('Content-Type', 'application/octet-stream');
  res.setHeader('Content-Disposition', `attachment; filename="${name}"`);
  fs.createReadStream(fp).pipe(res);
});

// --- Health ---
app.get('/api/health', (req, res) => {
  res.json({
    ok: true,
    python: PYTHON || 'not-found',
    node: process.version,
    uptime: process.uptime(),
  });
});

// --- Root ---
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'indexobf.html'));
});

// ==================== START ====================
app.listen(PORT, () => {
  console.log(`\n  🌈 ═══════════════════════════════════════════════════`);
  console.log(`  👑  OBF Bot Web — Final Build v2.1`);
  console.log(`  🌈 ═══════════════════════════════════════════════════`);
  console.log(`  🌐 URL:      http://localhost:${PORT}`);
  console.log(`  🐍 Python:   ${PYTHON || '❌ not-found (PY obf sẽ fallback Base64)'}`);
  console.log(`  📦 Max size: 20 MB`);
  console.log(`  ⏳ Cooldown: 10 giây sau mỗi lần obf`);
  console.log(`  🎵 Music:    ZingMP3 playlist 3 bài`);
  console.log(`  🌈 ═══════════════════════════════════════════════════`);
  console.log(`  by 006 dz - deep seek bypass\n`);
});

process.on('uncaughtException', err => {
  console.error(`\n💥 Uncaught: ${err.message}\n`);
});
process.on('unhandledRejection', err => {
  console.error(`\n💥 Unhandled: ${err && err.message ? err.message : err}\n`);
});