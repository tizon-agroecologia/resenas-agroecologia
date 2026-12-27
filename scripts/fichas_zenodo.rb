# Crea en zenodo/ la ficha de cada reseña, con los datos para cargarla a mano.
# Uso: ruby scripts/fichas_zenodo.rb
# No se conecta con Zenodo ni publica nada.
require "yaml"
require "date"

Dir.chdir(File.expand_path("..", __dir__))

def referencia(obra)
  texto = "#{obra['autores'].join('; ')} (#{obra['anio']}). #{obra['titulo']}."
  texto += " #{obra['publicacion']}." if obra["publicacion"]
  texto += " https://doi.org/#{obra['doi']}" if obra["doi"]
  texto
end

Dir["_resenas/*.md"].sort.each do |ruta|
  nombre = File.basename(ruta, ".md")
  datos = YAML.safe_load(File.read(ruta, encoding: "UTF-8")[/\A---\s*\n(.*?)\n---/m, 1], permitted_classes: [Date])
  obras = datos["obras"]
  autores = datos["autores"].map do |a|
    linea = "#{a['apellido']}, #{a['nombre']}"
    linea += ". ORCID #{a['orcid']}" if a["orcid"]
    linea += ". Afiliación: #{a['afiliacion']}" if a["afiliacion"]
    "- #{linea}"
  end
  con_direccion = obras.select { |o| o["doi"] || o["enlace"] }
  relacionados = con_direccion.map { |o| "- #{o['doi'] || o['enlace']}" }
  relacionados = ["Ninguno: los trabajos de este tema no tienen DOI ni una dirección pública conocida."] if relacionados.empty?

  File.write("zenodo/#{nombre}.md", <<~FICHA)
    # #{datos['title']}

    #{datos['borrador'] || datos['doi_reservado'] ? '**Sin publicar en Zenodo.** Publicar recién cuando esté aprobado el texto: después no se puede borrar.' : 'Publicada en Zenodo.'}

    | Campo en Zenodo | Qué poner |
    |---|---|
    | Archivo (Files) | El PDF de la reseña, ya con su DOI |
    | DOI reservado | #{datos['doi'] || '`10.5281/zenodo.` ______ (elegir **No** y pulsar **Get a DOI now!**)'} |
    | Tipo (Resource type) | Publication / Other |
    | Título (Title) | #{datos['title']} |
    | Fecha (Publication date) | El día en que se publica |
    | Licencia (License) | #{datos['licencia'] == 'CC BY 4.0' ? 'Creative Commons Attribution 4.0 International (CC BY 4.0)' : datos['licencia'] || 'PENDIENTE: falta elegirla'} |
    | Idioma (Languages) | Spanish |
    | Visibilidad (Visibility) | Public |

    ## Autoría (Creators)

    #{autores.join("\n")}

    ## Descripción (Description)

    #{datos['respuesta']}

    Reseña temática que reúne #{obras.size} trabajos de agroecología vinculados a INTA. Los trabajos reseñados conservan su autoría original y no se incluyen en este registro.

    ## Palabras clave (Keywords and subjects)

    #{(['agroecología'] + datos['palabras_clave']).uniq.map { |p| "- #{p}" }.join("\n")}

    ## Trabajos relacionados (Related works)

    Relación: **Reviews** (reseña a).

    #{relacionados.join("\n")}

    ## Referencias (References)

    #{obras.map { |o| "- #{referencia(o)}" }.join("\n")}
  FICHA
end
puts "Fichas creadas: #{Dir['zenodo/*.md'].count { |f| File.basename(f) != 'README.md' }}"
