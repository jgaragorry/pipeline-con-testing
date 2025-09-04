# Mi Pipeline con Red de Seguridad: Probando Antes de Desplegar

![GitHub Actions Workflow](https://github.githubassets.com/images/modules/site/actions/workflow-branches.svg)

Este repositorio es la continuación del ejercicio "Mi Primer Pipeline". Aquí se implementa un pipeline de CI/CD más robusto y profesional, introduciendo una fase de **pruebas automatizadas** como puerta de calidad (`Quality Gate`) antes del despliegue.

## 🎯 Objetivo del Ejercicio

El objetivo es mejorar nuestro pipeline inicial para que no solo despliegue automáticamente, sino que primero **verifique la integridad del código** a través de una prueba simple. Si la prueba falla, el despliegue se detiene, protegiendo así el entorno de producción de posibles errores.

### ¿Qué se aprende y se practica?

Además de reforzar todo lo aprendido en el primer ejercicio, esta práctica se enfoca en:
* **Pipelines Multi-Job:** Construir un workflow con múltiples trabajos (`jobs`) que dependen uno del otro.
* **Dependencias entre Jobs (`needs`):** Aprender a orquestar el orden de ejecución, asegurando que el despliegue solo ocurra si las pruebas son exitosas.
* **Testing Automatizado en CI:** Integrar un script de prueba básico en la fase de Integración Continua (CI), un pilar fundamental de DevOps.
* **Creación de Puertas de Calidad (Quality Gates):** Comprender el concepto de una "red de seguridad" que previene que el código defectuoso llegue a producción.
* **Depuración de Procesos de Git:** Entender la importancia crítica del ciclo `git add` -> `git commit` -> `git push` para que los cambios se reflejen correctamente en el pipeline.

---

## 🛠️ El Flujo de Trabajo (Pipeline con Pruebas) Explicado

Nuestro pipeline mejorado ahora sigue una lógica condicional en sus fases:

1.  **Disparo (Push):** Un desarrollador sube cualquier cambio a la rama `main`.
2.  **Fase de CI - Pruebas:**
    * Se ejecuta el **Job `test`**.
    * Este job corre un script para validar el código.
    * **Si la prueba falla ➔ El pipeline se detiene. FIN DEL PROCESO.**
    * **Si la prueba tiene éxito ➔ Se da luz verde para continuar.**
3.  **Fase de CD - Despliegue:**
    * Gracias al éxito del job anterior, se ejecuta el **Job `deploy`**.
    * Este job toma el código validado y lo publica en GitHub Pages.

---

## 📋 Guía de Implementación Paso a Paso

Aquí se detalla el orden lógico y completo para replicar este proyecto desde cero.

### Fase 1: Preparación en GitHub (Pasos Previos Indispensables)

La configuración inicial es similar, pero la adaptaremos a nuestro nuevo proyecto.

#### **Paso 1.1: Creación del Personal Access Token (PAT)**

**¿Por qué es necesario?** Por seguridad, GitHub ya no permite usar la contraseña de tu cuenta para autenticarte desde la terminal. Un PAT es una "contraseña" específica para aplicaciones, más segura porque puedes limitarle los permisos y revocarla en cualquier momento sin afectar tu cuenta principal.

**Instrucciones:**
> **Nota:** Si ya creaste un PAT en el ejercicio 1 con los permisos `repo` y `workflow`, **puedes reutilizarlo**. No es necesario crear uno nuevo.

1.  Ve a tu cuenta de GitHub → **Settings** → **Developer settings** → **Personal access tokens** → **Tokens (classic)**.
2.  Haz clic en **"Generate new token (classic)"**.
3.  **Note:** Dale un nombre descriptivo, como `WSL Pipeline Access`.
4.  **Expiration:** Selecciona una duración (ej. `30 days`).
5.  **Select scopes (Permisos):** Aquí es donde otorgamos los permisos necesarios. Marca las siguientes dos casillas:
    * **`repo`:** Permite al token interactuar con el código de tus repositorios (clonar, subir, bajar cambios). Es **esencial** para el `git push`.
    * **`workflow`:** Permite al token modificar los archivos de GitHub Actions (los que están en la carpeta `.github/workflows`). Es **obligatorio** para poder subir tu archivo `.yml`.
6.  Haz clic en **"Generate token"**.
7.  **¡ACCIÓN CRÍTICA!** Copia el token (`ghp_...`) y guárdalo en un lugar seguro y temporal. **Nunca más podrás volver a verlo**.

> ⚠️ **Advertencia de Seguridad:** NUNCA publiques tu Personal Access Token ni lo subas a un repositorio de GitHub. Trátalo como una contraseña.

#### **Paso 1.2: Creación del Repсоsitorio en GitHub**
1.  En GitHub, crea un nuevo repositorio público.
2.  Dale un nombre (ej. `pipeline-con-testing`).
3.  **No** lo inicialices con un archivo `README` ni `.gitignore`.

---

### Fase 2: Configuración del Entorno Local (WSL Ubuntu)

Esta fase es idéntica a la del ejercicio anterior.

1.  **Actualizar e Instalar Git:**
    ```bash
    sudo apt update && sudo apt upgrade -y
    sudo apt install git -y
    ```
2.  **Configurar tu identidad en Git:**
    ```bash
    git config --global user.name "Tu Nombre"
    git config --global user.email "tu_email@asociado_a_github.com"
    ```

---

### Fase 3: Creación del Proyecto y Conexión

1.  **Crear el proyecto localmente (incluyendo el script de prueba):**
    ```bash
    mkdir pipeline-con-testing
    cd pipeline-con-testing
    echo "<h1>Hola y Bienvenido a mi sitio!</h1>" > index.html
    mkdir scripts
    echo '#!/bin/bash\nset -e\necho "--- Iniciando prueba de contenido ---"\ngrep -q "Hola" index.html\necho "✅ Prueba exitosa: La palabra '"'"'Hola'"'"' fue encontrada."' > scripts/test-contenido.sh
    chmod +x scripts/test-contenido.sh
    ```
2.  **Inicializar Git y conectar con GitHub:**
    ```bash
    git init -b main
    # Reemplaza la URL con la de tu nuevo repositorio
    git remote add origin [https://github.com/TU_USUARIO/pipeline-con-testing.git](https://github.com/TU_USUARIO/pipeline-con-testing.git)
    ```
3.  **Subir la versión inicial del código:**
    ```bash
    git add .
    git commit -m "feat: Creación del sitio y script de prueba inicial"
    git push -u origin main
    ```
    > Al ejecutar `push`, te pedirá `Username` y `Password`. En la contraseña, **pega el Personal Access Token (PAT)**.

---

### Fase 4: Construcción del Pipeline (GitHub Actions)

1.  **Crear la estructura de carpetas para el workflow:**
    ```bash
    mkdir -p .github/workflows
    ```
2.  **Crear el archivo de definición del pipeline:**
    ```bash
    nano .github/workflows/deploy-con-test.yml
    ```
3.  **Pega el siguiente código YAML en el archivo:**
    ```yaml
    # Nombre del Pipeline que aparecerá en la pestaña "Actions" de GitHub
    name: Desplegar con Pruebas

    # Disparador: Se ejecuta en cada 'push' a la rama 'main'
    on:
      push:
        branches:
          - main

    # Permisos necesarios para que el pipeline pueda interactuar con GitHub Pages
    permissions:
      contents: read
      pages: write
      id-token: write

    # Trabajos (Jobs) que se ejecutarán
    jobs:
      # Job 1: Probar el código
      test:
        name: 🧪 Pruebas de Calidad
        runs-on: ubuntu-latest
        steps:
          - name: Checkout del código
            uses: actions/checkout@v4

          - name: Ejecutar script de prueba
            run: ./scripts/test-contenido.sh

      # Job 2: Desplegar el sitio
      deploy:
        name: 🚀 Despliegue a Producción
        # Esta línea crea la dependencia: 'deploy' necesita que 'test' sea exitoso.
        needs: test
        
        runs-on: ubuntu-latest
        steps:
          - name: Checkout del código
            uses: actions/checkout@v4

          - name: Configurar GitHub Pages
            uses: actions/configure-pages@v5

          - name: Construir el artefacto del sitio
            uses: actions/upload-pages-artifact@v3
            with:
              path: '.'

          - name: Desplegar en GitHub Pages
            id: deployment
            uses: actions/deploy-pages@v4
    ```

4.  **Subir la definición del pipeline al repositorio:**
    ```bash
    git add .
    git commit -m "ci: Añadir workflow con jobs de prueba y despliegue"
    git push
    ```

---

### Fase 5: Activación, Simulación de Fallo y Verificación

1.  **Habilitar GitHub Pages (Paso manual único):**
    * En tu repositorio de GitHub, ve a **Settings** → **Pages**.
    * En la sección "Build and deployment", bajo "Source", selecciona **"GitHub Actions"**.

2.  **Simular un Error (Romper el código a propósito):**
    ```bash
    echo "<h1>Bienvenido a mi sitio! El cambio está roto.</h1>" > index.html
    ```
3.  **Subir el cambio "roto" (¡correctamente!):**
    ```bash
    git add .
    git commit -m "refactor: Romper el sitio para probar el pipeline"
    git push
    ```
    > **Nota Importante:** Si el pipeline no falla, es porque el cambio no se subió. Usa `git status` para verificar y asegúrate de hacer `git add` y `git commit` antes de `git push`.

4.  **Verificar el Fallo Controlado:**
    * Ve a la pestaña **"Actions"**. Verás que el job de `test` falla (❌) y el de `deploy` se cancela. Tu sitio web **no fue actualizado**.

5.  **Arreglar el "Bug" y Desplegar la Versión Correcta:**
    ```bash
    echo "<h1>Hola de nuevo, el sitio ha sido arreglado!</h1>" > index.html
    git add .
    git commit -m "fix: Corregir contenido de la página principal"
    git push
    ```

6.  **¡Visita tu sitio web!**
    * Observa el pipeline terminar exitosamente (✅).
    * La URL pública aparecerá en la sección **Settings** → **Pages**.

---

## ✅ Recomendaciones y Buenas Prácticas

* **Seguridad de Tokens:** Si tu token se filtra, ve inmediatamente a la configuración de GitHub y revócalo. Para proyectos más serios, utiliza **GitHub Secrets** para almacenar variables sensibles.
* **Ramificación (Branching):** En un entorno profesional, nunca se suben cambios directamente a la rama `main`. El flujo de trabajo correcto es:
    1.  Crear una nueva rama (ej. `feature/nuevo-titulo`).
    2.  Hacer los cambios y `push` a esa rama.
    3.  Crear un **Pull Request (PR)** en GitHub para fusionar tu rama con `main`.
    4.  El pipeline se puede configurar para que se ejecute cuando se aprueba el PR, asegurando que el código sea revisado antes de desplegarse.
* **Mensajes de Commit:** Escribe mensajes de commit claros y descriptivos. Ayudan a entender la historia del proyecto.
