# Prepara las páginas de los documentos y las versiones para sistemas de IA.
# Uso, alrededor de la construcción con Jekyll:
#   ruby scripts/capa_ia.rb antes             crea _documentos/ a partir de _data/ y textos/
#   ruby scripts/capa_ia.rb despues [_site]   agrega al sitio los .md, llms-full.txt y el catálogo
require "yaml"
require "json"
require "csv"
require "cgi"
require "date"
require "fileutils"

Dir.chdir(File.expand_path("..", __dir__))
Encoding.default_external = Encoding::UTF_8
MAXIMO = 150_000 # caracteres por página; los textos más largos se dividen
AVISO_TEXTO = "Texto extraído automáticamente del original. Puede tener errores, y faltan las imágenes y el formato de algunas tablas. Para citar, conviene revisar el original."

def leer_ficha(ruta)
  _, encabezado, cuerpo = File.read(ruta).split(/^---\s*$\n?/, 3)
  [YAML.safe_load(encabezado, permitted_classes: [Date]), cuerpo]
end

RESENAS = Dir["_resenas/*.md"].sort.to_h { |r| [File.basename(r, ".md"), leer_ficha(r)] }.reject { |_, (d, _)| d["borrador"] }
SECCIONES = %w[temas apartados].to_h { |s| [s, Dir["_#{s}/*.md"].to_h { |r| [File.basename(r, ".md"), leer_ficha(r).first["title"]] }] }
OBRAS = RESENAS.values.flat_map { |d, _| d["obras"] }.to_h { |o| [o["archivo"], o] }

def seguro?(valor)
  valor && valor.to_s !~ /a confirmar/i
end

DOCUMENTOS = %w[trabajos materiales].flat_map do |lista|
  YAML.safe_load(File.read("_data/#{lista}.yml")).select { |d| d["original"] }.map do |d|
    obra = OBRAS[d["archivo"]] || {}
    seccion, nombre = d["tema"] ? ["temas", d["tema"]] : ["apartados", d["apartado"]]
    d.merge("obra" => obra, "seccion" => seccion, "nombre_seccion" => nombre, "titulo_seccion" => SECCIONES[seccion][nombre],
            "clase" => d["tipo"] || d["grupo"], "formato" => File.extname(d["original"]).delete(".").upcase,
            "ruta" => "/documentos/#{d['ficha']}/")
  end
end

# Divide un texto por páginas del original: [["1", "12", texto], ...]
def partes(texto)
  return [[nil, nil, texto]] if texto.size <= MAXIMO
  grupos = [[]]
  texto.split(/^(?=## Página \d+$)/).each do |pagina|
    grupos << [] if grupos.last.any? && grupos.last.sum(&:size) + pagina.size > MAXIMO
    grupos.last << pagina
  end
  grupos.map { |g| [g.first[/Página (\d+)/, 1], g.last[/Página (\d+)/, 1], g.join] }
end

def nombre_parte(desde, hasta)
  desde == hasta ? "pagina-#{desde}" : "paginas-#{desde}-a-#{hasta}"
end

def titulo_parte(desde, hasta)
  desde == hasta ? "Página #{desde}" : "Páginas #{desde} a #{hasta}"
end

# Las llaves se escapan para que Jekyll no las interprete.
def html(texto)
  CGI.escapeHTML(texto).gsub("{", "&#123;").gsub("}", "&#125;")
end

def texto_html(texto)
  texto.split(/^(```text\n.*?\n```)$/m).flat_map do |trozo|
    next ["<pre>#{html(trozo[/\A```text\n(.*)\n```\z/m, 1])}</pre>"] if trozo.start_with?("```text")
    trozo.split(/\n{2,}/).map(&:strip).reject(&:empty?).map do |p|
      case p
      when /\A## Página (\d+)\z/ then %(<h2 class="pagina" id="pagina-#{$1}">Página #{$1}</h2>)
      when /\A\*(Texto leído.*)\*\z/ then %(<p class="fuente">#{$1}</p>)
      else "<p>#{html(p)}</p>"
      end
    end
  end.join("\n")
end

def antes
  FileUtils.rm_rf("_documentos")
  DOCUMENTOS.each do |d|
    obra = d["obra"]
    trozos = partes(File.read("textos/#{d['ficha']}.md"))
    varias = trozos.size > 1
    base = {
      "layout" => "documento", "title" => d["titulo"], "ficha" => d["ficha"],
      "seccion" => "/#{d['seccion']}/#{d['nombre_seccion']}/", "titulo_seccion" => d["titulo_seccion"],
      "clase" => d["clase"], "autores" => obra["autores"], "publicacion" => obra["publicacion"],
      "doi_original" => obra["doi"], "licencia_original" => obra["licencia"],
      "anio_seguro" => (d["anio"].to_s[/\d{4}/] if seguro?(d["anio"])),
      "con_resena" => (RESENAS[d["tema"]] && RESENAS[d["tema"]].first["title"])
    }.compact
    descripcion = "#{d['autoria']}, #{d['anio']}. #{d['pregunta'] || d['clase']}"
    escribir = lambda do |ruta, datos, cuerpo|
      destino = "_documentos/#{ruta}.html"
      FileUtils.mkdir_p(File.dirname(destino))
      File.write(destino, "#{base.merge(datos).to_yaml}---\n#{cuerpo}\n")
    end
    indice = trozos.map { |a, b, _| { "nombre" => nombre_parte(a, b), "titulo" => titulo_parte(a, b) } } if varias
    escribir.(d["ficha"], { "permalink" => d["ruta"], "descripcion" => descripcion, "partes" => indice }.compact,
              varias ? "" : texto_html(trozos.first.last))
    next unless varias
    trozos.each do |a, b, texto|
      escribir.("#{d['ficha']}--#{nombre_parte(a, b)}",
                { "permalink" => "#{d['ruta']}#{nombre_parte(a, b)}/", "title" => "#{d['titulo']}. #{titulo_parte(a, b)}",
                  "parte" => titulo_parte(a, b), "descripcion" => "#{titulo_parte(a, b)}. #{descripcion}" }, texto_html(texto))
    end
  end
  puts "Documentos: #{DOCUMENTOS.size}. Páginas creadas: #{Dir['_documentos/*.html'].size}"
end

def ficha_md(d, base)
  obra = d["obra"]
  datos = {
    "Autoría" => obra["autores"]&.join("; ") || d["autoria"], "Año" => d["anio"], "Tipo" => d["clase"], "Unidad de INTA" => d["unidad"],
    "Publicado en" => obra["publicacion"] || d["fuente"], "Identificador" => d["identificador"], "DOI" => obra["doi"],
    "Licencia del original" => obra["licencia"], "Pregunta que aborda" => d["pregunta"], "Sección" => "#{d['titulo_seccion']} (#{base}/#{d['seccion']}/#{d['nombre_seccion']}/)",
    "Reseña del tema" => ("#{base}/resenas/#{d['tema']}/index.md" if RESENAS[d["tema"]]),
    "Original" => "#{base}/#{d['original']} (#{d['formato']}, #{d['peso']})", "Página web" => "#{base}#{d['ruta']}"
  }
  "# #{d['titulo']}\n\n#{datos.reject { |_, v| v.to_s.empty? }.map { |k, v| "- #{k}: #{v}" }.join("\n")}\n\n> #{AVISO_TEXTO}\n"
end

def resena_md(nombre, d, cuerpo, base)
  url = "#{base}/resenas/#{nombre}/"
  autores = d["autores"].map { |a| "#{a['nombre']} #{a['apellido']}#{", #{a['afiliacion']}" if a['afiliacion']}" }.join("; ")
  originales = DOCUMENTOS.to_h { |x| [x["archivo"], x] }
  obras = d["obras"].map do |o|
    x = originales[o["archivo"]]
    linea = "- <a id=\"#{o['clave']}\"></a>#{o['autores'].join('; ')} (#{o['anio']}). #{o['titulo']}."
    linea += " #{o['publicacion']}." if o["publicacion"]
    linea += " https://doi.org/#{o['doi']}" if o["doi"]
    linea += " [Texto completo](#{base}#{x['ruta']}index.md). [Original](#{base}/#{x['original']})." if x
    linea
  end
  doi = d["doi_reservado"] ? "#{d['doi']} (reservado; todavía no publicado en Zenodo)" : d["doi"]
  <<~MD
    # #{d['title']}

    - Reseña escrita por: #{autores}
    - Fecha: #{d['fecha']}
    - Tema: #{SECCIONES['temas'][d['tema']]}
    - DOI de la reseña: #{doi}
    - Licencia de la reseña: #{d['licencia']} (#{d['licencia_url']})
    - Página web: #{url}

    > Respuesta breve: #{d['respuesta']}

    #{cuerpo.strip}

    ## Trabajos reseñados

    La autoría de estos trabajos es distinta de la de la reseña. Para los resultados, citar el trabajo original.

    #{obras.join("\n")}
  MD
end

def despues(sitio)
  base = File.read("#{sitio}/index.html")[/rel="canonical" href="([^"]+)"/, 1].chomp("/")
  guardar = lambda do |ruta, texto|
    FileUtils.mkdir_p(File.dirname("#{sitio}#{ruta}"))
    File.write("#{sitio}#{ruta}", texto)
  end

  DOCUMENTOS.each do |d|
    trozos = partes(File.read("textos/#{d['ficha']}.md"))
    if trozos.size == 1
      guardar.("#{d['ruta']}index.md", "#{ficha_md(d, base)}\n#{trozos.first.last}")
    else
      enlaces = trozos.map { |a, b, _| "- [#{titulo_parte(a, b)}](#{base}#{d['ruta']}#{nombre_parte(a, b)}/index.md)" }
      guardar.("#{d['ruta']}index.md", "#{ficha_md(d, base)}\n## Texto completo, en partes\n\n#{enlaces.join("\n")}\n")
      trozos.each do |a, b, texto|
        guardar.("#{d['ruta']}#{nombre_parte(a, b)}/index.md",
                 "# #{d['titulo']}. #{titulo_parte(a, b)}\n\n- Autoría: #{d['autoria']}\n- Año: #{d['anio']}\n- Ficha y demás partes: #{base}#{d['ruta']}index.md\n- Original: #{base}/#{d['original']}\n\n> #{AVISO_TEXTO}\n\n#{texto}")
      end
    end
  end

  textos = RESENAS.map { |nombre, (d, cuerpo)| resena_md(nombre, d, cuerpo, base).tap { |t| guardar.("/resenas/#{nombre}/index.md", t) } }
  guardar.("/llms-full.txt", "#{File.read("#{sitio}/llms.txt").split(/^## /).first.strip}\n\nEste archivo reúne el texto completo de las reseñas. El índice de los documentos originales está en #{base}/llms.txt\n\n#{textos.join("\n---\n\n")}")

  filas = DOCUMENTOS.map do |d|
    { "titulo" => d["titulo"], "autoria" => d["autoria"], "autores" => d["obra"]["autores"], "anio" => d["anio"], "tipo" => d["clase"],
      "seccion" => d["seccion"].chomp("s"), "nombre_seccion" => d["titulo_seccion"], "enfoque" => d["enfoque"], "pregunta" => d["pregunta"],
      "unidad" => d["unidad"], "publicado_en" => d["obra"]["publicacion"] || d["fuente"], "identificador" => d["identificador"],
      "doi" => d["obra"]["doi"], "licencia" => d["obra"]["licencia"],
      "datos_a_confirmar" => %w[titulo autoria anio unidad].reject { |c| d[c].nil? || seguro?(d[c]) },
      "pagina" => "#{base}#{d['ruta']}", "texto" => "#{base}#{d['ruta']}index.md", "original" => "#{base}/#{d['original']}",
      "formato" => d["formato"], "peso" => d["peso"] }
  end
  resenas = RESENAS.map do |nombre, (d, _)|
    { "titulo" => d["title"], "autores" => d["autores"].map { |a| "#{a['nombre']} #{a['apellido']}" }, "fecha" => d["fecha"].to_s, "tema" => SECCIONES["temas"][d["tema"]],
      "respuesta" => d["respuesta"], "palabras_clave" => d["palabras_clave"], "doi" => d["doi"], "doi_publicado" => !d["doi_reservado"], "licencia" => d["licencia"],
      "pagina" => "#{base}/resenas/#{nombre}/", "texto" => "#{base}/resenas/#{nombre}/index.md", "trabajos" => d["obras"].map { |o| o["archivo"] }
        .map { |a| DOCUMENTOS.find { |x| x["archivo"] == a } }.compact.map { |x| "#{base}#{x['ruta']}" } }
  end
  guardar.("/catalogo.json", JSON.pretty_generate("sitio" => "#{base}/", "nota" => "La licencia CC BY 4.0 es solo de las reseñas. Cada documento conserva su autoría y sus condiciones.", "resenas" => resenas, "documentos" => filas.map(&:compact)))
  guardar.("/catalogo.csv", "\uFEFF" + CSV.generate { |csv| csv << filas.first.keys; filas.each { |f| csv << f.values.map { |v| v.is_a?(Array) ? v.join("; ") : v } } })
  peso = Dir["#{sitio}/**/*"].select { |f| File.file?(f) }.sum { |f| File.size(f) }
  puts "Versiones en Markdown: #{Dir["#{sitio}/{documentos,resenas}/**/index.md"].size}. Sitio: #{peso / 1_000_000} MB"
  abort "El sitio supera 1 GB, el límite de GitHub Pages" if peso > 1_000_000_000
end

case ARGV[0]
when "antes" then antes
when "despues" then despues(ARGV[1] || "_site")
else abort "Uso: ruby scripts/capa_ia.rb antes | despues [carpeta del sitio]"
end
