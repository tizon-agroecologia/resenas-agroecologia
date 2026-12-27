# Un DOI para cada reseña

Esta carpeta tiene una ficha por reseña, con los datos para copiar en Zenodo. **Los siete borradores están guardados en Zenodo, cada uno con su DOI reservado. Falta subir los PDF y no se publicó nada.**

El DOI es solo para las siete reseñas. Los documentos de INTA conservan su autoría y no se suben a Zenodo.

## Antes de empezar

- Los DOI ya están reservados y anotados en cada ficha. Empiezan a funcionar cuando se publica el registro. Para **publicar**, primero hay que aprobar la reseña. Después de publicarla, quitar `doi_reservado: true` de la reseña.
- La licencia de las reseñas es CC BY 4.0. No alcanza a los documentos originales.
- El título termina con el rango de años de los trabajos reseñados, del más viejo al más nuevo.
- No activar la conexión automática entre GitHub y Zenodo: archivaría todo el repositorio, con los originales.

## Pasos para cada reseña

1. Entrar a [Zenodo](https://zenodo.org/me/uploads) y abrir el borrador de la reseña. No borrarlo: si se borra, el DOI reservado se pierde.
2. Comprobar que el título y los años coincidan con la ficha y con la reseña aprobada.
3. Crear el PDF, que ya lleva el DOI anotado en `doi:`.
4. Subir el PDF, poner la fecha del día en **Publication date** y revisar los demás campos con la ficha de esta carpeta.
5. Revisar con **Preview** y publicar. Los archivos se pueden corregir durante los 45 días siguientes. Para un cambio de contenido conviene usar **New version**, que deja un DOI por versión.
6. Anotar en la reseña el DOI general en `doi:`, y el de cada versión en `versiones:`. Zenodo muestra los dos una vez publicada.

El DOI general lleva siempre a la última versión. El de cada versión lleva a ese texto exacto.
