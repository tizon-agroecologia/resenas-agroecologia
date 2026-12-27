# Revisa las reseñas y las listas de documentos antes de publicar.
# Uso: ruby scripts/validar.rb
require "yaml"
require "date"

Dir.chdir(File.expand_path("..", __dir__))
DOI = %r{\A10\.\d{4,9}/\S+\z}
MAX_PDF = 5 * 1024 * 1024 # límite de Google Scholar
errores = []

def ficha(ruta)
  texto = File.read(ruta, encoding: "UTF-8")
  bloque = texto[/\A---\s*\n(.*?)\n---\s*(\n|\z)/m, 1] or raise "falta el encabezado entre líneas ---"
  datos = YAML.safe_load(bloque, permitted_classes: [Date, Time])
  datos.is_a?(Hash) ? datos : raise("el encabezado está vacío")
end

temas = Dir["_temas/*.md"].map { |r| File.basename(r, ".md") }
trabajos = begin
  Array(YAML.safe_load(File.read("_data/trabajos.yml", encoding: "UTF-8"))).grep(Hash)
rescue StandardError
  [] # el error se informa más abajo, al revisar las listas
end
vistos = {}

Dir["_resenas/*.md"].sort.each do |ruta|
  error = ->(m) { errores << "#{ruta}: #{m}" }
  nombre = File.basename(ruta, ".md")
  begin
    d = ficha(ruta)
  rescue StandardError => e
    error.("no se puede leer la ficha (#{e.message})")
    next
  end

  error.("el nombre de archivo solo puede tener minúsculas sin tilde, números y guiones") unless nombre =~ /\A[a-z0-9]+(-[a-z0-9]+)*\z/
  error.("ya existe otra reseña con ese nombre: #{vistos[nombre]}") if vistos[nombre]
  vistos[nombre] = ruta

  %w[title respuesta].each { |c| error.("falta '#{c}'") if d[c].to_s.strip.empty? }
  error.("'fecha' debe tener la forma AAAA-MM-DD, sin comillas") unless d["fecha"].is_a?(Date)

  error.("'enfoque' debe ser investigacion o iap") unless %w[investigacion iap].include?(d["enfoque"])

  obras = d["obras"]
  unless obras.is_a?(Array) && obras.any? && obras.all? { |o| o.is_a?(Hash) }
    error.("falta la lista 'obras' con los trabajos reseñados")
    obras = []
  end
  obras.each do |o|
    %w[clave archivo titulo anio].each { |c| error.("falta '#{c}' en la obra #{o['clave'] || o['titulo']}") if o[c].to_s.strip.empty? }
    error.("'autores' de #{o['clave']} debe ser una lista") unless o["autores"].is_a?(Array) && o["autores"].any?
    error.("'enlace' de #{o['clave']} debe empezar con http") unless o["enlace"].nil? || o["enlace"].to_s.start_with?("http")
  end

  # Cada trabajo del tema tiene que estar en 'obras', y cada obra, citada en el texto.
  claves = obras.map { |o| o["clave"] }
  error.("hay claves repetidas en 'obras'") if claves.uniq.size != claves.size
  citadas = File.read(ruta, encoding: "UTF-8").scan(/\]\(#([a-z0-9-]+)\)/).flatten.uniq
  (claves - citadas).each { |c| error.("el texto no cita la obra '#{c}'") }
  (citadas - claves).each { |c| error.("el texto cita '#{c}', que no está en 'obras'") }
  del_tema = trabajos.select { |t| t["tema"] == d["tema"] }.map { |t| t["archivo"] }
  (del_tema - obras.map { |o| o["archivo"] }).each { |a| error.("falta en 'obras' el trabajo del tema: #{a}") }
  (obras.map { |o| o["archivo"] } - del_tema).each { |a| error.("la obra #{a} no figura en el tema en _data/trabajos.yml") }

  # El título termina con los años del trabajo más viejo y del más nuevo.
  anios = obras.map { |o| o["anio"].to_s[/\d{4}/] }.compact
  rango = "(#{anios.min}-#{anios.max})"
  error.("el título debe terminar con #{rango}") unless anios.empty? || d["title"].to_s.end_with?(rango)

  autores = d["autores"]
  if autores.is_a?(Array) && autores.any?
    autores.each do |a|
      error.("cada autor necesita 'nombre' y 'apellido'") unless a.is_a?(Hash) && a["nombre"] && a["apellido"]
      orcid = a["orcid"] if a.is_a?(Hash)
      error.("ORCID inválido: #{orcid}") if orcid && orcid !~ /\A(\d{4}-){3}\d{3}[\dX]\z/
    end
  elsif !d["borrador"]
    error.("falta 'autores' (solo puede faltar en un borrador)")
  end

  error.("el archivo debe llamarse como su tema (#{d['tema']}.md)") unless d["tema"] == nombre
  error.("el tema '#{d['tema']}' no existe en _temas/") unless temas.include?(d["tema"])

  versiones = Array(d["versiones"])
  ([d["doi"]] + obras.map { |o| o["doi"] } + versiones.map { |v| v["doi"] if v.is_a?(Hash) }).compact.each do |doi|
    error.("DOI inválido: #{doi} (va sin https://doi.org/)") unless doi.to_s =~ DOI
  end

  next unless d["pdf"]
  pdf = "resenas/#{nombre}/#{d['pdf']}"
  if !File.file?(pdf) then error.("no se encuentra el PDF #{pdf}")
  elsif File.size(pdf) > MAX_PDF then error.("el PDF supera 5 MB y Google Académico no lo indexaría")
  end
end

# Listas de documentos de los temas y de los apartados
apartados = Dir["_apartados/*.md"].map { |r| File.basename(r, ".md") }
archivos = {}
por_confirmar = 0
originales = []
fichas = []
cantidad = {}
{ "trabajos" => ["tema", temas, %w[titulo autoria anio tipo pregunta archivo]],
  "materiales" => ["apartado", apartados, %w[titulo autoria anio grupo archivo]] }.each do |lista, (lugar, validos, campos)|
  ruta = "_data/#{lista}.yml"
  begin
    documentos = YAML.safe_load(File.read(ruta, encoding: "UTF-8"))
    raise "debe ser una lista" unless documentos.is_a?(Array) && documentos.all? { |d| d.is_a?(Hash) }
  rescue StandardError => e
    errores << "#{ruta}: no se puede leer (#{e.message})"
    next
  end
  cantidad[lista] = documentos.size
  documentos.each_with_index do |d, i|
    error = ->(m) { errores << "#{ruta}, documento #{i + 1} (#{d['titulo'] || 'sin título'}): #{m}" }
    campos.each { |c| error.("falta '#{c}'") if d[c].to_s.strip.empty? }
    error.("el #{lugar} '#{d[lugar]}' no existe") unless validos.include?(d[lugar])
    error.("'enfoque' debe ser investigacion o iap") if lista == "trabajos" && !%w[investigacion iap].include?(d["enfoque"])
    error.("'enlace' debe empezar con http") unless d["enlace"].nil? || d["enlace"].to_s.start_with?("http")
    error.("el archivo ya está en #{archivos[d['archivo']]}") if d["archivo"] && archivos[d["archivo"]]
    archivos[d["archivo"]] = ruta
    if d["original"]
      error.("no se encuentra #{d['original']}") unless d["original"].to_s.start_with?("originales/") && File.file?(d["original"].to_s)
      error.("falta 'peso'") if d["peso"].to_s.empty?
      originales << d["original"]
      if d["ficha"].to_s !~ /\A[a-z0-9]+(-[a-z0-9]+)*\z/ then error.("falta 'ficha' o tiene caracteres no válidos")
      elsif fichas.include?(d["ficha"]) then error.("la ficha '#{d['ficha']}' está repetida")
      elsif !File.file?("textos/#{d['ficha']}.md") then error.("falta textos/#{d['ficha']}.md (crearlo con scripts/extraer_textos.py)")
      end
      fichas << d["ficha"]
    end
    por_confirmar += 1 if %w[titulo autoria anio unidad].any? { |c| d[c].to_s =~ /a confirmar/i }
  end
end

subidos = Dir["originales/*/*"]
(subidos - originales).each { |f| errores << "#{f}: no figura en _data/, así que se publicaría sin su autoría" }
peso = subidos.sum { |f| File.size(f) }
errores << "los originales pesan más de 930 MB; con los textos, el sitio pasaría de 1 GB" if peso > 930_000_000

if errores.empty?
  puts "Originales: #{subidos.size} (#{peso / 1_000_000} MB)"
  puts "Reseñas correctas: #{vistos.size}"
  puts "Documentos correctos: #{cantidad['trabajos']} en temas y #{cantidad['materiales']} en apartados"
  puts "Con algún dato a confirmar: #{por_confirmar}"
else
  puts errores
  exit 1
end
