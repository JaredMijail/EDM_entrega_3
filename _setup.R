# ============================================================================
# EDM_entrega_3 — configuración común
# Librerías, formato numérico en español y utilidades para el ACM.
# ============================================================================

# Verificación temprana: si falta un paquete, se muestra una instrucción útil
# en lugar del error críptico de loadNamespace().

paquetes_requeridos <- c(
  "tidyverse", "here", "knitr", "FactoMineR", "factoextra",
  "FactoClass", "ggrepel", "ggplot2", "dplyr", "purrr", "ade4", "tidyr"
)
paquetes_faltantes <- paquetes_requeridos[
  !vapply(paquetes_requeridos, requireNamespace, logical(1), quietly = TRUE)
]

if (length(paquetes_faltantes) > 0) {
  stop(
    "Faltan paquetes de R: ", paste(paquetes_faltantes, collapse = ", "), ".\n",
    "Instálalos desde la consola de R o RStudio (no desde cmd.exe):\n",
    "  install.packages(c(",
    paste0('"', paquetes_faltantes, '"', collapse = ", "), "))",
    call. = FALSE
  )
}

suppressPackageStartupMessages({
  library(tidyverse)
  library(here)
  library(knitr)
  library(FactoMineR)
  library(factoextra)
  library(ggrepel)
  library(ggplot2)
  library(dplyr)
  library(purrr)
  library(ade4)
  library(tidyr)
})

options(OutDec = ",")
knitr::opts_chunk$set(
  comment = "",
  fig.width = 8,
  fig.height = 5,
  dpi = 130,
  out.width = "100%"
)

# ---------------------------------------------------------------------------
# Formato numérico
# ---------------------------------------------------------------------------
fmt <- function(x, d = 2) {
  x <- as.numeric(x)
  ifelse(
    is.na(x), "—",
    formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ",")
  )
}

ent <- function(x) {
  x <- as.numeric(x)
  ifelse(
    is.na(x), "—",
    format(as.integer(round(x)), big.mark = ".", decimal.mark = ",", trim = TRUE)
  )
}

pct <- function(x, d = 1) {
  ifelse(is.na(x), "—", paste0(fmt(x, d), " %"))
}

pval <- function(p) {
  ifelse(
    is.na(p), "—",
    ifelse(p < 0.001, "p < 0,001", paste0("p = ", fmt(p, 3)))
  )
}

# ---------------------------------------------------------------------------
# Tema gráfico
# ---------------------------------------------------------------------------
tema_u <- function(base_size = 11.5) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background   = element_rect(fill = "white", colour = NA),
      panel.background  = element_rect(fill = "white", colour = NA),
      plot.title        = element_text(colour = "#1a3a5c", face = "bold",
                                       size = base_size + 1),
      plot.title.position = "plot",
      plot.subtitle     = element_text(colour = "#4b5563", size = base_size - 1),
      axis.title        = element_text(colour = "#4b5563", size = base_size - 1),
      panel.grid.minor  = element_blank(),
      legend.position   = "bottom"
    )
}

# ---------------------------------------------------------------------------
# Agrupación de categorías poco frecuentes
# ---------------------------------------------------------------------------
# Agrupa en `etiqueta` las categorías con frecuencia relativa menor que
# `prop_min`. Conserva el orden de frecuencia descendente.
agrupar_raras <- function(x, prop_min = 0.01, etiqueta = "Otras") {
  f <- factor(x)
  tb <- table(f)
  n <- sum(tb)
  raras <- names(tb)[tb < prop_min * n]

  if (length(raras) == 0) return(f)

  keep <- names(sort(tb[!names(tb) %in% raras], decreasing = TRUE))
  nuevo <- as.character(f)
  nuevo[nuevo %in% raras] <- etiqueta
  factor(nuevo, levels = c(keep, etiqueta))
}

# ---------------------------------------------------------------------------
# Tabla de frecuencias para variables cualitativas
# ---------------------------------------------------------------------------
tabla_frecuencias <- function(x, etiqueta = "Categoría", n_top = 12) {
  f <- factor(x)
  tb <- sort(table(f), decreasing = TRUE)
  n <- length(tb)
  tot <- sum(tb)

  if (n > n_top) {
    d <- tibble::tibble(
      Categoría = c(names(tb)[seq_len(n_top)],
                    sprintf("Otras (%d categorías)", n - n_top)),
      n = c(as.integer(tb[seq_len(n_top)]),
            tot - sum(tb[seq_len(n_top)]))
    )
  } else {
    d <- tibble::tibble(
      Categoría = names(tb),
      n = as.integer(tb)
    )
  }

  d |>
    dplyr::mutate(
      `Frecuencia relativa` = 100 * n / sum(n),
      `Frecuencia acumulada` = cumsum(`Frecuencia relativa`),
      n = ent(n),
      `Frecuencia relativa` = pct(`Frecuencia relativa`),
      `Frecuencia acumulada` = pct(`Frecuencia acumulada`)
    ) |>
    knitr::kable(
      col.names = c(etiqueta, "Frecuencia absoluta",
                    "Frecuencia relativa", "Frecuencia acumulada"),
      align = c("l", "r", "r", "r")
    )
}
