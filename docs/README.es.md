# FreeLLMAPI Connect — Guía en español

[⬆ Volver arriba](../README.md) · [English](README.en.md) · [Русский](README.ru.md)

<div align="center">

# FreeLLMAPI Connect

**Instalador de un doble clic que conecta [FreeLLMAPI](https://github.com/tashfeenahmed/freellmapi) con [OpenCode](https://opencode.ai) y [DeepSeek Harness](https://github.com/deepseek-ai/DeepSeek-Harness).**

</div>

---

## Qué es

FreeLLMAPI es un router local que pone muchos proveedores gratuitos de LLM detrás de un solo
punto de acceso compatible con OpenAI (`http://127.0.0.1:31415/v1`). OpenCode y DeepSeek
Harness hablan el protocolo de OpenAI, así que pueden usarlo — **si alguien les conecta el
proveedor.**

Esto es exactamente lo que hace esta herramienta. Es un instalador pequeño de Windows que:

- **comprueba** lo que ya tienes e **instala** lo que falta, sin preguntar;
- **arranca** el servidor local de FreeLLMAPI;
- **registra** el proveedor `freellmapi` dentro de OpenCode y de DeepSeek Harness;
- **verifica** que una petición real entra y responde.

No contiene **ningún dato personal**: ni nombres de usuario, ni rutas de equipos, ni claves.

## Qué comprueba e instala

| # | Dependencia | Para qué | Cómo se instala si falta | Origen |
|---|---|---|---|---|
| 1 | **Node.js** | Ejecuta el servidor de FreeLLMAPI y pnpm | `winget install OpenJS.NodeJS.LTS` | https://nodejs.org |
| 2 | **pnpm** | Instala OpenCode y compila el servidor | `corepack enable` (viene con Node.js) | https://pnpm.io |
| 3 | **Git** | Clona el repositorio de FreeLLMAPI si hace falta | `winget install Git.Git` | https://git-scm.com |
| 4 | **OpenCode** | Agente de código que usará el proveedor | `pnpm install -g opencode-ai` | https://opencode.ai |
| 5 | **DeepSeek Harness** | Harness de agentes que usará el proveedor | winget y luego el instalador oficial | https://github.com/deepseek-ai/DeepSeek-Harness |
| 6 | **FreeLLMAPI** | El router de modelos | winget, el ZIP del release de GitHub y luego el repo | https://github.com/tashfeenahmed/freellmapi |

Si una herramienta ya está instalada, no se toca (solo se comprueba). Todo el proceso es
idempotente: puedes hacer doble clic tantas veces como quieras.

## Idioma

La primera línea indica el idioma detectado del sistema:

- `Idioma del sistema: español` → todo el proceso en español;
- `Язык системы: русский` → todo el proceso en ruso;
- `System language: English` → todo el proceso en inglés.

Se detecta con la configuración regional de Windows (`Get-UICulture`).

## Paso a paso

1. Descarga el ZIP de la página de **Releases** y descomprímelo donde quieras.
2. Haz doble clic en **`Arrancar-FreeLLMAPI.cmd`**.
3. La ventana va mostrando, sección a sección:

   ```
   FreeLLMAPI Connect
     Idioma del sistema: español

   == Node.js            [OK] Node.js v22.x
   == pnpm               [OK] pnpm en ...
   == Git                [OK] Git en ...
   == OpenCode           [OK] OpenCode en ...
   == DeepSeek Harness   [OK] DeepSeek Harness en ...
   == FreeLLMAPI         [OK] FreeLLMAPI en ...
   == Puerto: 31415      [OK] API en http://127.0.0.1:31415/v1
   == Clave unificada    [OK] Clave unificada encontrada (...)
   == OpenCode: proveedor freellmapi      [OK] Provider escrito en ...
   == DeepSeek Harness: ruta freellmapi   [OK] Ruta freellmapi escrito en ...
   == Prueba de la API   [OK] API responde: <modelo> -> 'listo'
   ```

4. Cuando el resumen diga **FreeLLMAPI está VIVO en http://127.0.0.1:31415/v1**, abre tu herramienta:

   - **OpenCode:** elige el proveedor **FreeLLMAPI (gratis)** → modelo **auto**.
   - **DeepSeek Harness:** elige **FreeLLMAPI (gratis)** → modelo **FreeLLMAPI Auto (rota solo)**.

5. El panel del router está en **http://127.0.0.1:31415** (navegador).

## Controles manuales

| Tarea | Comando |
|---|---|
| Ejecutar desde una terminal | `powershell -NoProfile -ExecutionPolicy Bypass -File FreeLLMAPI-Connect.ps1` |
| Ejecutar sin esperar tecla | `powershell -NoProfile -ExecutionPolicy Bypass -File FreeLLMAPI-Connect.ps1 -SinEspera` |
| Arranque automático al iniciar sesión | copia `Start-FreeLLMAPI.vbs` en `Win+R` → `shell:startup` |
| Probar la API a mano | `Probar-FreeLLMAPI.mjs` (incluido en el ZIP) o `curl http://127.0.0.1:31415/api/health` |

## Ficheros de configuración que toca

| Qué | Dónde (en el perfil del usuario actual) |
|---|---|
| Proveedor `freellmapi` de OpenCode | `%USERPROFILE%\.config\opencode\opencode.json` |
| Ruta `freellmapi` de DeepSeek Harness | `%USERPROFILE%\.dsh\profiles\desktop\cordis.patch.yml` |
| Credencial de DeepSeek Harness | `%USERPROFILE%\.dsh\.credentials.yaml` → `FREELLMAPI_API_KEY` |

Cada fichero se respalda antes como `<fichero>.bak-freellmapi-<fecha>`.

La clave de API **no la escribe este repositorio**: se lee al ejecutar de la base local de
FreeLLMAPI, `%APPDATA%\FreeLLMAPI\freeapi.db`, tabla `settings`, clave `unified_api_key`.

## Preguntas frecuentes

**Apago el ordenador y lo enciendo de nuevo, ¿qué hago?**
La configuración del proveedor se queda guardada. Solo hay que volver a arrancar el servidor
de FreeLLMAPI: doble clic en `Arrancar-FreeLLMAPI.cmd`, o deja `Start-FreeLLMAPI.vbs` en la
carpeta Inicio para que lo haga solo al iniciar sesión.

**¿Hace falta una clave de OpenAI?**
No. FreeLLMAPI responde desde el primer minuto con algunos proveedores sin clave. Para volumen
y velocidad de verdad, regístrate gratis (Google AI Studio, Groq, Cerebras, OpenRouter…) y pega
las claves en el panel de FreeLLMAPI → página Keys.

**¿Qué hace `auto`?**
Es el modelo-router de FreeLLMAPI: elige un modelo/proveedor disponible y salta al siguiente si
uno está limitado o caído — esa es la rotación automática.

**¿Es verdad lo de "10.100 millones de tokens al mes"?**
Es la afirmación de marketing de FreeLLMAPI, no verificada por este proyecto. Solo se alcanza
apilando las 87 cuentas gratuitas de proveedores.

**¿Por qué no se usa el `.exe` de escritorio?**
Es una app de bandeja en Electron y puede no dejar ningún servidor en segundo plano. Esta
herramienta arranca el servidor compilado (`server/dist/index.js`) o clona y compila el
repositorio, que es lo que realmente sirve `/v1`.

## Créditos

Todo el trabajo de terceros es de sus autores. Ver la tabla de créditos del
[README principal](../README.md#credits-and-third-party-software) y la licencia de cada
proyecto. Este repositorio es MIT.

## Licencia

MIT — ver [LICENSE](../LICENSE).
