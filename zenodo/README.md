# Un DOI para cada reseña

Esta carpeta tiene una ficha por reseña, con los datos cargados en Zenodo. **Las siete se publicaron el 27 de diciembre de 2026.**

El DOI es solo para las siete reseñas. Los documentos de INTA conservan su autoría y no se suben a Zenodo.

## Antes de empezar

- Un DOI reservado empieza a funcionar cuando se publica el registro. Mientras tanto, la reseña lleva `doi_reservado: true`; al publicarla se quita esa línea.
- La licencia de las reseñas es CC BY 4.0. No alcanza a los documentos originales.
- El título termina con el rango de años de los trabajos reseñados, del más viejo al más nuevo.
- No activar la conexión automática entre GitHub y Zenodo: archivaría todo el repositorio, con los originales.

## Pasos para una reseña nueva

1. Entrar a [Zenodo](https://zenodo.org/me/uploads) y abrir el borrador de la reseña. No borrarlo: si se borra, el DOI reservado se pierde.
2. Comprobar que el título y los años coincidan con la ficha y con la reseña aprobada.
3. Crear el PDF, que ya lleva el DOI anotado en `doi:`.
4. Subir el PDF, poner la fecha del día en **Publication date** y revisar los demás campos con la ficha de esta carpeta.
5. Revisar con **Preview** y publicar. Los archivos se pueden corregir durante los 45 días siguientes. Para un cambio de contenido conviene usar **New version**, que deja un DOI por versión.
6. Anotar en la reseña el DOI general en `doi:`, y el de cada versión en `versiones:`. Zenodo muestra los dos una vez publicada.

El DOI general lleva siempre a la última versión. El de cada versión lleva a ese texto exacto.
