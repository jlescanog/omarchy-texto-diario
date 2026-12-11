.pragma library

// Todo lo que sale de aquí se muestra como texto plano.
function plain(html) {
  return String(html || "")
    .replace(/<[^>]*>/g, "")
    .replace(/&nbsp;/g, " ").replace(/&lt;/g, "<").replace(/&gt;/g, ">")
    .replace(/&quot;/g, "\"").replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&")
    .replace(/\s+/g, " ").trim()
}

function part(html, pattern, limit) {
  var match = pattern.exec(html)
  return match ? plain(match[1]).slice(0, limit) : ""
}

// Devuelve { title, verse, body }, o null si la respuesta no trae texto diario.
function parse(raw) {
  try {
    var items = JSON.parse(raw).items
    for (var i = 0; i < items.length; i++) {
      var html = String(items[i].content || "")
      // La respuesta también trae el programa semanal; solo el texto diario tiene themeScrp.
      if (html.indexOf("themeScrp") < 0) continue
      var result = {
        title: part(html, /<h2[^>]*>([\s\S]*?)<\/h2>/, 200),
        verse: part(html, /<p[^>]*themeScrp[^>]*>([\s\S]*?)<\/p>/, 1000),
        body: part(html, /<div class="bodyTxt">([\s\S]*?)<\/div>/, 8000)
      }
      return result.verse && result.body ? result : null
    }
  } catch (e) {}
  return null
}
