# EDM_entrega_3

Tercera entrega de Estadística Descriptiva Multivariada: construcción de un
Análisis de Correspondencias Múltiples (ACM) sobre la base enriquecida de
PetFinder.my.

## Archivos

- `index.qmd`: redirige a `acm.qmd`.
- `acm.qmd`: sección **Construcción de ACM**.
- `_setup.R`: librerías, funciones de formato y tema gráfico.
- `data/petfinder_enriquecido_final.csv`: datos de trabajo.
- `_quarto.yml` y `styles.css`: configuración y estilo del sitio.

## Paquetes

```r
install.packages(c(
  "tidyverse", "here", "knitr", "FactoMineR", "factoextra", "ggrepel"
))
```

## Render

Desde la carpeta del proyecto:

```bash
quarto render
```

El resultado queda en `_site/`.
