#!/usr/bin/env node
// Recupera los datos del proveedor de la app que ya está en la tele, para reinstalar
// desde un ordenador que no tiene webos/tv-config.local.json.
//   node webos-config-from-tv.cjs <carpeta copiada de la tele> <tv-config.js de salida>
// No enseña ningún valor: solo dice cuáles ha encontrado.
const fs = require('fs')
const path = require('path')
const vm = require('vm')

const [dir, out] = process.argv.slice(2)
if (!dir || !out) { console.error('Uso: <carpeta de la app> <salida>'); process.exit(1) }

let cfg
const packed = path.join(dir, 'tv-config.js')
if (fs.existsSync(packed)) {
  const box = { window: {} }
  vm.runInNewContext(fs.readFileSync(packed, 'utf8'), box)
  cfg = box.window.__TV_CONFIG__
} else {
  // Hasta el 2-ene-2027 iban dentro del programa.
  const assets = path.join(dir, 'assets')
  const js = fs.readdirSync(assets).filter(f => f.endsWith('.js')).map(f => fs.readFileSync(path.join(assets, f), 'utf8')).join('\n')
  const STR = `(?:"(?:[^"\\\\]|\\\\.)*"|'(?:[^'\\\\]|\\\\.)*')`
  const lit = re => { const m = js.match(re); return m ? JSON.parse(JSON.stringify(vm.runInNewContext(`(${m[1]})`))) : null }
  cfg = {
    m3uMirrors: lit(new RegExp(`=(\\[${STR}(?:,${STR})*\\]),[\\w$]+=(?:\\{url:${STR},username:|null)`)) ?? [],
    xtream: lit(new RegExp(`=(\\{url:${STR},username:${STR},password:${STR}\\})`)),
    fallbackProxy: lit(new RegExp(`=(${STR})\\.replace\\(/\\\\/\\+\\$/,""\\)`)) || null,
    devSessionToken: lit(new RegExp(`=(${STR});return fetch\\(\`https://developer\\.lge\\.com/secure/Reset`)),
  }
}
console.log(`listas: ${cfg.m3uMirrors.length} · portal: ${cfg.xtream ? 'sí' : 'no'} · salida de reserva: ${cfg.fallbackProxy ? 'sí' : 'no'} · sesión de desarrollador: ${cfg.devSessionToken ? 'sí' : 'no'}`)
if (!cfg.m3uMirrors.length && !cfg.xtream) { console.error('Sin datos del proveedor: no se escribe nada'); process.exit(1) }
fs.writeFileSync(out, `window.__TV_CONFIG__ = ${JSON.stringify(cfg)}\n`, { mode: 0o600 })
