# ============================================================================
# Instalación de los paquetes de R que necesita el proyecto
# ============================================================================
#
# Ejecutar desde R o RStudio (NO desde cmd.exe / PowerShell):
#
#   source("instalar_paquetes.R")
#
# o, desde la terminal:
#
#   "C:\Program Files\R\R-4.6.2\bin\Rscript.exe" instalar_paquetes.R
# ============================================================================

paquetes <- c(
  "tidyverse", "here", "knitr", "rmarkdown",
  "FactoMineR", "factoextra", "FactoClass", "ggrepel"
)

instalados <- rownames(installed.packages())
faltantes <- setdiff(paquetes, instalados)

if (length(faltantes) == 0) {
  message("Todos los paquetes requeridos ya están instalados.")
} else {
  message("Instalando: ", paste(faltantes, collapse = ", "))
  install.packages(
    faltantes,
    repos = "https://cloud.r-project.org",
    Ncpus = max(1L, parallel::detectCores() - 1L)
  )
}

# Comprobación final
aun_faltan <- setdiff(paquetes, rownames(installed.packages()))
if (length(aun_faltan) > 0) {
  stop("No se pudieron instalar: ", paste(aun_faltan, collapse = ", "))
}
message("Listo. Ya puedes ejecutar: quarto preview")
