// Imports Theta's UI texts into Dart.
//
//   cd tool/i18n && npm install && node import.mjs [path/to/theta]
//
// Reads every module in <theta>/next-app/lib/i18n/messages, evaluates it (so
// `defineMessages` has already put Danish in place of unreviewed Greenlandic,
// exactly as Theta shows it), and writes for each module `foo` to
// lib/l10n/theta/:
//
//   foo.dart     GENERATED, overwritten on every import: the messages class,
//                every static string in da/en/kl, and the wiring of the
//                function messages.
//   foo.fn.dart  HAND-WRITTEN, created once with TODO stubs and never
//                overwritten: the Dart ports of the function messages
//                (plurals, names, JSX sentences) and their typedefs.
//
// It also writes lib/l10n/theta/_import_report.json: what changed since the
// last import (new, changed and removed keys), and the function messages that
// still have a TODO stub.

import { build } from "esbuild";
import { createHash } from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import { execSync } from "node:child_process";
import { pathToFileURL, fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, "../..");
const upstream = path.resolve(process.argv[2] ?? path.join(root, ".upstream/theta"));
const msgDir = path.join(upstream, "next-app/lib/i18n/messages");
const outDir = path.join(root, "lib/l10n/theta");
const tmpDir = path.join(here, ".build");

let rev = "unknown";
try {
  rev = execSync("git log -1 --format=%h", { cwd: upstream }).toString().trim();
} catch {}

fs.mkdirSync(outDir, { recursive: true });
fs.rmSync(tmpDir, { recursive: true, force: true });
fs.mkdirSync(tmpDir, { recursive: true });

const DART_RESERVED = new Set(
  ("abstract as assert async await base break case catch class const continue covariant default deferred do dynamic else enum export extends extension external factory false final finally for Function get hide if implements import in interface is late library mixin new null of on operator part required rethrow return sealed set show static super switch sync this throw true try type typedef var void when while with yield").split(" "),
);

const snake = (s) => s.replace(/([a-z0-9])([A-Z])/g, "$1_$2").replace(/[^A-Za-z0-9]+/g, "_").toLowerCase();
const pascal = (s) => s.replace(/(^|[^A-Za-z0-9])([a-z])/g, (_, __, c) => c.toUpperCase()).replace(/[^A-Za-z0-9]/g, "").replace(/^./, (c) => c.toUpperCase());
function field(key) {
  let k = key.replace(/[^A-Za-z0-9_]+(.)?/g, (_, c) => (c ? c.toUpperCase() : ""));
  if (/^[0-9]/.test(k)) k = "k" + k;
  if (/^_/.test(k)) k = "u" + k;
  if (DART_RESERVED.has(k)) k += "_";
  return k;
}
const cap = (s) => s[0].toUpperCase() + s.slice(1);
function dartString(s) {
  return "'" + s.replace(/\\/g, "\\\\").replace(/'/g, "\\'").replace(/\$/g, "\\$").replace(/\n/g, "\\n").replace(/\r/g, "\\r").replace(/\t/g, "\\t") + "'";
}

// Anything a messages module imports that is not the i18n core itself (React,
// next/link, components) is replaced by an inert stand-in: only the values
// matter here, and JSX is captured as source for the hand port.
const stubPlugin = {
  name: "stub",
  setup(b) {
    b.onResolve({ filter: /.*/ }, (args) => {
      if (args.kind === "entry-point") return;
      const p = args.path;
      const isI18nCore = /(^|\/)(core|capture)$/.test(p) && args.resolveDir.includes(path.join("lib", "i18n"));
      const isLocal = p.startsWith(".") && path.resolve(args.resolveDir, p).startsWith(path.join(upstream, "next-app/lib/i18n"));
      if (isI18nCore || isLocal) {
        for (const ext of [".ts", ".tsx", "/index.ts"]) {
          const f = path.resolve(args.resolveDir, p) + ext;
          if (fs.existsSync(f)) return { path: f };
        }
      }
      return { path: p, namespace: "stub" };
    });
    b.onLoad({ filter: /.*/, namespace: "stub" }, () => ({
      contents: "const f = function(){ return f; }; module.exports = new Proxy(f, { get: (t, k) => (k === '__esModule' ? false : k === Symbol.toPrimitive ? () => '' : f) });",
      loader: "js",
    }));
  },
};

const shim = path.join(tmpDir, "jsx-shim.js");
fs.writeFileSync(shim, "export function __h(type, props, ...children) { return { $jsx: true, type: typeof type === 'string' ? type : 'Component', props, children }; }\nexport const __f = 'Fragment';\n");

const files = fs.readdirSync(msgDir).filter((f) => /\.(ts|tsx)$/.test(f)).sort();
const reportPath = path.join(outDir, "_import_report.json");
const previous = fs.existsSync(reportPath) ? JSON.parse(fs.readFileSync(reportPath, "utf8")).hashes ?? {} : {};
const report = { upstream: rev, modules: files.length, strings: 0, functions: 0, klPending: 0, todo: [], added: [], changed: [], removed: [], hashes: {} };

for (const file of files) {
  const name = file.replace(/\.(ts|tsx)$/, "");
  const src = path.join(msgDir, file);
  const outfile = path.join(tmpDir, name + ".mjs");
  await build({
    entryPoints: [src],
    bundle: true,
    platform: "node",
    format: "esm",
    outfile,
    jsx: "transform",
    jsxFactory: "__h",
    jsxFragment: "__f",
    inject: [shim],
    plugins: [stubPlugin],
    logLevel: "error",
    define: { "process.env.NEXT_PUBLIC_I18N_CAPTURE": '"0"' },
  });
  const mod = (await import(pathToFileURL(outfile).href)).default;
  const { da, en, kl } = mod;

  // Flatten nested objects (`errors: { notFound: … }` → errorsNotFound).
  const entries = [];
  const walk = (obj, prefix) => {
    for (const [k, v] of Object.entries(obj)) {
      const key = prefix ? prefix + cap(field(k)) : field(k);
      const pathKeys = prefix ? [...walk.path, k] : [k];
      if (v && typeof v === "object" && !Array.isArray(v)) {
        const saved = walk.path;
        walk.path = pathKeys;
        walk(v, key);
        walk.path = saved;
      } else entries.push({ key, path: pathKeys, da: v });
    }
  };
  walk.path = [];
  walk(da, "");
  const get = (obj, p) => p.reduce((o, k) => (o == null ? o : o[k]), obj);

  const cls = pascal(name) + "Messages";
  const base = snake(name);
  const fields = [];
  const inits = { da: [], en: [], kl: [] };
  const fnStubs = [];
  const typedefs = [];

  for (const e of entries) {
    const vals = { da: e.da, en: get(en, e.path), kl: get(kl, e.path) };
    const id = `${name}.${e.path.join(".")}`;
    if (typeof e.da === "string") {
      report.strings++;
      fields.push(`  final String ${e.key};`);
      for (const loc of ["da", "en", "kl"]) {
        const v = typeof vals[loc] === "string" ? vals[loc] : e.da;
        inits[loc].push(`    ${e.key}: ${dartString(v)},`);
      }
      if (vals.kl === e.da && vals.da !== vals.en) report.klPending++;
      report.hashes[id] = createHash("sha1").update(JSON.stringify([vals.da, vals.en, vals.kl])).digest("hex").slice(0, 10);
    } else if (typeof e.da === "function") {
      report.functions++;
      const td = `${pascal(name)}${cap(e.key)}Fn`;
      const arity = e.da.length;
      fields.push(`  /// ${id}: a function message, ported by hand in ${base}.fn.dart.\n  final ${td} ${e.key};`);
      const klPending = vals.kl === e.da;
      if (klPending) report.klPending++;
      for (const loc of ["da", "en", "kl"]) {
        const impl = loc === "kl" && klPending ? `_da${cap(e.key)}` : `_${loc}${cap(e.key)}`;
        inits[loc].push(`    ${e.key}: ${impl},`);
      }
      const params = Array.from({ length: arity }, (_, i) => `Object? a${i}`).join(", ");
      typedefs.push({ td, params, id });
      fnStubs.push({ key: e.key, id, params, src: { da: String(vals.da), en: String(vals.en), kl: String(vals.kl) }, arity });
      report.hashes[id] = createHash("sha1").update(String(vals.da) + String(vals.en) + String(vals.kl)).digest("hex").slice(0, 10);
    } else if (Array.isArray(e.da) && e.da.every((x) => typeof x === "string")) {
      report.strings++;
      fields.push(`  final List<String> ${e.key};`);
      for (const loc of ["da", "en", "kl"]) {
        const arr = Array.isArray(vals[loc]) ? vals[loc] : e.da;
        inits[loc].push(`    ${e.key}: [${arr.map(dartString).join(", ")}],`);
      }
      report.hashes[id] = createHash("sha1").update(JSON.stringify([vals.da, vals.en, vals.kl])).digest("hex").slice(0, 10);
    } else {
      fields.push(`  // ${id}: unsupported value type (${typeof e.da}); port by hand if a screen needs it.`);
    }
  }

  const fnFile = path.join(outDir, `${base}.fn.dart`);
  const fnExists = fs.existsSync(fnFile);

  const out = `// GENERATED by tool/i18n/import.mjs from next-app/lib/i18n/messages/${file}
// (osogdata/theta @ ${rev}, AGPL-3.0, © Os & Data FMBA). Do not edit: re-run
// the import instead. Function messages live in ${base}.fn.dart (hand-written).
// ignore_for_file: lines_longer_than_80_chars, non_constant_identifier_names

import 'package:flutter/widgets.dart';

import '../l10n.dart';
${typedefs.length ? `\npart '${base}.fn.dart';\n` : ""}
class ${cls} {
  const ${cls}._({
${entries.filter((e) => typeof e.da === "string" || typeof e.da === "function" || Array.isArray(e.da)).map((e) => `    required this.${e.key},`).join("\n")}
  });

${fields.join("\n")}

  static const da = ${cls}._(
${inits.da.join("\n")}
  );

  static const en = ${cls}._(
${inits.en.join("\n")}
  );

  static const kl = ${cls}._(
${inits.kl.join("\n")}
  );

  static ${cls} forLocale(AppLocale locale) => switch (locale) {
        AppLocale.da => da,
        AppLocale.en => en,
        AppLocale.kl => kl,
      };

  static ${cls} of(BuildContext context) => forLocale(appLocaleOf(context));
}
`;
  fs.writeFileSync(path.join(outDir, `${base}.dart`), out);

  if (typedefs.length) {
    if (!fnExists) {
      const stubs = fnStubs
        .map((f) => {
          const lines = [`// ---- ${f.id} ----`];
          for (const loc of ["da", "en", "kl"]) {
            lines.push(`// ${loc} (upstream, compiled): ${f.src[loc].replace(/\s+/g, " ").slice(0, 600)}`);
          }
          const args = Array.from({ length: f.arity }, (_, i) => `a${i}`).join(", ");
          for (const loc of ["da", "en", "kl"]) {
            lines.push(`String _${loc}${cap(f.key)}(${f.params}) => todoMessage('${f.id}', [${args}]);`);
          }
          return lines.join("\n");
        })
        .join("\n\n");
      fs.writeFileSync(
        fnFile,
        `// HAND-WRITTEN Dart ports of the function messages in ${file}
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of '${base}.dart';

${typedefs.map((t) => `typedef ${t.td} = String Function(${t.params});`).join("\n")}

${stubs}
`,
      );
    } else {
      // Report keys the hand file does not define yet.
      const have = fs.readFileSync(fnFile, "utf8");
      for (const t of typedefs) if (!have.includes(`typedef ${t.td} `)) report.todo.push(`${t.id} (missing in ${base}.fn.dart)`);
    }
    const fnText = fs.readFileSync(fnFile, "utf8");
    for (const f of fnStubs) if (fnText.includes(`todoMessage('${f.id}'`)) report.todo.push(f.id);
  }
}

for (const id of Object.keys(report.hashes)) {
  if (!(id in previous)) report.added.push(id);
  else if (previous[id] !== report.hashes[id]) report.changed.push(id);
}
for (const id of Object.keys(previous)) if (!(id in report.hashes)) report.removed.push(id);
if (Object.keys(previous).length === 0) report.added = [`(first import: ${Object.keys(report.hashes).length} keys)`];

fs.writeFileSync(reportPath, JSON.stringify(report, null, 2) + "\n");
fs.rmSync(tmpDir, { recursive: true, force: true });
console.log(
  `Imported ${report.modules} modules from theta@${rev}: ${report.strings} strings, ${report.functions} function messages ` +
    `(${report.todo.length} still TODO), ${report.klPending} Greenlandic shown in Danish. ` +
    `Since last import: +${report.added.length} ~${report.changed.length} -${report.removed.length}.`,
);
