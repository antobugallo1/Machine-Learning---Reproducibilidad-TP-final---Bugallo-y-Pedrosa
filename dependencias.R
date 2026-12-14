# EVyTH 2022 · R 4.6.2 · Notebooks 04 a 13
# Para Jupyter, usar Rscript dependencias.R con el entorno de Python activo.
# Para trabajar solo con R, ejecutar Rscript ejecutar.R desde la raíz.

preparar_dependencias <- function(jupyter = TRUE) {
  # Los notebooks 10 a 13 comprueban la versión de XGBoost del modelo.
  versiones <- c(
    arrow    = "26.0.1.1",
    ggplot2  = "4.0.5",
    glmnet   = "5.2",
    caret    = "7.1-0",
    digest   = "0.6.39",
    ranger   = "0.18.0",
    xgboost  = "3.2.1.1"
  )
  if (jupyter) {
    versiones["IRkernel"] <- "1.3.2"
  } else {
    # ejecutar.R lee las celdas de los notebooks directamente desde R.
    versiones["jsonlite"] <- "2.0.0"
  }

  if (jupyter && !nzchar(Sys.which("jupyter"))) {
    stop("Activá el entorno de Python e instalá requirements.txt antes de continuar.",
         call. = FALSE)
  }

  # Cada entorno tiene su propia biblioteca de R. Los paquetes de base,
  # incluidos grid y tools, se obtienen de la instalación de R.
  entorno <- Sys.getenv("VIRTUAL_ENV", unset = Sys.getenv("CONDA_PREFIX"))
  activo <- nzchar(entorno)
  if (!activo) entorno <- tools::R_user_dir("evyth2022", "data")
  serie <- paste(R.version$major, sub("[.].*", "", R.version$minor), sep = ".")
  if (serie != "4.6") message("La versión de referencia del proyecto es R 4.6.2.")
  lib <- file.path(entorno, "evyth-R", serie)
  dir.create(lib, recursive = TRUE, showWarnings = FALSE)
  lib <- normalizePath(lib, winslash = "/", mustWork = TRUE)
  .libPaths(c(lib, .Library), include.site = FALSE)

  # La fecha fija mantiene las versiones del análisis entre instalaciones.
  repo <- Sys.getenv("EVYTH_CRAN", "https://packagemanager.posit.co/cran/2026-12-08")
  options(timeout = max(600, getOption("timeout")))
  pendientes <- function() {
    correctas <- vapply(names(versiones), function(p) {
      tryCatch(packageVersion(p) == package_version(versiones[[p]]),
               error = function(e) FALSE)
    }, logical(1))
    names(versiones)[!correctas]
  }

  faltan <- pendientes()
  # En macOS, CRAN ofrece los binarios de IRkernel y su conexión con Jupyter.
  mac <- startsWith(.Platform$pkgType, "mac.binary")
  instalar_kernel <- mac && "IRkernel" %in% faltan
  if (instalar_kernel) faltan <- setdiff(faltan, "IRkernel")
  if (length(faltan)) {
    install.packages(faltan, lib = lib, repos = repo, dependencies = NA)
  }
  if (instalar_kernel) {
    install.packages(c("pbdZMQ", "IRkernel"), lib = lib, type = "binary",
                     repos = "https://cloud.r-project.org", dependencies = NA)
  }

  faltan <- pendientes()
  if (length(faltan)) {
    detalle <- paste(faltan, versiones[faltan], collapse = ", ")
    stop("Revisá la instalación de los siguientes paquetes de R. Faltan ",
         detalle, ".", call. = FALSE)
  }
  for (p in names(versiones)) loadNamespace(p)

  if (!jupyter) {
    message("Paquetes de R verificados.")
    return(invisible(lib))
  }

  # El kernel abre siempre la biblioteca verificada, incluso al reiniciar Jupyter.
  perfil <- file.path(lib, "perfil.R")
  writeLines(sprintf(".libPaths(c(%s, .Library), include.site = FALSE)",
                     encodeString(lib, quote = '"')), perfil)
  nombre <- if (activo) "ir" else "ir-evyth"
  estado <- IRkernel::installspec(
    name = nombre, displayname = "R (EVyTH 2022)", rprofile = perfil,
    sys_prefix = if (activo) TRUE else NULL, user = !activo
  )
  if (estado != 0L) stop("No se pudo registrar el kernel de R.", call. = FALSE)
  message("Paquetes verificados. Kernel disponible en Jupyter como R (EVyTH 2022).")
  invisible(lib)
}

# Rscript dependencias.R configura Jupyter. ejecutar.R usa la misma función
# con jupyter = FALSE para trabajar solo con R.
if (sys.nframe() == 0L) preparar_dependencias()
