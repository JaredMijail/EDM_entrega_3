---
title: "EACS: Análisis de correspondencias múltiples"
subtitle: "Construcción del ACM sobre el conjunto PetFinder enriquecido"
---



Este documento construye un **Análisis de Correspondencias Múltiples (ACM)** sobre los 14.993 anuncios de la base enriquecida de PetFinder.my. El objetivo es describir la estructura conjunta de las variables del anuncio, del animal y del enriquecimiento textual y visual, sin usar una variable respuesta para construir los ejes.

# Construcción de ACM

## 1. Metodología

### 1.1 Unidad de análisis y alcance

La unidad de observación es el **anuncio** (`PetID`); no el animal ni el rescatista. Cada anuncio tiene un identificador único y reúne características del animal, condiciones de salud, datos de la publicación, texto descriptivo y anotaciones de imagen.

El ACM es una técnica descriptiva. No prueba hipótesis ni estima efectos causales: descompone la inercia de una tabla de indicadores y representa las asociaciones entre categorías en un espacio de pocas dimensiones.

### 1.2 Papel de las variables

- **Variables activas:** construyen los ejes. Cada una recibe el mismo peso, con independencia de su número de categorías.
- **Variables suplementarias:** se proyectan sobre los ejes ya construidos. No modifican la solución y sirven para interpretarla o contrastarla.
- **Variables excluidas como categorías brutas:** identificadores, texto libre o variables de altísima cardinalidad que se reemplazan por derivadas interpretables.

Con $p$ variables activas y $J$ categorías activas, la inercia total del ACM es $(J-p)/p$ y la inercia media por eje es $1/p$. Esa media es la referencia del criterio de Benzécri.

### 1.3 Reglas de tratamiento

1. **Categorías raras:** toda categoría sustantiva con frecuencia relativa menor al 5 % se agrupa en `Otras` (nominales) o se fusiona con la categoría adyacente (ordinales). Si la fusión vuelve constante una variable binaria, la variable se excluye del ACM.
2. **Faltantes estructurales:** no se eliminan filas. Los anuncios sin foto se codifican como `Sin foto`; los anuncios sin puntaje de sentimiento, como `Sin dato`.
3. **Cuantitativas:** se discretizan con cortes sustantivos y empíricos, porque el ACM exige variables cualitativas.
4. **Redundancia:** las variables casi deterministas de otras se dejan como suplementarias para no duplicar el peso de una misma dimensión.
5. **Verificación:** ninguna categoría activa sustantiva debe quedar con frecuencia inferior al 5 %; los códigos de faltante estructural se conservan por diseño.

## 2. Auditoría y preparación de los datos


::: {.cell}
::: {.cell-output-display}


Table: Variables con datos faltantes

|Variable            | Faltantes| % del total|
|:-------------------|---------:|-----------:|
|total_labels        |       341|      2,27 %|
|total_faces         |       341|      2,27 %|
|total_colors        |       341|      2,27 %|
|sentiment_score     |       551|      3,68 %|
|sentiment_magnitude |       551|      3,68 %|


:::
:::


Los faltantes son **informativos, no aleatorios**:

- 341 anuncios no tienen fotografía (`PhotoAmt = 0`); por eso faltan `total_labels`, `total_faces` y `total_colors`.
- 551 anuncios no tienen puntaje de sentimiento; 539 de ellos tienen texto y 12 tienen el relato vacío o marcado como `nan`.
- Solo 9 anuncios acumulan ambos tipos de faltante.

En total, 883 anuncios (5,9 %) tienen algún faltante. Como el ACM admite categorías, se conservan los 14.993 anuncios y se codifican dos categorías explícitas: `Sin foto` y `Sin dato`. No se imputa porque el faltante describe una condición del anuncio, no un valor desconocido que deba reemplazarse.

### 2.1 Agrupación de categorías poco frecuentes

La regla del 5 % equivale a unas 750 observaciones. Se aplica a todas las variables activas:

- `Breed1`: 176 categorías; solo tres razas superan el 5 % y el resto pasa a `Otras razas` (4 categorías).
- `State`: 14 categorías; se conservan tres estados y el resto pasa a `Otros estados` (4 categorías).
- `Color1`: Amarillo, Gris y Blanco no alcanzan el 5 %; se agrupan en `Otros colores` (5 categorías).
- `Color2`: Dorado (4,74 %) se fusiona con Amarillo (5,80 %) en `Amarillo o dorado` (6 categorías).
- `Color3`: Dorado, Amarillo, Crema y Gris se agrupan en `Otros colores` (3 categorías).
- `MaturitySize`: `XLarge` tiene 33 casos (0,22 %); se fusiona con `Large`.
- `Age`: `>60` (2,61 %) se fusiona con `25–60` en `>25`.
- `Quantity`: `5+` (4,996 %) se fusiona con `3–4` en `3+`.
- `Fee`: `51–150` y `>150` se fusionan en `>50`.
- `sentiment_score`: `Negativo` (4,78 %) se fusiona con `Neutro` en `Negativo o neutro`.
- `Health` y `VideoAmt` se excluyen porque su categoría minoritaria (Lesión 3,43 %; Con video 3,83 %) no alcanza el 5 % y, al fusionarla, la variable quedaría constante. `total_faces` se excluye porque agrupar `Con rostros` con `Sin rostros` la reduce a la presencia de foto y duplica `PhotoAmt`.

Las variables ordinales no se agrupan con `Otras`; sus categorías raras se fusionan con la categoría adyacente para no romper el orden. Los códigos `Sin foto` y `Sin dato` se conservan porque describen faltantes estructurales, no categorías raras.

## 3. Variables activas

Se usan **22 variables activas**. La tabla siguiente resume la transformación aplicada.

| Variable original | Variable activa y categorías |
|---|---|
| `Type` | Especie: Perro / Gato |
| `Name` | Nombre: Con nombre / Sin nombre |
| `Breed1` | Raza principal: 3 códigos más frecuentes + `Otras razas` |
| `Breed2` | Segunda raza: Sin segunda raza / Con segunda raza |
| `Gender` | Macho / Hembra / Mixto |
| `Color1` | Color principal: Negro, Marrón, Dorado, Crema, `Otros colores` |
| `Color2` | Segundo color: Sin segundo color, Blanco, Marrón, Crema, Gris, `Amarillo o dorado` |
| `Color3` | Tercer color: Sin tercer color, Blanco, `Otros colores` |
| `MaturitySize` | Pequeño / Mediano / Grande o extra grande |
| `FurLength` | Corto / Mediano / Largo |
| `Vaccinated` | Sí / No / No está seguro |
| `Dewormed` | Sí / No / No está seguro |
| `Sterilized` | Sí / No / No está seguro |
| `State` | 3 estados principales + `Otros estados` |
| `RescuerID` | Volumen del rescatista: 1, 2–5, 6–20, 21–50, >50 anuncios |
| `Age` | 0–2, 3–6, 7–12, 13–24, >25 meses |
| `Quantity` | 1, 2, 3+ |
| `Fee` | Gratis, 1–50, >50 MYR |
| `PhotoAmt` | 0, 1, 2, 3, 4–5, 6+ |
| `sentiment_score` | Negativo o neutro, Bajo (0,1–0,3), Medio (0,4–0,6), Alto (0,7–1), Sin dato |
| `sentiment_magnitude` | Baja (0–0,9), Media (1,0–2,4), Alta (2,5–4,9), Muy alta (≥5), Sin dato |
| `desc_char_len` | ≤49, 50–117, 118–238, 239–431, >431 caracteres |

### 3.1 Justificación de la discretización de cuantitativas

| Variable | Evidencia empírica | Transformación | Justificación |
|---|---|---|---|
| `Age` | Media 10,45; mediana 3; máximo 255; 106 valores distintos | 0–2, 3–6, 7–12, 13–24, >25 meses | Sesgo fuerte a la derecha; los cortes representan etapas biológicas y evitan 106 niveles |
| `Quantity` | 77,1 % en 1; máximo 20; 19 valores | 1, 2, 3+ | La masa está en un solo animal; `3–4` y `5+` se agrupan para superar el 5 % |
| `Fee` | 84,5 % en 0; máximo 3.000 MYR | Gratis, 1–50, >50 | Distribución cero-inflada; los cortes son interpretables en ringgit |
| `PhotoAmt` | 2,3 % en 0; mediana 3; máximo 30 | 0, 1, 2, 3, 4–5, 6+ | Cola derecha y cero estructural (anuncio sin foto) |
| `sentiment_score` | Rango [−1, 1]; 20 valores; 3,7 % sin dato | Negativo o neutro, Bajo, Medio, Alto, Sin dato | Polaridad interpretable; conserva el faltante estructural |
| `sentiment_magnitude` | Mediana 1,6; Q3 2,8; máximo 32 | Baja, Media, Alta, Muy alta, Sin dato | Intensidad emocional con cola derecha |
| `total_labels` | 1–299; 255 valores; 2,3 % sin foto | 1–9, 10–19, 20–29, 30–49, 50+, Sin foto | Etiquetas visuales por anuncio; cola y faltante estructural |
| `desc_char_len` | 1–6.664; mediana 238 | ≤49, 50–117, 118–238, 239–431, >431 | Longitud del relato con cola derecha; cinco grupos balanceados |
| `total_colors` | 10–300; prácticamente $10 \times \text{PhotoAmt}$ | Suplementaria, 5 grupos + Sin foto | Es casi determinista del número de fotos; si fuera activa duplicaría ese peso |
| `desc_word_count` | 1–1.257; correlación 0,995 con `desc_char_len` | Suplementaria cuantitativa | Mide lo mismo que la longitud en caracteres; se proyecta para no duplicar |

Los cortes no se eligen por conveniencia visual: se apoyan en la distribución observada y en umbrales con significado (meses, ringgit, presencia/ausencia, grupos de fotos). Así se evita que valores extremos como `Age = 255` o `Fee = 3.000` dominen la construcción de los ejes.

### 3.2 Variables suplementarias

| Variable | Rol | Justificación |
|---|---|---|
| `AdoptionSpeed` | Cualitativa suplementaria | Es la variable respuesta. Si fuera activa, los ejes se construirían con aquello que se quiere explicar |
| `total_labels` | Cualitativa suplementaria | Correlación 0,994 con `PhotoAmt`; evita sobrerrepresentar el número de fotos |
| `total_colors` | Cualitativa suplementaria | Es prácticamente $10 \times \text{PhotoAmt}$; correlación 1,000 |
| `desc_word_count` | Cuantitativa suplementaria | Correlación 0,995 con `desc_char_len`; evita duplicar la longitud del texto |

Las suplementarias se proyectan después del ajuste. Su posición se lee sobre los ejes activos, pero no altera los valores propios ni las coordenadas de las categorías activas.

### 3.3 Variables no usadas como categorías brutas

- `PetID`: identificador único; no tiene contenido semántico.
- `Description`: texto libre con 14.032 valores distintos; su información queda representada por `desc_char_len`, `desc_word_count` y las variables de sentimiento.
- `Name`, `RescuerID`, `Breed1` y `State` originales: se sustituyen por `Nombre`, `Rescuer_volumen`, `Breed1` agrupada y `State` agrupado. No se usan como categorías brutas porque tienen 9.061, 5.595, 176 y 14 niveles, respectivamente.
- `Health`, `VideoAmt` y `total_faces`: se excluyen porque su categoría minoritaria no alcanza el 5 % y la fusión las volvería constantes o redundantes con `PhotoAmt`.

## 4. Recodificación y verificación


::: {.cell}

```{.r .cell-code  code-fold="true"}
etiquetas_color <- c(
  `1` = "Negro", `2` = "Marrón", `3` = "Dorado", `4` = "Amarillo",
  `5` = "Crema", `6` = "Gris", `7` = "Blanco"
)

datos_acm <- datos |>
  dplyr::mutate(
    # --- Identificadores y texto ---
    PetID = as.character(PetID),
    Nombre = factor(
      dplyr::case_when(
        is.na(Name) ~ "Sin nombre",
        stringr::str_trim(Name) == "" ~ "Sin nombre",
        stringr::str_detect(
          Name, stringr::regex("no\\s*name|nameless|unknown", ignore_case = TRUE)
        ) ~ "Sin nombre",
        TRUE ~ "Con nombre"
      ),
      levels = c("Con nombre", "Sin nombre")
    ),

    # --- Cualitativas originales ---
    Type = factor(Type, levels = c("Dog", "Cat"), labels = c("Perro", "Gato")),
    Breed1 = factor(paste0("Raza ", as.character(Breed1))) |>
      agrupar_raras(prop_min = 0.05, etiqueta = "Otras razas"),
    Breed2 = factor(
      dplyr::if_else(Breed2 == 0, "Sin segunda raza", "Con segunda raza"),
      levels = c("Sin segunda raza", "Con segunda raza")
    ),
    Gender = factor(
      Gender, levels = c("Male", "Female", "Mixed"),
      labels = c("Macho", "Hembra", "Mixto")
    ),
    Color1 = factor(
      dplyr::case_when(
        etiquetas_color[as.character(Color1)] %in%
          c("Amarillo", "Gris", "Blanco") ~ "Otros colores",
        TRUE ~ etiquetas_color[as.character(Color1)]
      ),
      levels = c("Negro", "Marrón", "Dorado", "Crema", "Otros colores")
    ),
    Color2 = factor(
      dplyr::case_when(
        Color2 == 0 ~ "Sin segundo color",
        etiquetas_color[as.character(Color2)] %in%
          c("Amarillo", "Dorado") ~ "Amarillo o dorado",
        TRUE ~ etiquetas_color[as.character(Color2)]
      ),
      levels = c("Sin segundo color", "Blanco", "Marrón", "Crema",
                 "Gris", "Amarillo o dorado")
    ) |> droplevels(),
    Color3 = factor(
      dplyr::case_when(
        Color3 == 0 ~ "Sin tercer color",
        etiquetas_color[as.character(Color3)] == "Blanco" ~ "Blanco",
        TRUE ~ "Otros colores"
      ),
      levels = c("Sin tercer color", "Blanco", "Otros colores")
    ),
    MaturitySize = factor(
      dplyr::case_when(
        MaturitySize %in% c("Large", "XLarge") ~ "Grande o extra grande",
        MaturitySize == "Small" ~ "Pequeño",
        MaturitySize == "Medium" ~ "Mediano",
        TRUE ~ as.character(MaturitySize)
      ),
      levels = c("Pequeño", "Mediano", "Grande o extra grande")
    ),
    FurLength = factor(
      FurLength, levels = c("Short", "Medium", "Long"),
      labels = c("Corto", "Mediano", "Largo")
    ),
    Vaccinated = factor(
      Vaccinated, levels = c("Yes", "No", "NotSure"),
      labels = c("Sí", "No", "No está seguro")
    ),
    Dewormed = factor(
      Dewormed, levels = c("Yes", "No", "NotSure"),
      labels = c("Sí", "No", "No está seguro")
    ),
    Sterilized = factor(
      Sterilized, levels = c("Yes", "No", "NotSure"),
      labels = c("Sí", "No", "No está seguro")
    ),
    State = factor(paste0("Estado ", as.character(State))) |>
      agrupar_raras(prop_min = 0.05, etiqueta = "Otros estados"),

    # --- Cuantitativas discretizadas ---
    Age_grupo = cut(
      Age, breaks = c(-Inf, 2, 6, 12, 24, Inf),
      labels = c("0–2", "3–6", "7–12", "13–24", ">25"),
      right = TRUE, include.lowest = TRUE
    ),
    Quantity_grupo = factor(
      dplyr::case_when(
        Quantity == 1 ~ "1",
        Quantity == 2 ~ "2",
        TRUE ~ "3+"
      ),
      levels = c("1", "2", "3+")
    ),
    Fee_grupo = factor(
      dplyr::case_when(
        Fee == 0 ~ "Gratis",
        Fee <= 50 ~ "1–50",
        TRUE ~ ">50"
      ),
      levels = c("Gratis", "1–50", ">50")
    ),
    PhotoAmt_grupo = factor(
      dplyr::case_when(
        PhotoAmt == 0 ~ "0",
        PhotoAmt == 1 ~ "1",
        PhotoAmt == 2 ~ "2",
        PhotoAmt == 3 ~ "3",
        PhotoAmt <= 5 ~ "4–5",
        TRUE ~ "6+"
      ),
      levels = c("0", "1", "2", "3", "4–5", "6+")
    ),
    sentiment_score_grupo = factor(
      dplyr::case_when(
        is.na(sentiment_score) ~ "Sin dato",
        sentiment_score < 0.05 ~ "Negativo o neutro",
        sentiment_score <= 0.3 ~ "Bajo (0,1–0,3)",
        sentiment_score <= 0.6 ~ "Medio (0,4–0,6)",
        TRUE ~ "Alto (0,7–1)"
      ),
      levels = c("Negativo o neutro", "Bajo (0,1–0,3)",
                 "Medio (0,4–0,6)", "Alto (0,7–1)", "Sin dato")
    ),
    sentiment_magnitude_grupo = factor(
      dplyr::case_when(
        is.na(sentiment_magnitude) ~ "Sin dato",
        sentiment_magnitude <= 0.9 ~ "Baja (0–0,9)",
        sentiment_magnitude <= 2.4 ~ "Media (1,0–2,4)",
        sentiment_magnitude <= 4.9 ~ "Alta (2,5–4,9)",
        TRUE ~ "Muy alta (≥5)"
      ),
      levels = c("Baja (0–0,9)", "Media (1,0–2,4)",
                 "Alta (2,5–4,9)", "Muy alta (≥5)", "Sin dato")
    ),
    desc_char_len_grupo = cut(
      desc_char_len, breaks = c(-Inf, 49, 117, 238, 431, Inf),
      labels = c("≤49", "50–117", "118–238", "239–431", ">431"),
      right = TRUE, include.lowest = TRUE
    ),

    # --- Suplementarias ---
    total_labels_g = factor(
      dplyr::case_when(
        is.na(total_labels) ~ "Sin foto",
        total_labels <= 9 ~ "1–9",
        total_labels <= 19 ~ "10–19",
        total_labels <= 29 ~ "20–29",
        total_labels <= 49 ~ "30–49",
        TRUE ~ "50+"
      ),
      levels = c("1–9", "10–19", "20–29", "30–49", "50+", "Sin foto")
    ),
    total_colors_g = factor(
      dplyr::case_when(
        is.na(total_colors) ~ "Sin foto",
        total_colors <= 20 ~ "≤20",
        total_colors <= 40 ~ "21–40",
        total_colors <= 60 ~ "41–60",
        total_colors <= 100 ~ "61–100",
        TRUE ~ ">100"
      ),
      levels = c("≤20", "21–40", "41–60", "61–100", ">100", "Sin foto")
    ),
    AdoptionSpeed = factor(
      AdoptionSpeed,
      levels = c("SameDay", "1-7d", "8-30d", "31-90d", "NoAdoption"),
      labels = c("Mismo día", "1–7 días", "8–30 días",
                 "31–90 días", "Sin adopción")
    )
  ) |>
  dplyr::add_count(RescuerID, name = "n_anuncios_rescuer") |>
  dplyr::mutate(
    Rescuer_volumen = factor(
      dplyr::case_when(
        n_anuncios_rescuer == 1 ~ "1 anuncio",
        n_anuncios_rescuer <= 5 ~ "2–5",
        n_anuncios_rescuer <= 20 ~ "6–20",
        n_anuncios_rescuer <= 50 ~ "21–50",
        TRUE ~ ">50"
      ),
      levels = c("1 anuncio", "2–5", "6–20", "21–50", ">50")
    )
  )
```
:::



::: {.cell}

:::


### 4.1 Verificación de frecuencias


::: {.cell}
::: {.cell-output-display}


Table: Frecuencias de las categorías activas después de la recodificación

|Variable                  | Categorías| Frecuencia mínima| % mínimo| Frecuencia máxima| % máximo|
|:-------------------------|----------:|-----------------:|--------:|-----------------:|--------:|
|Age_grupo                 |          5|             1.241|   8,28 %|             5.986|  39,93 %|
|Breed1                    |          4|             1.258|   8,39 %|             5.927|  39,53 %|
|Breed2                    |          2|             4.231|  28,22 %|            10.762|  71,78 %|
|Color1                    |          5|               884|   5,90 %|             7.427|  49,54 %|
|Color2                    |          6|             1.063|   7,09 %|             4.471|  29,82 %|
|Color3                    |          3|             1.168|   7,79 %|            10.604|  70,73 %|
|Dewormed                  |          3|             1.781|  11,88 %|             8.397|  56,01 %|
|Fee_grupo                 |          3|               954|   6,36 %|            12.663|  84,46 %|
|FurLength                 |          3|               824|   5,50 %|             8.808|  58,75 %|
|Gender                    |          3|             2.180|  14,54 %|             7.277|  48,54 %|
|MaturitySize              |          3|             1.293|   8,62 %|            10.305|  68,73 %|
|Nombre                    |          2|             1.394|   9,30 %|            13.599|  90,70 %|
|PhotoAmt_grupo            |          6|               341|   2,27 %|             4.028|  26,87 %|
|Quantity_grupo            |          3|             1.422|   9,48 %|            11.565|  77,14 %|
|Rescuer_volumen           |          5|             1.877|  12,52 %|             3.836|  25,59 %|
|State                     |          4|               843|   5,62 %|             8.714|  58,12 %|
|Sterilized                |          3|             1.815|  12,11 %|            10.077|  67,21 %|
|Type                      |          2|             6.861|  45,76 %|             8.132|  54,24 %|
|Vaccinated                |          3|             1.868|  12,46 %|             7.227|  48,20 %|
|desc_char_len_grupo       |          5|             1.525|  10,17 %|             3.746|  24,98 %|
|sentiment_magnitude_grupo |          5|               551|   3,68 %|             5.371|  35,82 %|
|sentiment_score_grupo     |          5|               551|   3,68 %|             6.311|  42,09 %|


:::
:::


Todas las categorías activas sustantivas superan el 5 % de los anuncios; solo se conservan por diseño los códigos de faltante estructural (`0` para los anuncios sin foto y `Sin dato` para los que no tienen puntaje de sentimiento). La verificación también confirma que no hay valores perdidos en la matriz activa y que los 14.993 identificadores son únicos.


::: {.cell}
::: {.cell-output-display}


Table: Dimensiones del ACM

|Indicador            |  Valor|
|:--------------------|------:|
|Anuncios             | 14.993|
|Variables activas    |     22|
|Categorías activas   |     83|
|Dimensiones posibles |     61|
|Inercia total        |  2,773|
|Inercia media (1/p)  |  0,045|


:::
:::


## 5. Ajuste del ACM


::: {.cell}

```{.r .cell-code  code-fold="true"}
# Se prefijan las categorías con el nombre de la variable para que las tablas
# y los gráficos sean legibles sin perder la referencia de origen.
datos_mca_etiquetada <- datos_mca
for (v in names(datos_mca_etiquetada)) {
  if (is.factor(datos_mca_etiquetada[[v]])) {
    datos_mca_etiquetada[[v]] <- factor(
      datos_mca_etiquetada[[v]],
      labels = paste0(v, ": ", levels(datos_mca_etiquetada[[v]]))
    )
  }
}

res_mca <- FactoMineR::MCA(
  datos_mca_etiquetada,
  quali.sup  = which(names(datos_mca_etiquetada) %in% vars_sup_quali),
  quanti.sup = which(names(datos_mca_etiquetada) %in% vars_sup_quanti),
  ncp = 10,
  graph = FALSE
)
```
:::


### 5.1 Valores propios


::: {.cell}

:::



::: {.cell}
::: {.cell-output-display}
![Valores propios del ACM. La línea roja marca la inercia media 100/p.](acm_files/figure-html/fig-sedimentacion-1.png){#fig-sedimentacion width=100%}
:::
:::


La primera dimensión concentra la mayor inercia, pero el porcentaje bruto debe leerse con cautela: en un ACM con 22 variables activas, cada variable aporta $1/22 = 4{,}5\,\%$ de la inercia total. Por eso un valor propio de 0,10 no es “10 % de la información” en el sentido usual de un PCA. En esta aplicación, el primer eje explica 5,8 % de la inercia bruta y 40,8 % de la inercia corregida.

### 5.2 Contribuciones de las categorías


::: {.cell}
::: {.cell-output-display}


Table: Categorías con mayor contribución a las tres primeras dimensiones

|Eje   |Categoría                           | Contribución (%)|
|:-----|:-----------------------------------|----------------:|
|Dim 1 |Gender: Mixto                       |              8,2|
|Dim 1 |Quantity_grupo: 3+                  |              7,4|
|Dim 1 |Dewormed: No                        |              6,9|
|Dim 1 |Vaccinated: No                      |              6,3|
|Dim 1 |Vaccinated: Sí                      |              5,4|
|Dim 1 |Sterilized: Sí                      |              4,3|
|Dim 1 |Type: Gato                          |              3,9|
|Dim 1 |Color3: Blanco                      |              3,4|
|Dim 2 |Breed1: Raza 307                    |             11,1|
|Dim 2 |Type: Gato                          |              7,7|
|Dim 2 |Type: Perro                         |              6,5|
|Dim 2 |sentiment_score_grupo: Sin dato     |              5,4|
|Dim 2 |sentiment_magnitude_grupo: Sin dato |              5,4|
|Dim 2 |Age_grupo: 0–2                      |              4,0|
|Dim 2 |Breed1: Raza 266                    |              3,7|
|Dim 2 |Rescuer_volumen: >50                |              3,4|
|Dim 3 |Dewormed: No está seguro            |             21,9|
|Dim 3 |Vaccinated: No está seguro          |             21,2|
|Dim 3 |Sterilized: No está seguro          |             17,4|
|Dim 3 |Dewormed: Sí                        |              3,0|
|Dim 3 |sentiment_magnitude_grupo: Sin dato |              3,0|
|Dim 3 |sentiment_score_grupo: Sin dato     |              3,0|
|Dim 3 |PhotoAmt_grupo: 6+                  |              2,3|
|Dim 3 |Vaccinated: Sí                      |              2,1|


:::
:::



::: {.cell}
::: {.cell-output-display}
![Categorías activas con mayor contribución al primer plano factorial.](acm_files/figure-html/fig-contrib-1.png){#fig-contrib width=100%}
:::
:::


El primer eje está dominado por Gender: Mixto (8,2 %); Quantity_grupo: 3+ (7,4 %); Dewormed: No (6,9 %). El segundo, por Breed1: Raza 307 (11,1 %); Type: Gato (7,7 %); Type: Perro (6,5 %). El tercero, por Dewormed: No está seguro (21,9 %); Vaccinated: No está seguro (21,2 %); Sterilized: No está seguro (17,4 %). Estas categorías son las que más alejan los perfiles del centro; su contribución se interpreta junto con el signo de la coordenada, no de forma aislada.

En términos sustantivos, el eje 1 combina género mixto, cantidad de animales (`3+`), desparasitación, vacunación, esterilización y especie. El eje 2 contrasta la raza 307 y la especie con la ausencia de sentimiento, las edades tempranas y los rescatistas de mayor volumen. El eje 3 está dominado por las respuestas `No está seguro` de vacunación, desparasitación y esterilización; en menor medida, por la ausencia de datos de sentimiento y los anuncios con seis o más fotos. Son lecturas descriptivas de la posición relativa de las categorías, no relaciones causales.


::: {.cell}
::: {.cell-output-display}
![Anuncios en el primer plano factorial del ACM.](acm_files/figure-html/fig-individuos-1.png){#fig-individuos width=100%}
:::
:::


La nube de anuncios no se usa para clasificar individuos: el ACM describe la estructura de las categorías. La concentración cerca del origen indica perfiles cercanos al promedio; las posiciones extremas señalan combinaciones poco frecuentes.

## 6. Criterio de Benzécri

El porcentaje bruto de inercia de un ACM está diluido por el número de variables activas. Benzécri propone corregir los valores propios para quedarse solo con la inercia que supera el nivel medio $1/p$:

$$
\lambda_k^{*} =
\left(\frac{p}{p-1}\right)^2
\left(\lambda_k - \frac{1}{p}\right)^2
\quad \text{si } \lambda_k > \frac{1}{p},
\qquad
\lambda_k^{*} = 0 \quad \text{en otro caso.}
$$

Los porcentajes corregidos se calculan como
$\tau_k = 100\,\lambda_k^{*} / \sum_j \lambda_j^{*}$.
Con $p = 22$, el umbral es $1/p = 0{,}045$. La inercia total es 2,773 y los ejes con $\lambda_k > 1/p$ son 10.


::: {.cell}
::: {.cell-output-display}


Table: Valores propios brutos y corregidos por el criterio de Benzécri

|       | Dimensión|      λ| % bruto|     λ*| % corregido| % acumulado|
|:------|---------:|------:|-------:|------:|-----------:|-----------:|
|dim 1  |         1| 0,1596|  5,76 %| 0,0143|     40,82 %|     40,82 %|
|dim 2  |         2| 0,1204|  4,34 %| 0,0062|     17,57 %|     58,39 %|
|dim 3  |         3| 0,1154|  4,16 %| 0,0054|     15,32 %|     73,71 %|
|dim 4  |         4| 0,1043|  3,76 %| 0,0038|     10,83 %|     84,54 %|
|dim 5  |         5| 0,0851|  3,07 %| 0,0017|      4,92 %|     89,46 %|
|dim 6  |         6| 0,0828|  2,98 %| 0,0015|      4,36 %|     93,82 %|
|dim 7  |         7| 0,0714|  2,57 %| 0,0007|      2,10 %|     95,92 %|
|dim 8  |         8| 0,0690|  2,49 %| 0,0006|      1,74 %|     97,66 %|
|dim 9  |         9| 0,0662|  2,39 %| 0,0005|      1,35 %|     99,00 %|
|dim 10 |        10| 0,0633|  2,28 %| 0,0003|      1,00 %|    100,00 %|


:::
:::



::: {.cell}
::: {.cell-output-display}
![Comparación entre el porcentaje bruto y el porcentaje corregido por Benzécri.](acm_files/figure-html/fig-benzecri-1.png){#fig-benzecri width=100%}
:::
:::


**Lectura del criterio.** No se retienen ejes por su porcentaje bruto, sino por la inercia que efectivamente supera $1/p$. En esta aplicación, el acumulado corregido alcanza el 80 % en 4 dimensiones. La corrección no cambia las coordenadas ni la interpretación de los ejes: cambia la escala con la que se juzga cuánta estructura contienen.

## 7. Proyección de las variables suplementarias


::: {.cell}
::: {.cell-output-display}
![AdoptionSpeed proyectada como variable suplementaria.](acm_files/figure-html/fig-sup-1.png){#fig-sup width=100%}
:::
:::


La velocidad de adopción se proyecta sin participar en el ajuste. Si sus categorías se separan en el plano, esa separación es una **lectura descriptiva** de cómo se ordenan los perfiles activos, no una relación causal. Lo mismo aplica a `total_labels`, `total_colors` y `desc_word_count`: se usan para enriquecer la interpretación, no para construir los ejes.

## 8. Conclusiones

- Se construyó un ACM con **22 variables activas** y **4 suplementarias**, conservando los 14.993 anuncios.
- Las 31 variables originales quedan representadas: 22 activas, 4 suplementarias y 5 excluidas (`PetID`, `Description`, `Health`, `VideoAmt` y `total_faces`); las demás se reemplazan por derivadas interpretables (`Nombre`, `Rescuer_volumen`, `Breed1` y `State` agrupados).
- La agrupación de categorías raras y la discretización de cuantitativas evitó categorías sustantivas con menos del 5 % y redujo escalas de hasta 255 valores a grupos interpretables.
- El umbral del 5 % obligó a agrupar razas, estados, colores, edad, cantidad, tarifa y sentimiento; `Health`, `VideoAmt` y `total_faces` se excluyeron porque su categoría minoritaria no alcanzaba el 5 %.
- El criterio de Benzécri corrige la dilución de la inercia y permite decidir el número de ejes con una escala más honesta que el porcentaje bruto; el 80 % corregido se alcanza con cuatro dimensiones.
- `AdoptionSpeed` se mantuvo fuera de la construcción de los ejes para no circular; su proyección sirve como contraste descriptivo.

## Referencias

Benzécri, J.-P. (1973). *L'analyse des données. Tome II: L'analyse des correspondances*. Dunod.

Greenacre, M. (2017). *Correspondence Analysis in Practice* (3.ª ed.). CRC Press.

Husson, F., Lê, S. y Pagès, J. (2017). *Exploratory Multivariate Analysis by Example Using R* (2.ª ed.). CRC Press.

