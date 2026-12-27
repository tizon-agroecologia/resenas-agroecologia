#!/usr/bin/env python3
"""Extrae el texto de los documentos de originales/ y lo guarda en textos/.

Las direcciones de correo se reemplazan por [correo]; siguen en el original.

Uso: python3 scripts/extraer_textos.py [archivo ...]
Sin archivos, extrae solo los que faltan. Necesita poppler-utils, pandoc,
LibreOffice y Tesseract con el idioma español (tesseract-ocr-spa).
"""
import os
import re
import subprocess
import sys
import tempfile
import unicodedata
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
MINIMO = 200  # con menos letras que estas, la página también se lee con OCR
CORREO = re.compile(r"[\w.+-]+\s?@\s?[\w-]+(?:\.[\w-]+)+")
os.environ["OMP_THREAD_LIMIT"] = "1"


def ficha(nombre):
    """Nombre corto de la página del documento, a partir del archivo."""
    base = re.sub(r"\.(pdf|docx|pptx)$", "", nombre, flags=re.I)
    base = unicodedata.normalize("NFKD", base).encode("ascii", "ignore").decode().lower()
    base = re.sub(r"[^a-z0-9]+", "-", base)
    return re.sub(r"^(script-tmp-)+", "", base).strip("-")


def correr(*orden, entrada=None):
    return subprocess.run(orden, input=entrada, capture_output=True, check=True).stdout


def texto_pdf(pdf, *opciones):
    paginas = correr("pdftotext", "-enc", "UTF-8", *opciones, str(pdf), "-").decode("utf-8", "replace").split("\f")
    return paginas[:-1] or paginas


def ocr(pdf, numero):
    # Con la variable OCR_CACHE se guardan las lecturas para no repetirlas.
    cache = os.environ.get("OCR_CACHE")
    guardado = Path(cache, f"{pdf.name}.{numero}.txt") if cache else None
    if guardado and guardado.exists():
        return guardado.read_text(errors="replace")
    imagen = correr("pdftoppm", "-r", "170", "-scale-to", "2300", "-gray", "-f", str(numero), "-l", str(numero), str(pdf))
    leido = correr("tesseract", "-", "-", "-l", "spa", entrada=imagen).decode("utf-8", "replace")
    if guardado:
        guardado.write_text(leido)
    return leido


def limpiar(texto):
    texto = CORREO.sub("[correo]", unicodedata.normalize("NFC", texto))
    texto = re.sub(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f\u00ad\u200b\ufeff\ufffd\ue000-\uf8ff]", "", texto)
    return texto.replace("\u00a0", " ")


def parrafos(texto):
    """Une los renglones de cada párrafo y las palabras cortadas con guion."""
    salida = []
    for bloque in re.split(r"\n\s*\n", limpiar(texto)):
        lineas = [re.sub(r"\s+", " ", l).strip() for l in bloque.splitlines() if l.strip()]
        largos = sorted(map(len, lineas))
        ancho = largos[len(largos) * 3 // 4] if largos else 0
        actual = ""
        for linea in lineas:
            titulo = linea.isupper() and len(linea) > 5
            if titulo and actual and not actual.isupper():
                salida.append(actual)
                actual = ""
            elif actual.isupper() and len(actual) > 5 and not titulo:
                salida.append(actual)
                actual = ""
            if re.search(r"[a-záéíóúñü]-$", actual) and re.match(r"[a-záéíóúñü]", linea):
                actual = actual[:-1] + linea
            else:
                actual = f"{actual} {linea}".strip()
            # Un renglón corto que termina en punto cierra el párrafo.
            if re.search(r"[.:?!]$", linea) and len(linea) < 0.85 * ancho:
                salida.append(actual)
                actual = ""
        if actual:
            salida.append(actual)
    return "\n\n".join(salida)


def es_tabla(texto):
    lineas = [l.strip() for l in texto.splitlines() if l.strip()]
    if len(lineas) < 25:
        return False
    cortas = sum(len(l) <= 14 for l in lineas) / len(lineas)
    letras = sum(len(l) for l in lineas if len(l) > 45) / sum(len(l) for l in lineas)
    return cortas > 0.55 and letras < 0.35


def letras(texto):
    return len(re.sub(r"[\W\d_]", "", texto))


def pagina(pdf, numero, texto, con_formato):
    if letras(texto) < MINIMO:
        leido = parrafos(ocr(pdf, numero))
        # Las fotos sin texto dan letras sueltas: se descartan.
        palabras = re.findall(r"[A-Za-zÁÉÍÓÚÑáéíóúñü]{4,}", leido)
        legible = len(palabras) >= 5 and sum(map(len, palabras)) >= 0.45 * len(re.sub(r"\s", "", leido))
        if legible and letras(leido) > 1.5 * letras(texto):
            return "*Texto leído de la imagen con OCR; puede tener errores.*\n\n" + leido
        return parrafos(texto)
    if es_tabla(texto):
        tabla = "\n".join(l.rstrip() for l in limpiar(con_formato).splitlines())
        tabla = re.sub(r"\n{3,}", "\n\n", tabla).strip("\n").replace("```", "'''")
        return f"```text\n{tabla}\n```"
    return parrafos(texto)


def extraer(ruta):
    with tempfile.TemporaryDirectory() as carpeta:
        if ruta.suffix == ".docx":
            cuerpo = limpiar(correr("pandoc", str(ruta), "-t", "plain", "--wrap=none").decode()).strip()
        else:
            pdf = ruta
            if ruta.suffix == ".pptx":
                correr("soffice", "--headless", "--convert-to", "pdf", "--outdir", carpeta, str(ruta))
                pdf = Path(carpeta, ruta.stem + ".pdf")
            simple, formato = texto_pdf(pdf), texto_pdf(pdf, "-layout")
            partes = []
            for i, texto in enumerate(simple, 1):
                contenido = pagina(pdf, i, texto, formato[i - 1] if i <= len(formato) else texto)
                if contenido:
                    partes.append(f"## Página {i}\n\n{contenido}")
            cuerpo = "\n\n".join(partes)
    destino = RAIZ / "textos" / f"{ficha(ruta.name)}.md"
    destino.write_text(cuerpo + "\n", encoding="utf-8")
    return destino.name, len(cuerpo)


def main():
    (RAIZ / "textos").mkdir(exist_ok=True)
    if sys.argv[1:]:
        rutas = [Path(a).resolve() for a in sys.argv[1:]]
    else:
        rutas = [r for r in sorted((RAIZ / "originales").glob("*/*"))
                 if r.suffix in (".pdf", ".docx", ".pptx") and not (RAIZ / "textos" / f"{ficha(r.name)}.md").exists()]
    with ThreadPoolExecutor(os.cpu_count()) as grupo:
        for nombre, largo in grupo.map(extraer, rutas):
            if largo < 300:
                print(f"Poco texto ({largo}): {nombre}")
    print(f"Documentos extraídos: {len(rutas)}")


if __name__ == "__main__":
    main()
