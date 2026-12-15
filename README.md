# EDM_entrega_3

Tercera entrega de Estadística Descriptiva Multivariada: construcción de un
Análisis de Correspondencias Múltiples (ACM) y de un Análisis Factorial Múltiple
(AFM) sobre la base enriquecida de PetFinder.my.

## Archivos

- `index.qmd`: redirige a `acm.qmd`.
- `acm.qmd`: sección **Construcción de ACM**.
- `afm.qmd`: sección **AFM** por bloques temáticos.
- `agrupamiento_afm.qmd`: sección **Segmentación AFM** con Ward y K-means.
- `_setup.R`: librerías, funciones de formato y tema gráfico.
- `instalar_paquetes.R`: instala las dependencias de R del proyecto.
- `data/petfinder_enriquecido_final.csv`: datos de trabajo.
- `data/acm_resultados.rds`: resultados guardados por `acm.qmd`.
- `data/afm_resultados.rds`: resultados guardados por `afm.qmd`.
- `data/agrupamiento_afm_resultados.rds`: resultados guardados por `agrupamiento_afm.qmd`.
- `_quarto.yml` y `styles.css`: configuración y estilo del sitio.

## Paquetes

Los paquetes de R se instalan **desde la consola de R o RStudio**, no desde
`cmd.exe` ni PowerShell (`install.packages` es una función de R, no un comando
del sistema).

Opción recomendada, con el script incluido:

```r
source("instalar_paquetes.R")
```

O directamente:

```r
install.packages(c(
  "tidyverse", "here", "knitr", "rmarkdown",
  "FactoMineR", "factoextra", "FactoClass", "ggrepel"
))
```

## Render

Desde la carpeta del proyecto, en una terminal (cmd, PowerShell o la terminal
de RStudio):

```bash
quarto render
```

Para previsualizar mientras se edita:

```bash
quarto preview
```

El resultado queda en `_site/`.
