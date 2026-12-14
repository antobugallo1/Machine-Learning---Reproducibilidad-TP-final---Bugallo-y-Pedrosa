# Predicción y caracterización del gasto turístico doméstico en Argentina

**Antonio Bugallo y Verónica Pedrosa**  
Trabajo final de Machine Learning · Maestría en Economía · Universidad Nacional de La Plata · 2026

El trabajo compara Elastic Net, Random Forest y XGBoost para predecir el logaritmo del gasto real total de los viajes domésticos con pernoctación. Se analizan **8.675 viajes de hogar** de la Encuesta de Viajes y Turismo de los Hogares (EVyTH) de 2022. El gasto se expresa en pesos del cuarto trimestre de 2022.

## Cómo reproducir el trabajo

| Recorrido | Qué permite reproducir | Requisitos |
| --- | --- | --- |
| [Trabajo completo](#trabajo-completo) | Desde los microdatos hasta la interpretación del modelo. Notebooks **01 a 03 en Python** y **04 a 13 en R**. | Python 3.12 y R 4.6.2 |
| [Solo R](#solo-r) | Desde la partición de la muestra hasta la interpretación del modelo. Notebooks **04 a 13**. | R 4.6.2 |

La base [bases_procesadas/evyth_2022_ml.parquet](bases_procesadas/evyth_2022_ml.parquet) es la salida del 03 y la entrada del 04. Se incluye para poder comenzar directamente en R. Al ejecutar el trabajo completo, el 03 la vuelve a generar en la misma ubicación.

### Descargar el proyecto

1. En GitHub, seleccionar **Code → Download ZIP** y descomprimir el archivo descargado. También se puede clonar el repositorio.
2. Abrir la carpeta que contiene los 13 notebooks y este README. Conservar la estructura de carpetas y dejar comprimidos `evyth_microdatos.csv.gz` y `provincia.zip` dentro de `bases_crudas/`.
3. Abrir una terminal en esa carpeta. En VS Code, usar **Archivo → Abrir carpeta** y luego **Terminal → Nueva terminal**. En Windows, los comandos de esta guía corresponden al **Símbolo del sistema (CMD)**.
4. Instalar [R](https://cran.r-project.org/) y verificar la versión con `Rscript --version`. Se utilizó **R 4.6.2**. Si Windows no reconoce el comando, agregar la carpeta `bin` de la instalación de R al `PATH` y volver a abrir la terminal.

La primera instalación de paquetes requiere conexión a internet. A continuación, elegir **uno** de los dos recorridos.

### Trabajo completo

#### 1. Preparar el entorno e instalar las dependencias

Instalar también [Python 3.12](https://www.python.org/downloads/release/python-31210/). Abrir la terminal en la carpeta donde están [requirements.txt](requirements.txt) y [dependencias.R](dependencias.R). Ejecutar **solo el bloque correspondiente al sistema operativo**, una línea por vez. Si un comando da error, resolverlo antes de continuar.

> **Compatibilidad en Mac.** Para Python 3.12, los paquetes precompilados de [pyproj 3.8.0](https://pypi.org/project/pyproj/3.8.0/#files) están disponibles desde macOS 14 en Apple Silicon (`arm64`) y desde macOS 15 en Intel (`x86_64`). En versiones anteriores de macOS, la instalación puede requerir compilación local.

**macOS o Linux**

```bash
python3.12 -m venv .venv
source .venv/bin/activate
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m pip check
Rscript dependencias.R
.venv/bin/python -m jupyter kernelspec list
```

**Windows (CMD)**

```cmd
py -3.12 -m venv .venv
.venv\Scripts\activate.bat
.venv\Scripts\python.exe -m pip install -r requirements.txt
.venv\Scripts\python.exe -m pip check
Rscript dependencias.R
.venv\Scripts\python.exe -m jupyter kernelspec list
```

Si el primer comando falla porque no se encuentra `python3.12` o `py`, comprobar la versión con `python3 --version` en macOS o Linux, o con `python --version` en Windows. Si indica **Python 3.12.x**, usar `python3 -m venv .venv` o `python -m venv .venv`, respectivamente, y continuar desde la segunda línea.

Al indicar la ruta de Python dentro de `.venv`, `pip` instala los paquetes en el entorno del proyecto incluso si hay varias versiones de Python en el equipo. Mantener el entorno activo al ejecutar `Rscript dependencias.R` para que R encuentre el mismo Jupyter y registre allí su kernel.

#### 2. Comprobar la instalación

Antes de abrir los notebooks, verificar los mensajes de la terminal.

- **Python** · `pip check` debe mostrar `No broken requirements found.`
- **R** · El instalador debe confirmar que los paquetes se verificaron y que el kernel **R (EVyTH 2022)** está disponible.
- **Jupyter** · La lista de kernels debe incluir `python3` e `ir` con rutas dentro de `.venv`. Si falta `ir`, volver a activar el entorno, ejecutar `Rscript dependencias.R` y repetir el último comando.

#### 3. Abrir JupyterLab y ejecutar los notebooks

Usar el bloque correspondiente **cada vez que se abra el proyecto**, incluida la primera. Si el entorno sigue activo, basta con ejecutar la segunda línea. La instalación del paso 1 se realiza una sola vez.

**macOS o Linux**

```bash
source .venv/bin/activate
.venv/bin/python -m jupyterlab
```

**Windows (CMD)**

```cmd
.venv\Scripts\activate.bat
.venv\Scripts\python.exe -m jupyterlab
```

Mantener la terminal abierta. En JupyterLab, abrir los notebooks en orden, comprobar el kernel en la esquina superior derecha y seleccionar **Run → Run All Cells**. Esperar a que cada notebook finalice sin errores antes de pasar al siguiente.

- **01 a 03** · Seleccionar **Python 3 (ipykernel)**.
- **04 a 13** · Seleccionar **R (EVyTH 2022)**. También se puede empezar directamente en el 04 con la base incluida en el repositorio.

### Solo R

Con R instalado y la terminal abierta en la raíz del proyecto, ejecutar un único comando.

```bash
Rscript ejecutar.R
```

El script [ejecutar.R](ejecutar.R) usa [dependencias.R](dependencias.R) para instalar y verificar los paquetes necesarios. Luego lee las celdas de código de los notebooks **04 a 13** y ejecuta cada notebook en una sesión independiente de R. Muestra el avance en la terminal y guarda las tablas y los gráficos en `resultados/`. Esta opción funciona sin Python ni Jupyter.

El 04 necesita la base que genera el 03 y el diccionario `bases_crudas/evyth_diccionario_registro.csv`. Ambos archivos están incluidos. Para repetir un notebook puntual una vez generados sus insumos, se puede indicar su número. Por ejemplo, `Rscript ejecutar.R 09` vuelve a comparar los tres modelos.

## Orden de ejecución y archivos generados

| Notebooks | Etapa | Dónde revisar los archivos |
| --- | --- | --- |
| [01](01_Preparacion_EVyTH_2022_Python.ipynb), [02](02_Estadisticas_Descriptivas_EVyTH_2022_Python.ipynb) y [03](03_Preparacion_ML_EVyTH_2022_Python.ipynb) | Preparación de los microdatos, estadísticas descriptivas, mapas y base de modelización. | `bases_procesadas/` y `resultados/ponderados/` |
| [04](04_Configuracion_y_Particion_ML_EVyTH_2022_R.ipynb) y [05](05_Validacion_Cruzada_ML_EVyTH_2022_R.ipynb) | Partición por hogar y validación cruzada con diez particiones (*folds*) comunes a los tres algoritmos. | `resultados/particion/` y `resultados/validacion_cruzada/` |
| [06](06_Elastic_Net_EVyTH_2022_R.ipynb), [07](07_Random_Forest_EVyTH_2022_R.ipynb) y [08](08_XGBoost_EVyTH_2022_R.ipynb) | Ajuste y validación de Elastic Net, Random Forest y XGBoost, respectivamente. | `resultados/modelos/` |
| [09](09_Seleccion_Modelo_EVyTH_2022_R.ipynb) y [10](10_Evaluacion_Final_EVyTH_2022_R.ipynb) | Selección por menor RMSE ponderado promedio de validación y evaluación en el 20 % reservado para test. | `resultados/modelos/seleccion/` y `resultados/modelos/modelo_final/` |
| [11](11_Importancia_Variables_EVyTH_2022_R.ipynb), [12](12_Dependencia_Parcial_EVyTH_2022_R.ipynb) y [13](13_Dependencia_Parcial_Regional_EVyTH_2022_R.ipynb) | Importancia por permutación, dependencia parcial nacional y exploración complementaria por región de destino. | `resultados/interpretacion/` |

**Importante**

Es necesario respetar el orden de ejecución de los notebooks, comenzando por el 01 si se desea reproducir el trabajo completo o por el 04 si se prefiere comenzar directamente en R, ya que los notebooks posteriores utilizan archivos generados en etapas anteriores.

Para agilizar la ejecución, se incluyen en el repositorio algunos archivos correspondientes a los procesos de mayor costo computacional. Esto permite reproducir el análisis sin necesidad de repetir entrenamientos y cálculos que podrían demandar varias horas. De todas formas, también es posible ejecutar estos procesos desde cero siguiendo las indicaciones que se detallan más adelante.

## Qué cálculos se reutilizan

Para reducir el tiempo de ejecución, el repositorio incluye **siete archivos** en las mismas carpetas donde los guardan los notebooks. Se conservan los controles que verifican su correspondencia con los datos y la configuración del análisis.

| Notebook | Archivos incluidos en `resultados/` | Qué se vuelve a calcular |
| --- | --- | --- |
| **07** | Dos archivos de Random Forest en `modelos/random_forest/`, con los ajustes del diagnóstico y de la búsqueda. | Errores por partición y comparación de las 80 configuraciones. |
| **08** | Dos archivos de XGBoost en `modelos/xgboost/`, con 500 configuraciones cada uno. | Errores de validación y selección de la configuración y del número de rondas. |
| **10** | El modelo XGBoost y su configuración en `modelos/modelo_final/`. | Predicciones y métricas nacionales y regionales. |
| **11** | El registro de permutaciones en `interpretacion/pfi/`. | Importancias, análisis de sensibilidad y tablas de control. |

**Ejecutar también estos cuatro notebooks.** El 09 necesita las salidas del 06, 07 y 08. Los notebooks 10 a 13 verifican la versión de `xgboost` utilizada en el ajuste (**3.2.1.1**). El instalador de R se encarga de obtener esa versión.

### Cómo volver a entrenar desde cero

Para repetir todos los cálculos, trabajar sobre una **copia nueva** del proyecto y mover la carpeta `resultados/` completa fuera de esa copia antes de comenzar. Seguir cualquiera de los dos recorridos. Los notebooks crean las carpetas y guardan los nuevos ajustes en las mismas rutas.

El entrenamiento completo puede llevar varias horas. Si se interrumpe la búsqueda del 07 o del 08, volver a ejecutar el notebook en el mismo entorno para aprovechar los ajustes terminados. Aun con las mismas semillas, el reentrenamiento en otra plataforma puede producir pequeñas diferencias numéricas.

## Presentación final y correspondencia con los notebooks

La carpeta `presentacion_final/` contiene dos archivos complementarios:

- [Presentación final](presentacion_final/Presentacion_final.pdf): presentación del trabajo, incluidos sus anexos.
- [Correspondencia entre notebooks y filminas](presentacion_final/Correspondencia_notebooks_filminas.pdf): guía que vincula cada notebook con las filminas de la presentación principal y de los anexos, facilitando la identificación y reproducción de los resultados expuestos.
