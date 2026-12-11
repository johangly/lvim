# Guía de uso de lvim

Guía práctica de los atajos y flujos de trabajo de esta configuración. No pretende sustituir a `:help`; está pensada para tener a mano lo que más se usa.

- `<leader>` es la **barra espaciadora**.
- `<localleader>` es `\`.
- Pulsa `<leader>` y espera un momento para que **which-key** muestre las opciones disponibles.
- La configuración vive en `~/.config/nvim` (por defecto es un symlink a este repositorio).

---

## 1. Lo esencial en 30 segundos

| Atajo | Acción |
|---|---|
| `i` / `a` | Entrar en modo inserción antes / después del cursor |
| `Esc` | Volver a modo normal |
| `:w` o `Ctrl+s` | Guardar |
| `:q` | Cerrar ventana |
| `:wq` o `:x` | Guardar y cerrar |
| `:qa` / `:qa!` | Cerrar todo / cerrar sin guardar |
| `u` / `Ctrl+r` | Deshacer / rehacer |
| `/texto` + `Enter` | Buscar |
| `n` / `N` | Siguiente / anterior resultado |
| `gg` / `G` | Ir al principio / final del archivo |
| `0` / `$` | Inicio / final de la línea |
| `w` / `b` | Siguiente / anterior palabra |
| `yy` / `dd` / `p` | Copiar línea / cortar línea / pegar |
| `V` | Selección por líneas |
| `gcc` | Comentar línea |
| `gc` en visual | Comentar selección |

Si vienes de VS Code, lo importante es interiorizar que **no se guarda con `Ctrl+s` estando en modo inserción**: el atajo guarda y vuelve a modo normal.

---

## 2. Mapa de prefijos

| Prefijo | Para qué sirve |
|---|---|
| `<leader>f` | Archivos, búsqueda de archivos y terminal |
| `<leader>s` | Buscar texto, símbolos, diagnósticos, keymaps |
| `<leader>b` | Buffers |
| `<leader>g` | Git, Lazygit y GitHub |
| `<leader>c` | Código, LSP, formato y acciones |
| `<leader>u` | Toggles de interfaz y utilidades |
| `<leader>q` | Salir y sesiones |
| `<leader>w` | Ventanas y zoom |
| `<leader><tab>` | Pestañas |
| `<leader>i` | IA |
| `<leader>x` | Quickfix y location list |
| `<leader>l` | Gestor de plugins Lazy |

---

## 3. Archivos y búsqueda

### Snacks picker

| Atajo | Acción |
|---|---|
| `<leader>ff` | Buscar archivos en la raíz del proyecto |
| `<leader>fF` | Buscar archivos en el directorio actual |
| `<leader>fg` | Archivos trackeados por Git |
| `<leader>fr` | Archivos recientes |
| `<leader>fR` | Recientes del directorio actual |
| `<leader>fp` | Proyectos |
| `<leader>fb` | Buffers abiertos |
| `<leader>fB` | Buffers, incluidos ocultos |
| `<leader>,` | Buffers (atajo corto) |
| `<leader>:` | Historial de comandos |
| `<leader>fc` | Archivos de configuración de Neovim |
| `<leader>sg` | Buscar texto en el proyecto (live grep) |
| `<leader>sG` | Buscar texto en el directorio actual |
| `<leader>sw` | Buscar la palabra o selección visual |
| `<leader>sW` | Igual, pero en el directorio actual |
| `<leader>sd` | Diagnósticos del proyecto |
| `<leader>sD` | Diagnósticos del buffer |
| `<leader>ss` | Símbolos del archivo (LSP) |
| `<leader>sS` | Símbolos del workspace (LSP) |
| `<leader>sk` | Buscar atajos de teclado |
| `<leader>sh` | Páginas de ayuda |
| `<leader>sr` | Buscar y reemplazar en varios archivos (grug-far) |
| `<leader>sR` | Reanudar la última búsqueda |
| `<leader>su` | Undotree |
| `<leader>st` | Comentarios TODO/FIXME |
| `<leader>sT` | Todo / Fix / Fixme |
| `<leader>sj` | Lista de saltos |
| `<leader>sm` | Marcas |
| `<leader>sq` | Quickfix |
| `<leader>sl` | Location list |

Dentro del picker: escribe para filtrar, `Enter` abre, `Esc` cierra. Los controles concretos aparecen en la barra inferior y con `?` cuando el picker los ofrece.

### Búsqueda clásica de Vim

| Atajo | Acción |
|---|---|
| `/texto` | Buscar hacia delante |
| `?texto` | Buscar hacia atrás |
| `n` / `N` | Siguiente / anterior |
| `*` | Buscar la palabra bajo el cursor |
| `:%s/viejo/nuevo/g` | Reemplazar en todo el archivo |
| `:%s/viejo/nuevo/gc` | Reemplazar pidiendo confirmación |
| `:noh` | Quitar el resaltado de búsqueda |
| `<leader>ur` | Redibujar y quitar resaltado |

### Reemplazo en varios archivos

`<leader>sr` abre **grug-far**, un panel para buscar y reemplazar en todo el proyecto. Rellena los campos de búsqueda, reemplazo y filtro de archivos, revisa los resultados y aplica los cambios desde el propio panel.

También puedes abrirlo con:

```vim
:GrugFar
:GrugFarWithin
```

---

## 4. Neo-tree

| Atajo | Acción |
|---|---|
| `<leader>e` | Abrir/cerrar Neo-tree en la raíz del proyecto |
| `<leader>fe` | Igual, desde el prefijo de archivos |
| `<leader>E` | Abrir/cerrar en el directorio actual |
| `<leader>ge` | Explorador de estado Git |
| `<leader>be` | Explorador de buffers |

Los dotfiles están visibles por defecto: `.env`, `.github`, `.gitignore`, `docker-compose.yml`, etc. El árbol también muestra archivos ignorados por Git.

Dentro de Neo-tree:

| Tecla | Acción |
|---|---|
| `l` / `Enter` | Abrir archivo o directorio |
| `h` | Cerrar directorio |
| `H` | Mostrar/ocultar archivos ocultos |
| `a` | Crear archivo/directorio |
| `d` | Borrar |
| `r` | Renombrar |
| `y` | Copiar al portapapeles de Neo-tree |
| `x` | Cortar |
| `p` | Pegar |
| `c` | Copiar |
| `m` | Mover |
| `Y` | Copiar la ruta completa |
| `O` | Abrir con la aplicación del sistema |
| `P` | Previsualizar |
| `q` | Cerrar Neo-tree |
| `?` | Mostrar ayuda |

---

## 5. Harpoon: los archivos que siempre abres

Harpoon está pensado para tener 2–4 archivos clave a un keystroke: `docker-compose.yml`, `.env`, `nginx.conf`, un `Makefile`, etc.

| Atajo | Acción |
|---|---|
| `<leader>a` | Añadir el archivo actual a Harpoon |
| `<leader>h` | Abrir el menú rápido |
| `<leader>1` | Ir al archivo marcado 1 |
| `<leader>2` | Ir al archivo marcado 2 |
| `<leader>3` | Ir al archivo marcado 3 |
| `<leader>4` | Ir al archivo marcado 4 |

Flujo típico:

1. Abre `docker-compose.yml`.
2. Pulsa `<leader>a`.
3. Abre `.env`.
4. Pulsa `<leader>a`.
5. Abre `nginx.conf`.
6. Pulsa `<leader>a`.
7. A partir de ahí, `<leader>1`, `<leader>2` y `<leader>3` te llevan directo.

Dentro del menú de Harpoon: `Enter` abre, `<C-v>` abre en split vertical, `<C-x>` en horizontal, `<C-t>` en pestaña y `q`/`Esc` cierra.

---

## 6. Ventanas, splits y terminal

| Atajo | Acción |
|---|---|
| `<leader>\|` | Split vertical |
| `<leader>-` | Split horizontal |
| `Ctrl+h` | Ir al panel izquierdo |
| `Ctrl+j` | Ir al panel inferior |
| `Ctrl+k` | Ir al panel superior |
| `Ctrl+l` | Ir al panel derecho |
| `Ctrl+flechas` | Redimensionar el panel activo |
| `<leader>w=` | Igualar tamaños |
| `<leader>wd` | Cerrar panel |
| `<leader>wm` | Zoom del panel actual |
| `<leader>uz` | Modo zen |
| `<leader>ft` | Terminal flotante en la raíz del proyecto |
| `<leader>fT` | Terminal flotante en el directorio actual |
| `Ctrl+/` | Abrir/enfocar la terminal |

En la terminal de Snacks:

- `Esc Esc` vuelve a modo normal.
- `i` vuelve a modo inserción.
- `q` oculta la terminal (según el estilo de Snacks).
- `<leader>ft` la vuelve a mostrar.

Si `Ctrl+s` congela la terminal, ejecuta `stty -ixon` o añádelo a tu rc.

---

## 7. Buffers y pestañas

| Atajo | Acción |
|---|---|
| `Shift+h` / `Shift+l` | Buffer anterior / siguiente |
| `[b` / `]b` | Buffer anterior / siguiente |
| `<leader>bb` | Cambiar al buffer anterior |
| `<leader>bd` | Cerrar buffer |
| `<leader>bo` | Cerrar los demás buffers |
| `<leader>bi` | Cerrar buffers invisibles |
| `<leader>bD` | Cerrar buffer y ventana |
| `<leader>bj` | Elegir buffer por letra (bufferline) |
| `<leader>bp` | Fijar/desfijar buffer |
| `<leader><tab><tab>` | Nueva pestaña |
| `<leader><tab>]` / `<leader><tab>[` | Siguiente / anterior pestaña |
| `<leader><tab>d` | Cerrar pestaña |
| `<leader><tab>o` | Cerrar las demás pestañas |
| `<leader><tab>f` / `<leader><tab>l` | Primera / última pestaña |

### Sesiones

| Atajo | Acción |
|---|---|
| `<leader>qs` | Restaurar sesión |
| `<leader>qS` | Elegir sesión |
| `<leader>ql` | Restaurar la última sesión |
| `<leader>qd` | No guardar la sesión actual |
| `<leader>qq` | Salir de Neovim |

---

## 8. LSP: navegar y editar código

Disponible en modo completo. En `NVIM_LITE=1` solo funciona si el servidor ya está instalado en el sistema.

| Atajo | Acción |
|---|---|
| `gd` | Ir a definición |
| `gD` | Ir a declaración |
| `gr` | Referencias |
| `gI` | Implementaciones |
| `gy` | Definición de tipo |
| `K` | Documentación flotante |
| `gK` | Ayuda de firma |
| `Ctrl+k` en inserción | Ayuda de firma |
| `<leader>ca` | Acciones de código |
| `<leader>cr` | Renombrar símbolo |
| `<leader>cR` | Renombrar archivo |
| `<leader>cA` | Source action |
| `<leader>co` | Organizar imports |
| `<leader>cf` | Formatear archivo o selección |
| `<leader>cd` | Diagnóstico de la línea |
| `<leader>cl` | Información del LSP |
| `]d` / `[d` | Siguiente / anterior diagnóstico |
| `]e` / `[e` | Siguiente / anterior error |
| `]w` / `[w` | Siguiente / anterior warning |
| `]]` / `[[` | Siguiente / anterior referencia |
| `<leader>ss` | Símbolos del archivo |
| `<leader>sS` | Símbolos del workspace |

En modo lite, si necesitas LSP real:

```sh
NVIM_LITE=0 nvim
```

y luego instala los servidores con `:Mason`.

---

## 9. Git y DevOps

### Git con Gitsigns

| Atajo | Acción |
|---|---|
| `]h` / `[h` | Siguiente / anterior hunk |
| `]H` / `[H` | Último / primer hunk |
| `<leader>ghs` | Stage hunk (normal o visual) |
| `<leader>ghr` | Reset hunk |
| `<leader>ghS` | Stage buffer |
| `<leader>ghu` | Deshacer stage del hunk |
| `<leader>ghR` | Reset buffer |
| `<leader>ghp` | Previsualizar hunk inline |
| `<leader>ghb` | Blame de la línea |
| `<leader>ghB` | Blame del buffer |
| `<leader>ghd` | Diff del archivo |
| `<leader>ghD` | Diff contra `~` |
| `ih` en visual/operador | Seleccionar hunk |

### Git con picker

| Atajo | Acción |
|---|---|
| `<leader>gs` | Git status |
| `<leader>gd` | Git diff (hunks) |
| `<leader>gD` | Git diff contra origin |
| `<leader>gl` | Git log del repo |
| `<leader>gL` | Git log del directorio actual |
| `<leader>gb` | Git blame de la línea |
| `<leader>gf` | Historial del archivo |
| `<leader>gS` | Git stash |
| `<leader>gB` | Abrir en el navegador |
| `<leader>gY` | Copiar URL del archivo/línea |

### Lazygit y Lazydocker

| Atajo | Acción |
|---|---|
| `<leader>gg` | Lazygit en la raíz del repositorio |
| `<leader>gG` | Lazygit en el directorio actual |
| `<leader>ld` | Lazydocker en ventana flotante |

Si `lazygit` o `lazydocker` no están en el `PATH`, el atajo muestra un aviso. No se instalan automáticamente.

### Flujo DevOps típico

1. `<leader>e` para abrir Neo-tree y ver `docker-compose.yml`, `.env`, `nginx.conf`, etc.
2. `<leader>a` para marcar los archivos que estás tocando.
3. `<leader>ft` para abrir una terminal flotante y ejecutar `docker compose up -d`.
4. `<leader>ld` para revisar contenedores con Lazydocker.
5. `<leader>gg` para revisar el diff y hacer commit con Lazygit.
6. `<leader>ca` / `<leader>cf` para acciones LSP y formateo.

---

## 10. IA con CodeCompanion

| Atajo | Acción |
|---|---|
| `<leader>ic` | Abrir/cerrar el chat de IA |
| `<leader>ia` | Paleta de acciones IA (normal o visual) |
| `<leader>is` | Añadir la selección visual al chat |
| `<leader>ii` | Edición inline con un prompt |

Dentro del chat:

| Tecla | Acción |
|---|---|
| `<C-s>` / `Enter` | Enviar mensaje |
| `<C-c>` | Cerrar chat |
| `q` | Detener la respuesta actual |
| `ga` | Cambiar adaptador/modelo |
| `?` | Ver todos los keymaps del chat |
| `gc` | Insertar un bloque de código |
| `gr` | Regenerar respuesta |
| `gx` | Limpiar mensajes |
| `gy` | Copiar el último bloque de código |

### Configurar la API key

OpenRouter es el proveedor por defecto:

```sh
export OPENROUTER_API_KEY="sk-or-..."
```

Alternativas:

```sh
# Anthropic
export NVIM_AI_PROVIDER="anthropic"
export ANTHROPIC_API_KEY="sk-ant-..."

# OpenAI
export NVIM_AI_PROVIDER="openai"
export OPENAI_API_KEY="sk-..."

# Ollama local
export NVIM_AI_PROVIDER="ollama"
export NVIM_AI_MODEL="qwen2.5-coder:7b"
export OLLAMA_HOST="http://127.0.0.1:11434"
```

Para cambiar de proveedor en una conversación concreta:

```vim
:CodeCompanionChat adapter=openrouter model=anthropic/claude-sonnet-4.5
:CodeCompanionChat adapter=ollama model=qwen2.5-coder:7b
```

Comprueba la instalación con:

```vim
:checkhealth codecompanion
```

---

## 11. Toggles y utilidades

| Atajo | Acción |
|---|---|
| `<leader>uf` | Autoformato global |
| `<leader>uF` | Autoformato del buffer |
| `<leader>us` | Corrector ortográfico |
| `<leader>uw` | Ajuste de línea |
| `<leader>uL` | Números relativos |
| `<leader>ud` | Diagnósticos |
| `<leader>ul` | Números de línea |
| `<leader>uT` | Treesitter |
| `<leader>uA` | Tabline |
| `<leader>uh` | Inlay hints |
| `<leader>ub` | Fondo claro/oscuro |
| `<leader>uD` | Modo dim |
| `<leader>ua` | Animaciones |
| `<leader>ug` | Guías de indentación |
| `<leader>uS` | Scroll |
| `<leader>uz` | Zen |
| `<leader>uZ` / `<leader>wm` | Zoom |
| `<leader>ur` | Redibujar / limpiar búsqueda |
| `<leader>ui` | Inspeccionar posición |
| `<leader>uI` | Inspeccionar árbol de Treesitter |

### Quickfix y location list

| Atajo | Acción |
|---|---|
| `<leader>xq` | Abrir/cerrar quickfix |
| `<leader>xl` | Abrir/cerrar location list |
| `]q` / `[q` | Siguiente / anterior quickfix |

### Lazy y Mason

| Comando / atajo | Acción |
|---|---|
| `<leader>l` | Abrir `:Lazy` |
| `:Lazy` | Gestor de plugins |
| `:LazyExtras` | Activar/desactivar extras de LazyVim |
| `:Lazy sync` | Instalar/actualizar plugins |
| `:Mason` | Gestor de LSPs, linters y formatters (modo completo) |
| `<leader>cm` | Abrir Mason (modo completo) |
| `:checkhealth` | Diagnóstico general |
| `:TSInstall lenguaje` | Instalar un parser de Treesitter |
| `:TSUpdate` | Actualizar parsers |

---

## 12. Configuración y variables

| Variable | Efecto |
|---|---|
| `NVIM_LITE=1` | Sin Mason/LSPs automáticos; ideal para VPS pequeños |
| `NVIM_TRANSPARENT=1` | Fondo transparente |
| `NVIM_NERD_FONT=0` | Iconos ASCII, sin Nerd Font |
| `NVIM_AUTOSAVE=1` | Guardado automático al salir de insert o perder foco |
| `NVIM_AI_PROVIDER` | `openrouter`, `anthropic`, `openai` u `ollama` |
| `NVIM_AI_MODEL` | Modelo concreto del proveedor |

Ejemplos:

```sh
NVIM_LITE=1 nvim
NVIM_TRANSPARENT=1 nvim
NVIM_NERD_FONT=0 nvim
NVIM_AUTOSAVE=1 nvim
```

### Portapapeles por SSH

La configuración usa OSC 52 automáticamente en SSH. Si usas tmux:

```tmux
set -g set-clipboard on
set -g allow-passthrough on
```

Recarga tmux:

```sh
tmux source-file ~/.tmux.conf
```

---

## 13. Comandos útiles

```vim
:edit archivo          " abrir archivo
:enew                  " archivo nuevo
:bd                    " cerrar buffer
:vsplit archivo        " split vertical
:split archivo         " split horizontal
:term                  " terminal
:Lazy                  " plugins
:LazyExtras            " extras
:Mason                 " LSPs y herramientas
:checkhealth           " salud de Neovim
:CodeCompanionChat     " chat IA
:CodeCompanion         " edición inline
```

Para ejecutar comandos de shell sin salir de Neovim:

```vim
:!docker compose ps
:!git status
```

---

## 14. Problemas frecuentes

**`Ctrl+s` congela la terminal**

Es el control de flujo XON/XOFF del terminal. Solución:

```sh
stty -ixon
```

**No aparecen los LSPs**

Puede que estés en `NVIM_LITE=1`. Arranca con `NVIM_LITE=0 nvim` y usa `:Mason`.

**El primer arranque en modo completo tarda**

Mason instala los LSPs al abrir el primer archivo. Es normal. En modo lite no ocurre.

**No copia al portapapeles por SSH**

Comprueba que el terminal soporta OSC 52 y que tmux tiene `set-clipboard on`.

**Treesitter no resalta**

Comprueba:

```sh
tree-sitter --version   # >= 0.26.1
gcc --version
```

Y ejecuta:

```vim
:checkhealth nvim-treesitter
:TSInstall lua yaml dockerfile
```

**`fd` no encontrado en Debian/Ubuntu**

El instalador crea el enlace `fd -> fdfind`. Si no lo hizo:

```sh
sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
```

---

## 15. Chuleta rápida

```text
<leader>e          Neo-tree
<leader>ff         buscar archivos
<leader>sg         buscar texto
<leader>a          Harpoon: añadir archivo
<leader>h          Harpoon: menú
<leader>1..4       Harpoon: ir al archivo
<leader>| / -      split vertical / horizontal
Ctrl+h/j/k/l       moverse entre paneles
Ctrl+flechas       redimensionar
<leader>w=         igualar paneles
<leader>ft         terminal flotante
<leader>gg         Lazygit
<leader>ld         Lazydocker
<leader>ic         chat IA
<leader>ia         acciones IA
<leader>is         enviar selección al chat
<leader>ii         IA inline
<C-s>              guardar
gd / gr / K        LSP: definición / referencias / ayuda
<leader>ca         acciones de código
<leader>cf         formatear
<leader>cd         diagnóstico de línea
]d / [d            siguiente / anterior diagnóstico
]h / [h            siguiente / anterior hunk
<leader>ghs        stage hunk
<leader>gs         git status
<leader>qs         restaurar sesión
<leader>qq         salir
```
