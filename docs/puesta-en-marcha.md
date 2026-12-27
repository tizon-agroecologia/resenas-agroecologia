# Puesta en marcha

## 1. Sitio público

1. Crear el repositorio, por ejemplo `resenas-agroecologia`. Puede empezar como privado para revisarlo.
2. Cuando esté listo, pasarlo a **público** en **Settings > General > Danger Zone > Change visibility**. Zenodo solo accede a repositorios públicos, y GitHub Pages gratuito también lo requiere.
3. En **Settings > Pages > Build and deployment**, elegir **GitHub Actions** como origen.
4. En la pestaña **Actions**, abrir **Publicar el sitio** y pulsar **Run workflow**. Al terminar aparece la dirección. Desde entonces, cada cambio en `main` se publica solo.

Mientras el repositorio sea privado, el flujo revisa y construye el sitio, pero no lo publica.

Si el repositorio se llama `usuario.github.io`, el sitio queda en la raíz del dominio. Con otro nombre queda en `usuario.github.io/nombre/`, y los buscadores no leen `robots.txt` desde una subcarpeta. No impide la indexación, pero en ese caso conviene enviar `sitemap.xml` desde Google Search Console.

## 2. Archivo de la colección en Zenodo

La conexión automática archiva **el repositorio completo** en cada versión y le asigna un DOI a ese conjunto, no a cada reseña. Para dar un DOI a una reseña, ver [Agregar una reseña](agregar-una-resena.md).

1. Elegir la licencia de las reseñas y agregar el archivo `LICENSE`.
2. Copiar `plantillas/zenodo.json` a la raíz con el nombre `.zenodo.json` y `plantillas/CITATION.cff` a la raíz, y reemplazar todo lo que está en mayúsculas. Zenodo usa `.zenodo.json` e ignora el otro; GitHub usa `CITATION.cff` para mostrar la cita. Sin `.zenodo.json`, Zenodo registra la colección como software.
3. Entrar a Zenodo con la cuenta de GitHub, abrir **GitHub** en el menú del perfil, pulsar **Sync now** y activar el repositorio.
4. Recién después, crear una versión (**Release**) en GitHub. Las anteriores a la activación no se archivan.
5. Copiar el DOI general en `doi_coleccion`, dentro de `_config.yml`.

## 3. Antes de anunciar el sitio

- Completar título, descripción y responsable en `_config.yml`, y la presentación en `acerca.md`.
- Revisar los borradores y quitar `borrador: true` de los que se publiquen.

## Documentación consultada (diciembre de 2026)

- [Zenodo: activar un repositorio](https://help.zenodo.org/docs/github/enable-repository)
- [Zenodo: archivo .zenodo.json](https://help.zenodo.org/docs/github/describe-software/zenodo-json)
- [Zenodo: reservar un DOI](https://help.zenodo.org/docs/deposit/describe-records/reserve-doi)
- [Zenodo: versiones y DOI](https://support.zenodo.org/help/en-gb/1-upload-deposit/97-what-is-doi-versioning)
- [GitHub: citar contenido con Zenodo](https://docs.github.com/en/repositories/archiving-a-github-repository/referencing-and-citing-content)
- [GitHub Pages: flujos de publicación](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)
- [Google Académico: criterios de inclusión](https://scholar.google.com/intl/es/scholar/inclusion.html)
