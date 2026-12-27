# Agregar un documento o un apartado

Los documentos que se listan sin una página propia están en dos archivos:

- `_data/trabajos.yml`: artículos, libros, actas, presentaciones y pósters de los siete temas. Cada uno lleva la pregunta que aborda, y se cita en la reseña de su tema.
- `_data/materiales.yml`: boletines, revistas, cartillas y demás materiales de los apartados.

## Agregar un documento

Copiar un bloque existente del archivo que corresponda, pegarlo donde deba aparecer y cambiar los datos. El orden del archivo es el orden en la página.

```yaml
- titulo: 'Boletín Agroecología n.º 1. Caminando hacia la transición agroecológica'
  autoria: Rosa Amanda Vallejos
  anio: '2017'
  apartado: boletines
  grupo: Boletín Agroecología (AER Corrientes)
  archivo: boletin_no_1_agroecologia_del_inta.pdf
```

- `apartado` o `tema`: el nombre del archivo de `_apartados/` o `_temas/`, sin `.md`.
- `grupo`: el subtítulo dentro del apartado.
- `archivo`: el nombre del PDF en la carpeta de origen. Sirve para no repetir documentos y para citarlo en la reseña.
- `original` y `peso`: opcionales. La dirección del archivo dentro de `originales/` y su tamaño, por ejemplo `2,4 MB`. Con ese dato, el título abre el original.
- `ficha`: el nombre de la página del documento, que es también el de su texto en `textos/`. Se obtiene del nombre del archivo, con guiones y sin la extensión.
- `enlace`: opcional. La dirección del documento en el repositorio de INTA. Se usa cuando no hay `original`.
- `unidad`: opcional. La unidad de INTA (EEA, AER, instituto) o la región.
- `identificador`: opcional, para el ISBN, ISSN o DOI.
- `fuente`: opcional. Dónde se publicó por primera vez, por ejemplo la revista o la editorial, y su licencia si la indica.

Mientras falte un dato se escribe `A confirmar`, o el dato seguido de `(a confirmar)`.

El archivo se sube a `originales/`, en la carpeta de su tema o apartado, con nombre en minúsculas y sin tildes ni espacios. GitHub acepta hasta 100 MB por archivo (25 MB desde el navegador) y el sitio completo no puede pasar de 1 GB. No se suben los documentos que editó un tercero ni los que prohíben su reproducción, salvo permiso expreso. Rodrigo Tizón confirmó el 27 de diciembre de 2026 que tiene permiso para los que estaban en esa situación.

Después se extrae su texto, que es lo que leen los buscadores y los sistemas de IA:

```
python3 scripts/extraer_textos.py
```

El programa crea en `textos/` los que falten. Si la lectura salió mal, se puede corregir ese archivo a mano.

## Agregar un apartado

Crear `_apartados/nombre-del-apartado.md` con `title`, `orden` y `descripcion`, y usar ese nombre en `apartado`.
