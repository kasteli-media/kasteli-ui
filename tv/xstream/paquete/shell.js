// Arranque de la app de la tele: decide qué versión del programa se ejecuta.
//
// El paquete instalado trae una versión (app.js) y esto busca otra más nueva en
// internet, la guarda y la arranca, para no tener que reinstalar desde el PC. Ante
// cualquier problema (sin internet, descarga a medias, versión que no arranca) se usa
// la que ya había. Este archivo solo cambia reinstalando: que sea pequeño y aguante.
// Detalle en WEBOS.md, «Actualizaciones».
(function () {
  'use strict'
  var SHELL = 1 // versión de este arranque; el manifiesto puede exigir una más nueva
  var BASE = window.__XS_UPDATE_BASE__ || 'https://raw.githubusercontent.com/kasteli-media/kasteli-ui/main/tv/xstream/'
  var PACKAGED = window.__XS_PACKAGED__ || 0
  var CHECK_MS = 2500      // lo que se espera a saber si hay versión nueva
  var DOWNLOAD_MS = 15000  // y a descargarla; si tarda más, queda para la próxima
  var READY_MS = 15000     // una versión descargada que no arranca en esto está rota
  var RECHECK_MS = 3600000
  var KEY_BAD = 'xstream-shell-bad'
  var KEY_TRIES = 'xstream-shell-tries'

  var label = document.getElementById('shell')
  var lastCheck = 0
  var running = 0

  function get(k) { try { return localStorage.getItem(k) || '' } catch (e) { return '' } }
  function set(k, v) { try { v ? localStorage.setItem(k, v) : localStorage.removeItem(k) } catch (e) { /* lleno o bloqueado */ } }
  function isBad(build) { return get(KEY_BAD) === String(build) }

  // ── Versión guardada (IndexedDB: en localStorage no cabe junto a la lista de canales)
  function db(mode, run) {
    return new Promise(function (ok, fail) {
      var open = indexedDB.open('xstream-shell', 1)
      open.onupgradeneeded = function () { open.result.createObjectStore('app') }
      open.onerror = function () { fail(open.error) }
      open.onsuccess = function () {
        var tx = open.result.transaction('app', mode)
        var req = run(tx.objectStore('app'))
        tx.oncomplete = function () { open.result.close(); ok(req.result) }
        tx.onerror = tx.onabort = function () { open.result.close(); fail(tx.error) }
      }
    })
  }
  function load() {
    return db('readonly', function (s) { return s.get('current') })
      .then(function (a) { return a && a.build && a.code ? a : null })
      .catch(function () { return null })
  }
  function save(app) {
    return db('readwrite', function (s) { return s.put(app, 'current') }).catch(function () {})
  }

  // ── Versión publicada
  function check(than) {
    lastCheck = Date.now()
    return fetch(BASE + 'manifest.json?t=' + lastCheck, { cache: 'no-store' })
      .then(function (r) { if (!r.ok) throw new Error('HTTP ' + r.status); return r.json() })
      .then(function (m) {
        var usable = m && m.build > than && (m.shell || 1) <= SHELL && /^[\w.-]+\.js$/.test(m.file) && !isBad(m.build)
        return usable ? m : null
      })
  }
  function download(m) {
    return fetch(BASE + m.file, { cache: 'no-store' })
      .then(function (r) { if (!r.ok) throw new Error('HTTP ' + r.status); return r.arrayBuffer() })
      .then(function (buf) {
        if (buf.byteLength !== m.size) throw new Error('Descarga incompleta')
        return sha256(buf).then(function (hash) {
          if (hash && hash !== m.sha256) throw new Error('La descarga no coincide')
          var app = { build: m.build, code: new TextDecoder('utf-8').decode(buf) }
          return save(app).then(function () { return app })
        })
      })
  }
  function sha256(buf) {
    if (!window.crypto || !crypto.subtle) return Promise.resolve('')
    return crypto.subtle.digest('SHA-256', buf).then(function (d) {
      return Array.prototype.map.call(new Uint8Array(d), function (b) { return ('0' + b.toString(16)).slice(-2) }).join('')
    })
  }

  // ── Arrancar
  function run(app) {
    label.textContent = ''
    running = app ? app.build : PACKAGED
    window.__XS_BUILD__ = running
    var s = document.createElement('script')
    if (app) {
      guard(app.build)
      s.textContent = app.code
    } else {
      s.src = 'app.js'
    }
    document.body.appendChild(s)
  }

  /** Vigila una versión descargada: si no llega a pintar, se descarta y se vuelve a la del paquete. */
  function guard(build) {
    // Si la tele se apaga a mitad de arranque no es culpa de la versión: al segundo intento fallido.
    set(KEY_TRIES, build + ':' + (tries(build) + 1))
    var done = false
    function bad() {
      if (done) return
      done = true
      set(KEY_BAD, String(build))
      set(KEY_TRIES, '')
      if (isBad(build)) location.reload()
    }
    var timer = setTimeout(bad, READY_MS)
    window.addEventListener('error', bad)
    window.__XS_READY__ = function () {
      done = true
      clearTimeout(timer)
      window.removeEventListener('error', bad)
      set(KEY_TRIES, '')
    }
  }
  function tries(build) {
    var t = get(KEY_TRIES).split(':')
    return t[0] === String(build) ? Number(t[1]) || 0 : 0
  }

  load().then(function (stored) {
    if (stored && tries(stored.build) >= 2) { set(KEY_BAD, String(stored.build)); set(KEY_TRIES, '') }
    var best = stored && stored.build > PACKAGED && !isBad(stored.build) ? stored : null
    var started = false
    function start(app) {
      if (started) return
      started = true
      clearTimeout(timer)
      run(app)
    }
    var timer = setTimeout(function () { start(best) }, CHECK_MS)
    check(best ? best.build : PACKAGED)
      .then(function (m) {
        if (!m) return best
        if (!started) {
          label.textContent = 'Actualizando XStream…'
          clearTimeout(timer)
          timer = setTimeout(function () { start(best) }, DOWNLOAD_MS)
        }
        return download(m)
      })
      .then(start, function () { start(best) })
  })

  // La tele puede tener la app días en segundo plano sin volver a arrancarla. Se mira
  // cada hora de uso y el cambio se hace solo con la app escondida y sin vídeo.
  var pending = false
  function swap() {
    if (!pending || !document.hidden || document.querySelector('video')) return
    // webOS conserva los parámetros con los que se abrió: sin esto repetiría aquel canal.
    try { sessionStorage.setItem('xstream-shell-reloaded', '1') } catch (e) { return }
    location.reload()
  }
  document.addEventListener('visibilitychange', function () {
    swap()
    if (!running || Date.now() - lastCheck < RECHECK_MS) return
    check(running)
      .then(function (m) { return m && download(m) })
      .then(function (app) { if (app) { pending = true; swap() } })
      .catch(function () {})
  })
})()
