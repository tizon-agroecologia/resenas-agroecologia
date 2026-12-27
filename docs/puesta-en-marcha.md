# Puesta en marcha

## 1. Sitio público

1. Crear el repositorio, por ejemplo `resenas-agroecologia`. Puede empezar como privado para revisarlo.
2. Cuando esté listo, pasarlo a **público** en **Settings > General > Danger Zone > Change visibility**. GitHub Pages gratuito lo requiere.
3. En **Settings > Pages > Build and deployment**, elegir **GitHub Actions** como origen.
4. En la pestaña **Actions**, abrir **Publicar el sitio** y pulsar **Run workflow**. Al terminar aparece la dirección. Desde entonces, cada cambio en `main` se publica solo.

Mientras el repositorio sea privado, el flujo revisa y construye el sitio, pero no lo publica.

Si el repositorio se llama `usuario.github.io`, el sitio queda en la raíz del dominio. Con otro nombre queda en `usuario.github.io/nombre/`, y los buscadores no leen `robots.txt` desde una subcarpeta. No impide la indexación, pero en ese caso conviene enviar `sitemap.xml` desde Google Search Console.

## 2. DOI de las reseñas en Zenodo

Cada reseña lleva su propio DOI. Los documentos originales no reciben uno nuevo y la colección completa tampoco.

**No activar la conexión automática entre GitHub y Zenodo.** Esa conexión archiva el repositorio completo en cada versión, con todos los originales, y le asigna un solo DOI al conjunto.

Las reseñas se cargan de a una, con los datos preparados en la carpeta [`zenodo/`](../zenodo/README.md).

## 3. Antes de anunciar el sitio

- Completar título, descripción y responsable en `_config.yml`, y la presentación en `acerca.md`.
- Revisar los borradores y quitar `borrador: true` de los que se publiquen. Si el DOI está reservado y todavía no se publicó en Zenodo, dejar `doi_reservado: true`.

## 4. Versiones para IA

Al publicar, `scripts/capa_ia.rb` crea una página por documento, una versión en Markdown de cada reseña y documento, `llms.txt`, `llms-full.txt` y el catálogo en JSON y CSV. Esos archivos no se editan: salen de `_data/`, `_resenas/` y `textos/`.

Para verlo en una computadora: `ruby scripts/capa_ia.rb antes`, `bundle exec jekyll build` y `ruby scripts/capa_ia.rb despues`.

## 5. Buscadores

- **Bing y otros buscadores.** Después de cada publicación, `scripts/avisar_buscadores.rb` les envía las direcciones con [IndexNow](https://www.indexnow.org/documentation). Usa la clave del archivo `.txt` de la raíz, que no hay que borrar.
- **Google.** No usa IndexNow. Lee `sitemap.xml`, que se carga una sola vez en Search Console. El archivo `google….html` de la raíz demuestra que el sitio es propio: no hay que borrarlo.

## Documentación consultada (diciembre de 2026)

- [Zenodo: reservar un DOI](https://help.zenodo.org/docs/deposit/describe-records/reserve-doi)
- [Zenodo: versiones y DOI](https://support.zenodo.org/help/en-gb/1-upload-deposit/97-what-is-doi-versioning)
- [GitHub Pages: flujos de publicación](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)
- [Google Académico: criterios de inclusión](https://scholar.google.com/intl/es/scholar/inclusion.html)
