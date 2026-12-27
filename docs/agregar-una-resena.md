# Agregar una reseña

Hay una reseña por tema. Reúne todos los trabajos del tema y responde una sola pregunta de investigación o IAP.

1. Confirmar que los trabajos son de agroecología y producidos por INTA, y que figuran en `_data/trabajos.yml` con ese `tema`. Pueden ser de cualquier fecha.
2. Si el tema es nuevo, copiar `plantillas/tema.md` a `_temas/nombre-del-tema.md` y completarlo.
3. Copiar `plantillas/resena.md` a `_resenas/nombre-del-tema.md`, con el mismo nombre que la ficha del tema. Ese nombre forma la dirección de la página: `/resenas/nombre-del-tema/`.
4. Escribir la pregunta en `title`, su tipo en `enfoque` (`investigacion` o `iap`) y la respuesta breve en `respuesta`.
5. Completar `autores` con quien escribe la reseña y `obras` con los datos de cada trabajo.
6. Escribir el texto ordenado por prácticas o aspectos, no trabajo por trabajo. Cada afirmación lleva su cita con la clave de la obra: `([Apellido, 2000](#apellido-2000))`.
7. Mientras se revisa, dejar `borrador: true`: la página se ve con un aviso y los buscadores no la indexan. Quitar esa línea al publicarla.
8. Guardar en la rama `main`. El sitio se actualiza solo. Si falta un dato, un trabajo del tema o una cita, la pestaña **Actions** indica cuál.

## Trabajos originales y licencias

Los originales de INTA están en `originales/`, con su autoría. La licencia cambia de un trabajo a otro, así que hay que mirarla en la ficha de cada uno en el repositorio de INTA. Dos casos consultados en diciembre de 2026:

- [Experiencias agroecológicas del territorio](https://repositorio.inta.gob.ar/xmlui/handle/20.500.12123/15256): CC BY-NC-SA 2.5, salvo que el ítem indique otra cosa.
- [Biological corridors...](https://repositoriosdigitales.mincyt.gob.ar/vufind/Record/INTADig_f4a4f3260af48a3999415ae5d9f7f5d8), publicado por Wiley: CC BY-NC-SA 4.0.

CC BY-NC-SA permite compartir con atribución, sin uso comercial y con la misma licencia para las adaptaciones. Conviene escribir la reseña con palabras propias, citar entre comillas lo textual y no copiar figuras sin revisar su licencia.

## DOI propio para una reseña

El DOI de Zenodo es **de la reseña**. Los trabajos conservan el suyo, si tienen, y no hay que volver a subirlos.

1. En Zenodo, crear una carga nueva y pulsar **Get a DOI now!** para reservar el DOI antes de publicar.
2. Poner ese DOI en el PDF de la reseña, subirlo y completar los datos. Como autores van los de la reseña.
3. En los trabajos relacionados, agregar el DOI o enlace de cada trabajo con la relación **Reviews** (reseña a).
4. Publicar. Un registro publicado no se puede borrar libremente, así que conviene revisar todo antes.
5. Anotar los DOI en el archivo: en `doi:` el que reúne todas las versiones, y en `versiones:` el de cada una.

Para corregir una reseña ya publicada, usar **New version** en el mismo registro. Se crea un DOI para esa versión y el DOI general no cambia.
