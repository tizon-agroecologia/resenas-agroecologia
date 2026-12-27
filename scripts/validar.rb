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
vistos = {}

Dir["_resenas/**/*.md"].sort.each do |ruta|
  error = ->(m) { errores << "#{ruta}: #{m}" }
  nombre = File.basename(ruta, ".md")
  carpeta = File.basename(File.dirname(ruta))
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

  o = d["original"]
  if o.is_a?(Hash)
    %w[titulo].each { |c| error.("falta '#{c}' en 'original'") if o[c].to_s.strip.empty? }
    error.("'autores' de 'original' debe ser una lista") unless o["autores"].is_a?(Array) && o["autores"].any?
    error.("'anio' de 'original' debe ser un año, sin comillas") unless o["anio"].is_a?(Integer)
    error.("'enlace' de 'original' debe empezar con http") unless o["enlace"].nil? || o["enlace"].to_s.start_with?("http")
  else
    error.("faltan los datos del artículo en 'original'")
    o = {}
  end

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

  de_la_resena = Array(d["temas"])
  error.("el primer tema debe ser la carpeta donde está el archivo (#{carpeta})") unless de_la_resena.first == carpeta
  (de_la_resena - temas).each { |t| error.("el tema '#{t}' no existe en _temas/") }

  versiones = Array(d["versiones"])
  ([d["doi"], o["doi"]] + versiones.map { |v| v["doi"] if v.is_a?(Hash) }).compact.each do |doi|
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
    error.("la reseña '#{d['resena']}' no existe") if d["resena"] && !vistos[d["resena"]]
    error.("'enlace' debe empezar con http") unless d["enlace"].nil? || d["enlace"].to_s.start_with?("http")
    error.("el archivo ya está en #{archivos[d['archivo']]}") if d["archivo"] && archivos[d["archivo"]]
    archivos[d["archivo"]] = ruta
    por_confirmar += 1 if %w[titulo autoria anio unidad].any? { |c| d[c].to_s =~ /a confirmar/i }
  end
end

if errores.empty?
  puts "Reseñas correctas: #{vistos.size}"
  puts "Documentos correctos: #{cantidad['trabajos']} en temas y #{cantidad['materiales']} en apartados"
  puts "Con algún dato a confirmar: #{por_confirmar}"
else
  puts errores
  exit 1
end
