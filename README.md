# tutorIA

*[English version](README.en.md)*

Herramientas para usar la IA **sin que piense por ti**.

Es fácil pedirle a la IA que resuelva la tarea, sentir que entendiste y no haber aprendido nada. tutorIA cambia cómo responde Claude (y otros chats) para que el razonamiento lo hagas tú: pistas en vez de respuestas, revisiones que no te arruinan el ejercicio, y fricción a propósito en los cursos que de verdad quieres aprender. La IA es una herramienta, y para usarla bien hay que saber hacer el trabajo.

## Qué trae

| Herramienta | Para qué | Dónde funciona |
|---|---|---|
| **Tutor** | Te enseña con preguntas y pistas. Nunca escribe el código ni la respuesta de tu tarea real. En un tema nuevo te da fuentes verificadas (Wikipedia + un clásico del área). Al final escribes tú tus notas, y la siguiente sesión empieza con un quiz sobre ellas. | Claude Code, Claude.ai, ChatGPT, Gemini |
| **check** | Árbitro para código que escribiste tú. Le pides un nivel y no dice más: 0 veredicto (funciona / no funciona), 1 ubicación, 2 pista, 3 explicación, 4 arreglo. Solo sube de nivel cuando tú lo pides. | Claude Code, Claude.ai, ChatGPT, Gemini |
| **Ship** | Para proyectos reales. Tú escribes el núcleo; Claude escribe las partes genéricas, pero solo después de que demuestres que las entiendes. La fricción depende de cuánto falta para la fecha límite en `CORE.md`, y cada pregunta que te saltas queda anotada en `DEBT.md`. | Solo Claude Code |
| **Modo aprendizaje** | Lo activas por curso con una línea en su `CLAUDE.md`. Ahí Claude enseña en vez de hacer, aunque le pidas "solo hazlo". Un hook impide que Claude quite esa línea: solo tú puedes. | Solo Claude Code |

**¿Cuál uso?** ¿Quieres entender un tema o resolver una tarea de la escuela? **Tutor**. ¿Ya lo escribiste y quieres saber si está bien sin que te lo resuelvan? **check**. ¿Estás construyendo algo de verdad, con fecha de entrega? **Ship**. ¿Quieres que un curso entero sea "sin atajos"? **Modo aprendizaje**.

## Claude Code

Necesitas [Claude Code](https://code.claude.com/docs), `git`, `bash` y `jq`.

```bash
git clone https://github.com/hownioni/tutor-ia.git
cd tutor-ia
./install.sh
```

`jq`: Arch `sudo pacman -S jq` · Debian/Ubuntu `sudo apt install jq` · macOS `brew install jq` · Windows `winget install jqlang.jq`.

El instalador copia los archivos a `~/.claude/` y agrega el hook a `~/.claude/settings.json` sin tocar lo demás. Antes de reemplazar un archivo tuyo, guarda una copia `.bak`. Puedes ejecutarlo varias veces sin problema.

**Uso:**

- **Tutor o Ship:** escribe `/config` y elige el estilo de salida (*Output style*). Aplica desde el siguiente mensaje.
- **check:** `/check 0 archivo.c`, `/check 2 src/`, etc. Sin nivel, es el 0. Di "siguiente" o "nivel 2" para subir.
- **Modo aprendizaje:** en el `CLAUDE.md` de la carpeta del curso, agrega:
  ```
  @~/.claude/learning-mode.md
  ```
  Si quieres poder elegir "tutor o solo hazlo" cada vez, agrega también `learning-override: allowed`. Sin esa línea, "solo hazlo" solo te dice en qué archivo y línea mirar.

**Actualizar:** `git pull && ./install.sh`. Los archivos que no modificaste se reemplazan sin preguntar; los que sí modificaste se guardan como `.bak` antes.

**Desinstalar:** `./install.sh --uninstall`. Quita los archivos (menos los que modificaste) y el hook.

### Windows

Funciona con **Git Bash** ([Git for Windows](https://git-scm.com/downloads/win)), que Claude Code ya usa para sus hooks. Instala `jq` con `winget install jqlang.jq`, abre Git Bash y sigue los pasos de arriba. **Todavía no está probado en Windows**: si lo pruebas, cuéntanos cómo te fue en un issue.

## Chats (Claude.ai, ChatGPT, Gemini)

Tutor y check también vienen como *skills* para chats, en español e inglés. Descarga el `.zip` que quieras:

| | Español | English |
|---|---|---|
| Tutor | [es-tutor.zip](https://github.com/hownioni/tutor-ia/raw/main/dist/es-tutor.zip) | [en-tutor.zip](https://github.com/hownioni/tutor-ia/raw/main/dist/en-tutor.zip) |
| check | [es-check.zip](https://github.com/hownioni/tutor-ia/raw/main/dist/es-check.zip) | [en-check.zip](https://github.com/hownioni/tutor-ia/raw/main/dist/en-check.zip) |

O copia el texto directamente: [chat/es/](chat/es/) · [chat/en/](chat/en/).

**Claude.ai** (todos los planes, incluido el gratuito):
1. Activa *Ejecución de código y creación de archivos* en Configuración → Capacidades. Las skills la necesitan.
2. Sube el `.zip` en Personalizar → Skills y actívala.
3. Una skill se activa cuando Claude ve que aplica. Para que Tutor esté **siempre** activo, mejor crea un Proyecto y pega el texto de `SKILL.md` (sin el bloque de arriba entre `---`) en las instrucciones del proyecto.

**ChatGPT:** en planes personales (Free, Go, Plus, Pro) no se pueden subir skills; eso es solo para Business, Enterprise y Edu. Crea un **Proyecto**, abre ••• → Configuración del proyecto, y pega el texto de `SKILL.md` (sin el bloque entre `---`) en *Instrucciones*. Funciona en el plan gratuito. Las instrucciones personalizadas generales son muy cortas en Free y Go (1,500 caracteres), así que no alcanzan.

**Gemini:** Personalizar → Skills → Crear. Puedes subir la carpeta (web y app de Mac) o elegir *Crear manualmente* y pegar el nombre, la descripción y las instrucciones. Úsala escribiendo `/tutor` o `/check`, o deja que Gemini la active sola. (Las Gems desaparecen el 17 de diciembre de 2026; las skills las reemplazan).

**Notas en los chats:** el chat no guarda archivos por ti. Al terminar una sesión de Tutor, escribes tu resumen y te lo devuelve con fecha para que lo pegues en tus notas. La próxima vez, pega tus notas al inicio y empieza con un quiz.

## Límites (honestamente)

- **En los chats todo depende de ti.** Nada impide que abras otro chat y pidas la respuesta. tutorIA quita la tentación del camino; no la prohíbe.
- **El hook de Claude Code es una heurística.** Bloquea los intentos obvios de editar tus líneas de modo aprendizaje o tu fecha límite, no todos los posibles.
- Las instrucciones que lee Claude están en inglés a propósito (las sigue igual de bien y hay una sola versión que mantener). Claude te responde en tu idioma.

## Licencia

[MIT](LICENSE)
