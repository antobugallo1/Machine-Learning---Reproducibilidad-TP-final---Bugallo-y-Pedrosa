# Predicción y caracterización del gasto turístico doméstico en Argentina

**Antonio Bugallo y Verónica Pedrosa**  
Trabajo final de Machine Learning · Maestría en Economía · Universidad Nacional de La Plata · 2026

El trabajo compara Elastic Net, Random Forest y XGBoost para predecir el logaritmo del gasto real total de los viajes domésticos con pernoctación. Se analizan **8.675 viajes de hogar** de la Encuesta de Viajes y Turismo de los Hogares (EVyTH) de 2022. El gasto se expresa en pesos del cuarto trimestre de 2022.

## Cómo reproducir el trabajo

El repositorio permite seguir dos recorridos según la etapa que se desee reproducir:

| Recorrido | Qué permite reproducir | Notebooks |
| --- | --- | --- |
| **Trabajo completo** | Desde la preparación de los microdatos y el análisis descriptivo hasta la interpretación del modelo. | **01 a 03 en Python** y **04 a 13 en R** |
| **Solo la etapa de Machine Learning** | Desde la partición de la muestra hasta la evaluación e interpretación del modelo, utilizando la base ya preparada. | **04 a 13 en R** |

Para ambos recorridos en VS Code, seguir los pasos de instalación que se detallan a continuación. El repositorio incluye la [base de modelización generada en el notebook 03](bases_procesadas/evyth_2022_ml.parquet), que permite comenzar directamente desde el notebook 04 con el kernel de R.

## 1. Abrir el proyecto en Visual Studio Code

1. Instalar [Python 3.12](https://www.python.org/downloads/release/python-31210/), [R 4.6.2](https://cran.r-project.org/) y [VS Code](https://code.visualstudio.com/).
2. En VS Code, instalar las extensiones [Python](https://marketplace.visualstudio.com/items?itemName=ms-python.python) y [Jupyter](https://marketplace.visualstudio.com/items?itemName=ms-toolsai.jupyter) de Microsoft.
3. Descargar o clonar el repositorio desde GitHub. Conservar la estructura de carpetas y los archivos de `bases_crudas/`, incluidos los archivos comprimidos.
4. En VS Code, elegir **Archivo → Abrir carpeta**, seleccionar la carpeta que contiene los 13 notebooks y abrir **Terminal → Nueva terminal**.

## 2. Instalar las dependencias una sola vez

Ejecutar el bloque correspondiente al sistema operativo en la terminal integrada de VS Code, una línea por vez. La instalación requiere conexión a internet.

**macOS o Linux**

```bash
python3.12 -m venv .venv
source .venv/bin/activate
.venv/bin/python -m pip install -r requirements.txt
Rscript dependencias.R
```

**Windows (CMD)** · Seleccionar **Símbolo del sistema** en el menú de la terminal.

```cmd
py -3.12 -m venv .venv
.venv\Scripts\activate.bat
.venv\Scripts\python.exe -m pip install -r requirements.txt
Rscript dependencias.R
```

El archivo `requirements.txt` instala las dependencias de Python en `.venv`; `dependencias.R` instala y verifica las de R y registra su kernel. Al finalizar, debe aparecer el mensaje **Paquetes verificados. Kernel disponible en Jupyter como R (EVyTH 2022)**.

<details>
<summary>Si surge algún problema durante la instalación</summary>

- Si Python 3.12 no se reconoce, verificar la versión con `python3 --version` (macOS/Linux) o `python --version` (Windows). Si devuelve Python 3.12.x, utilizar `python3 -m venv .venv` o `python -m venv .venv`, respectivamente. En caso contrario, instalar Python 3.12.
- Si Windows no reconoce `Rscript`, verificar que se encuentre instalado R y agregar su carpeta `bin` al PATH de usuario, o sustituir `Rscript dependencias.R` por `"C:\Program Files\R\R-4.6.2\bin\Rscript.exe" dependencias.R` si esa es la ubicación de la instalación.

Para comprobar los paquetes de Python y los kernels registrados, ejecutar en la terminal con `.venv` activo:

**macOS o Linux**

```bash
.venv/bin/python -m pip check
export JUPYTER_PREFER_ENV_PATH=1
.venv/bin/python -m jupyter kernelspec list
```

**Windows (CMD)**

```cmd
.venv\Scripts\python.exe -m pip check
set "JUPYTER_PREFER_ENV_PATH=1"
.venv\Scripts\python.exe -m jupyter kernelspec list
```

La primera comprobación debe mostrar `No broken requirements found.` y la lista de kernels debe incluir `python3` e `ir` dentro de `.venv`. La variable indicada prioriza el entorno del proyecto en la terminal frente a los kernels generales que tengan el mismo identificador. Si falta el kernel `ir`, volver a ejecutar el instalador de R con `.venv` activo.

</details>

## 3. Ejecutar los notebooks

Abrir cada notebook directamente en VS Code, elegir **Seleccionar kernel** en la esquina superior derecha y pulsar **Ejecutar todo**. Esperar a que termine antes de ejecutar el siguiente.

| Orden | Kernel |
| --- | --- |
| 01 a 03 | **Entornos de Python → .venv (Python 3.12)** |
| 04 a 13 | **Jupyter Kernels → R (EVyTH 2022)** |

Si el kernel correspondiente no aparece en el menú inicial, elegir **Seleccionar otro kernel**.

<details>
<summary>Si no aparece R (EVyTH 2022)</summary>

En VS Code, seleccionar el intérprete `.venv` mediante **Python: Select Interpreter** en la paleta de comandos y volver a cargar la ventana con **Developer: Reload Window**. Comprobar si aparece el kernel **R (EVyTH 2022)**. Si no aparece, revisar la lista de kernels con los comandos de comprobación de la sección 2.

Para verificar que se está usando la biblioteca correcta, ejecutar `.libPaths()` en una celda temporal del notebook de R: la primera ruta debe corresponder a `.venv/evyth-R/4.6` del proyecto.

</details>

**Importante:** ejecutar los notebooks en orden, comenzando por el **01** para reproducir el trabajo completo o por el **04** para reproducir únicamente la etapa de Machine Learning.

## Orden de ejecución y archivos generados

| Notebooks | Etapa | Dónde revisar los archivos |
| --- | --- | --- |
| [01](01_Preparacion_EVyTH_2022_Python.ipynb), [02](02_Estadisticas_Descriptivas_EVyTH_2022_Python.ipynb) y [03](03_Preparacion_ML_EVyTH_2022_Python.ipynb) | Preparación de los microdatos, estadísticas descriptivas, mapas y base de modelización. | `bases_procesadas/` y `resultados/ponderados/` |
| [04](04_Configuracion_y_Particion_ML_EVyTH_2022_R.ipynb) y [05](05_Validacion_Cruzada_ML_EVyTH_2022_R.ipynb) | Partición por hogar y validación cruzada con diez particiones (*folds*) comunes a los tres algoritmos. | `resultados/particion/` y `resultados/validacion_cruzada/` |
| [06](06_Elastic_Net_EVyTH_2022_R.ipynb), [07](07_Random_Forest_EVyTH_2022_R.ipynb) y [08](08_XGBoost_EVyTH_2022_R.ipynb) | Ajuste y validación de Elastic Net, Random Forest y XGBoost, respectivamente. | `resultados/modelos/` |
| [09](09_Seleccion_Modelo_EVyTH_2022_R.ipynb) y [10](10_Evaluacion_Final_EVyTH_2022_R.ipynb) | Selección por menor RMSE ponderado promedio de validación y evaluación en el 20 % reservado para test. | `resultados/modelos/seleccion/` y `resultados/modelos/modelo_final/` |
| [11](11_Importancia_Variables_EVyTH_2022_R.ipynb), [12](12_Dependencia_Parcial_EVyTH_2022_R.ipynb) y [13](13_Dependencia_Parcial_Regional_EVyTH_2022_R.ipynb) | Importancia por permutación, dependencia parcial nacional y exploración complementaria por región de destino. | `resultados/interpretacion/` |

**Respetar el orden de ejecución**, ya que los notebooks posteriores utilizan archivos generados en las etapas anteriores.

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

Para repetir todos los cálculos, trabajar sobre una **copia nueva** del proyecto y mover la carpeta `resultados/` completa fuera de esa copia antes de comenzar. Ejecutar los notebooks en orden, comenzando por el 01 o por el 04. Los notebooks crean las carpetas y guardan los nuevos ajustes en las mismas rutas.

El entrenamiento completo puede llevar varias horas. Si se interrumpe la búsqueda del 07 o del 08, volver a ejecutar el notebook en el mismo entorno para aprovechar los ajustes terminados. Aun con las mismas semillas, el reentrenamiento en otra plataforma puede producir pequeñas diferencias numéricas.

## Presentación final y correspondencia con los notebooks

La carpeta `presentacion_final/` contiene dos archivos complementarios:

- [Presentación final](presentacion_final/Presentacion_final.pdf): presentación del trabajo, incluidos sus anexos.
- [Correspondencia entre notebooks y filminas](presentacion_final/Correspondencia_notebooks_filminas.pdf): guía que vincula cada notebook con las filminas de la presentación principal y de los anexos, facilitando la identificación y reproducción de los resultados expuestos.
