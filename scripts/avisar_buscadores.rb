# Avisa las direcciones del sitio a Bing y a los demás buscadores de IndexNow.
# Uso, con el sitio ya publicado: ruby scripts/avisar_buscadores.rb https://usuario.github.io/repositorio
# La clave es pública: está en el archivo .txt de la raíz y solo demuestra que el sitio es propio.
require "json"
require "net/http"

Dir.chdir(File.expand_path("..", __dir__))
base = ARGV[0].to_s.chomp("/")
abort "Falta la dirección del sitio" unless base.start_with?("https://")
clave = Dir["*.txt"].map { |f| File.basename(f, ".txt") }.grep(/\A\h{32}\z/).first or abort "Falta el archivo de la clave"

sitemap = Net::HTTP.get_response(URI("#{base}/sitemap.xml"))
abort "No se pudo leer el mapa del sitio (#{sitemap.code})" unless sitemap.is_a?(Net::HTTPSuccess)
direcciones = sitemap.body.scan(%r{<loc>(.*?)</loc>}).flatten
respuesta = Net::HTTP.post(URI("https://api.indexnow.org/indexnow"),
                           JSON.generate(host: URI(base).host, key: clave, keyLocation: "#{base}/#{clave}.txt", urlList: direcciones),
                           "Content-Type" => "application/json; charset=utf-8")
puts "#{direcciones.size} direcciones enviadas. Respuesta de IndexNow: #{respuesta.code} #{respuesta.body}"
exit 1 unless %w[200 202].include?(respuesta.code)
