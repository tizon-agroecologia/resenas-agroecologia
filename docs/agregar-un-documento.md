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
- `archivo`: el nombre del PDF en la carpeta de origen. Sirve para no repetir documentos y no se muestra en el sitio.
- `enlace`: opcional. La dirección del documento en el repositorio de INTA. Con ese dato, el título pasa a ser un enlace.
- `unidad`: opcional. La unidad de INTA (EEA, AER, instituto) o la región.
- `identificador`: opcional, para el ISBN, ISSN o DOI.

Mientras falte un dato se escribe `A confirmar`, o el dato seguido de `(a confirmar)`.

Los PDF no se suben al repositorio: la licencia cambia de un documento a otro.

## Agregar un apartado

Crear `_apartados/nombre-del-apartado.md` con `title`, `orden` y `descripcion`, y usar ese nombre en `apartado`.
