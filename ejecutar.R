# EVyTH 2022 · Ejecución de los notebooks de R sin Python ni Jupyter
# Rscript ejecutar.R        ejecuta del 04 al 13 en orden.
# Rscript ejecutar.R 09     ejecuta solo el 09 si ya existen sus insumos.

if (!file.exists("dependencias.R")) {
  stop("Abrí la terminal en la carpeta raíz del proyecto.", call. = FALSE)
}
source("dependencias.R", encoding = "UTF-8")

argumentos <- commandArgs(trailingOnly = TRUE)
numeros <- sprintf("%02d", 4:13)
if (length(argumentos)) {
  if (!all(argumentos %in% numeros)) {
    stop("Indicá números de notebook entre 04 y 13.", call. = FALSE)
  }
  numeros <- numeros[numeros %in% argumentos]
}

# Cada notebook se ejecuta en una sesión independiente. Se leen únicamente
# sus celdas de código, en el orden original, sin modificar el archivo ipynb.
ejecutar_notebook <- function(numero, biblioteca) {
  archivo <- list.files(pattern = paste0("^", numero, "_.*_R[.]ipynb$"))
  if (length(archivo) != 1L) {
    stop("Se esperaba un único notebook de R con el número ", numero, ".", call. = FALSE)
  }
  message("\nEjecutando ", archivo)
  nb <- jsonlite::fromJSON(archivo, simplifyVector = FALSE)
  celdas <- Filter(function(x) identical(x$cell_type, "code"), nb$cells)
  stopifnot(nb$metadata$kernelspec$name == "ir", length(celdas) > 0L)
  codigo <- vapply(celdas, function(x) paste0(unlist(x$source), collapse = ""), character(1))

  # Los notebooks guardan sus gráficos en resultados/. Se evita generar
  # un archivo Rplots.pdf adicional al mostrar gráficos en la terminal.
  temporal <- tempfile(fileext = ".R")
  on.exit(unlink(temporal), add = TRUE)
  inicio <- c(
    sprintf(".libPaths(c(%s, .Library), include.site = FALSE)",
            encodeString(biblioteca, quote = '"')),
    "grDevices::pdf(NULL)"
  )
  writeLines(enc2utf8(c(inicio, codigo)), temporal, useBytes = TRUE)
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  estado <- system2(rscript, c("--vanilla", "--encoding=UTF-8", shQuote(temporal)))
  if (estado != 0L) {
    stop("La ejecución se detuvo en el notebook ", numero, ". Revisá el error anterior.",
         call. = FALSE)
  }
}

biblioteca <- preparar_dependencias(jupyter = FALSE)
for (numero in numeros) ejecutar_notebook(numero, biblioteca)
message("\nEjecución finalizada. Las tablas y los gráficos se guardaron en resultados/.")
