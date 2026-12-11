# lvim

Configuración personal de **LazyVim** pensada para trabajar igual de cómodo en un portátil que por SSH en un VPS Linux. Incluye navegación rápida con Harpoon, Neo-tree, terminales flotantes, Lazygit/Lazydocker, Treesitter, Catppuccin y un panel de IA con CodeCompanion.

El repositorio está preparado para clonarlo en un servidor nuevo y dejar Neovim operativo con un solo comando.

## Características

- LazyVim con extras para Docker, YAML, JSON, Markdown y TOML, más `editor.neo-tree` para que `<leader>e` use Neo-tree.
- Modo ligero `NVIM_LITE=1` para VPS pequeños: sin instalación automática de LSPs pesados.
- Harpoon v2 con marcas persistentes y salto rápido a archivos clave.
- Neo-tree mostrando dotfiles por defecto (`.env`, `.github`, `.gitignore`, etc.).
- Lazygit integrado con Snacks y Lazydocker en ventana flotante.
- CodeCompanion preparado para OpenRouter (por defecto), Anthropic, OpenAI y Ollama.
- Catppuccin Mocha, transparencia opcional y fallback ASCII sin Nerd Font.
- Portapapeles OSC 52 para copiar por SSH al portapapeles del equipo local.
- Guardado con `Ctrl+s` y guardado automático opcional.
- Instalador POSIX `install.sh` para Ubuntu/Debian, Fedora/RHEL, Arch, Alpine y openSUSE.

## Requisitos

- Linux x86_64 o arm64.
- `git`, `curl` y conexión a Internet.
- `sudo` para la instalación en `/opt` y para instalar paquetes del sistema. Si no hay sudo, el instalador puede usar `--user`.
- Neovim >= 0.11.2 (LazyVim). El instalador descarga la última estable.
- Un compilador C para Treesitter (`gcc`/`build-base`). El instalador lo instala.

## Instalación rápida

```sh
git clone https://github.com/johangly/lvim.git ~/git/lvim && ~/git/lvim/install.sh
```

Modo ligero para un VPS:

```sh
git clone https://github.com/johangly/lvim.git ~/git/lvim && ~/git/lvim/install.sh --lite
```

También puedes clonarlo y ejecutarlo por separado:

```sh
git clone https://github.com/johangly/lvim.git ~/git/lvim
cd ~/git/lvim
./install.sh
```

### Qué hace `install.sh`

1. Detecta el gestor de paquetes (`apt`, `dnf`, `yum`, `pacman`, `apk` o `zypper`).
2. Instala dependencias: `git`, `curl`, `tar`, `gzip`, compilador C, `ripgrep`, `fd`, `unzip` y, en modo completo, Node/npm.
3. Instala la última versión estable de Neovim en `/opt/nvim` y enlaza `/usr/local/bin/nvim`.
   - Si no hay permisos, usa `~/.local/opt/nvim` y `~/.local/bin/nvim`.
   - En Alpine usa `apk` porque los binarios oficiales son glibc y no son nativos en musl.
4. Instala `tree-sitter` CLI >= 0.26.1 (en Alpine extrae el binario musl de `edge/community` si el paquete estable es antiguo).
5. Hace backup de `~/.config/nvim` si ya existe y enlaza este repositorio.
6. Ejecuta `Lazy! sync` dos veces para descargar todos los plugins.
7. Preinstala los parsers de Treesitter.
8. Con `--lite`, persiste `NVIM_LITE=1` en `~/.bashrc`, `~/.zshrc` y `~/.profile` (si no existe ninguno, crea `~/.profile`).

El log de instalación queda en `~/.cache/lvim-install.log`.

> **Tiempo:** en modo `--lite` suele completarse en 1–2 minutos con buena red y un VPS razonable; en redes muy rápidas puede acercarse a un minuto. En modo completo, los plugins y parsers también tardan, y Mason instalará los LSPs en segundo plano al abrir el primer archivo.

### Opciones

| Opción | Descripción |
|---|---|
| `--lite` | Activa y persiste `NVIM_LITE=1`. |
| `--no-lite` | Elimina el bloque `NVIM_LITE` de los rc del shell. |
| `--user` | Fuerza instalación de Neovim en `~/.local`. |
| `--copy` | Copia la configuración en vez de enlazarla. Con `--copy`, un `git pull` no actualiza `~/.config/nvim`; vuelve a ejecutar el instalador. |
| `--force` | Reinstala Neovim aunque la versión coincida. |
| `-h`, `--help` | Muestra la ayuda. |

> No ejecutes `sudo ./install.sh`. El script pide sudo solo para los pasos que lo necesitan.

## Estructura

```text
lvim/
├── init.lua
├── lazyvim.json
├── install.sh
├── README.md
├── .gitignore
├── .neoconf.json
├── stylua.toml
└── lua/
    ├── config/
    │   ├── lazy.lua
    │   ├── options.lua
    │   ├── keymaps.lua
    │   ├── autocmds.lua
    │   └── lite.lua
    └── plugins/
        ├── colorscheme.lua
        ├── ui.lua
        ├── devops.lua
        ├── ai.lua
        └── lite.lua
```

`lazy-lock.json` se genera en la primera instalación. Se recomienda commitearlo para reproducir exactamente las versiones de los plugins.

## Atajos principales

`<leader>` es la barra espaciadora.

> Guía extendida con flujos de trabajo, Neo-tree, Harpoon, LSP, Git, IA y solución de problemas: [GUIA.md](GUIA.md).

### Navegación y ventanas

| Atajo | Acción |
|---|---|
| `<leader>e` | Abrir/cerrar Neo-tree en la raíz |
| `<leader>ff` | Buscar archivos |
| `<leader>sg` | Buscar texto en el proyecto (live grep) |
| `<leader>\|` | Split vertical |
| `<leader>-` | Split horizontal |
| `Ctrl+h/j/k/l` | Moverse entre paneles |
| `Ctrl+flechas` | Redimensionar el panel activo |
| `<leader>w=` | Igualar tamaños de paneles |
| `<C-s>` | Guardar archivo |

### Harpoon

| Atajo | Acción |
|---|---|
| `<leader>a` | Añadir el archivo actual a Harpoon |
| `<leader>h` | Abrir el menú rápido de Harpoon |
| `<leader>1` … `<leader>4` | Saltar al archivo marcado 1–4 |

Dentro del menú de Harpoon: `Enter` abre, `<C-v>` abre en split vertical, `<C-x>` en horizontal, `<C-t>` en pestaña y `q`/`Esc` cierra.

### Terminales y DevOps

| Atajo | Acción |
|---|---|
| `<leader>ft` | Terminal flotante en la raíz del proyecto |
| `<leader>fT` | Terminal flotante en el directorio actual |
| `<leader>gg` | Lazygit en la raíz del repositorio |
| `<leader>gG` | Lazygit en el directorio actual |
| `<leader>ld` | Lazydocker en ventana flotante (si está instalado) |

`lazygit` y `lazydocker` no se instalan automáticamente. Si no están en el `PATH`, el atajo muestra un aviso. Puedes instalarlos desde:

- <https://github.com/jesseduffield/lazygit#installation>
- <https://github.com/jesseduffield/lazydocker#installation>

### IA

| Atajo | Acción |
|---|---|
| `<leader>ic` | Abrir/cerrar el chat de CodeCompanion |
| `<leader>ia` | Paleta de acciones IA (normal o selección visual) |
| `<leader>is` | Añadir la selección visual al chat actual |
| `<leader>ii` | Edición inline con un prompt |

Dentro del chat: `<C-s>` envía, `<C-c>` cierra, `q` detiene la respuesta y `ga` cambia de adaptador/modelo.

### LSP y formato

| Atajo | Acción |
|---|---|
| `gd` | Ir a definición |
| `gr` | Referencias |
| `K` | Documentación flotante |
| `<leader>ca` | Acciones de código |
| `<leader>cf` | Formatear archivo |

En modo `--lite` estas funciones solo están disponibles si el servidor o formateador ya existe en el `PATH`.

## Configurar la IA

CodeCompanion usa **OpenRouter** por defecto. Añade la clave en tu shell (`~/.bashrc`, `~/.zshrc` o el rc que uses):

```sh
export OPENROUTER_API_KEY="sk-or-..."
```

Reinicia el shell y Neovim. Después puedes abrir el chat con `<leader>ic`.

### Cambiar de proveedor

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

`NVIM_AI_MODEL` es opcional. Si no se indica, se usa el modelo por defecto del adaptador. También puedes elegir adaptador y modelo en una conversación concreta:

```vim
:CodeCompanionChat adapter=openrouter model=anthropic/claude-sonnet-4.5
```

Verifica la integración con:

```vim
:checkhealth codecompanion
```

Nunca guardes claves reales en el repositorio. `.gitignore` excluye `.env` y variantes.

## Variables de entorno

| Variable | Efecto |
|---|---|
| `NVIM_LITE=1` | Desactiva Mason y la instalación automática de LSPs pesados. |
| `NVIM_TRANSPARENT=1` | Fondo transparente en Catppuccin. |
| `NVIM_NERD_FONT=0` | Iconos ASCII y sin dependencia de Nerd Font. |
| `NVIM_AUTOSAVE=1` | Guarda automáticamente al salir de insert o perder foco. |
| `NVIM_AI_PROVIDER` | `openrouter`, `anthropic`, `openai` u `ollama`. |
| `NVIM_AI_MODEL` | Modelo concreto del proveedor. |
| `OPENROUTER_API_KEY` | Clave de OpenRouter. |
| `ANTHROPIC_API_KEY` | Clave de Anthropic. |
| `OPENAI_API_KEY` | Clave de OpenAI. |
| `OLLAMA_HOST` | URL de Ollama (por defecto `http://localhost:11434`). |

Ejemplos:

```sh
NVIM_TRANSPARENT=1 nvim
NVIM_NERD_FONT=0 nvim
NVIM_AUTOSAVE=1 nvim
```

## Modo lite

`NVIM_LITE=1` está pensado para VPS con poca RAM/CPU:

- Desactiva `mason.nvim` y `mason-lspconfig.nvim`.
- No instala Node/npm ni servidores LSP.
- No descarga el binario de `markdown-preview.nvim`.
- Mantiene Treesitter, Snacks picker, Neo-tree, Catppuccin, Harpoon, CodeCompanion y las terminales.
- Los formateadores/linters que ya estén en el `PATH` siguen funcionando.

Para activarlo de forma persistente:

```sh
./install.sh --lite
```

O solo para una sesión:

```sh
NVIM_LITE=1 nvim
```

Para desactivarlo:

```sh
./install.sh --no-lite
# o simplemente: NVIM_LITE=0 nvim
```

Los cambios en `NVIM_LITE` requieren reiniciar Neovim.

## Portapapeles por SSH (OSC 52)

En SSH, la configuración usa OSC 52 automáticamente si el terminal lo soporta. Esto permite copiar texto en Neovim y pegarlo en tu equipo local.

Si usas tmux, añade a `~/.tmux.conf`:

```tmux
set -g set-clipboard on
set -g allow-passthrough on
```

Y recarga tmux:

```sh
tmux source-file ~/.tmux.conf
```

En local, si no hay `wl-copy`, `xclip` o `xsel`, también se usa OSC 52. Si `Ctrl+s` congela la terminal, ejecuta `stty -ixon` o añádelo a tu rc.

## Nerd Fonts

Por defecto se asume que la terminal tiene una Nerd Font. Si estás en una terminal remota sin ella:

```sh
NVIM_NERD_FONT=0 nvim
```

`mini.icons` pasa a modo ASCII. Algunos glifos internos de LazyVim pueden seguir siendo Nerd Font; para una experiencia completa instala una fuente como JetBrainsMono Nerd Font en tu equipo local.

## Actualizar

```sh
cd ~/git/lvim
git pull
nvim --headless "+Lazy! sync" +qa
```

Después abre Neovim y revisa `:Lazy`, `:Mason` y `:checkhealth`. Si usas `lazy-lock.json`, commitéalo después de comprobar que todo funciona.

La configuración se enlaza por defecto:

```text
~/.config/nvim -> ~/git/lvim
```

Puedes editar los archivos directamente en el repositorio y versionarlos con Git.

## Alpine Linux

Los binarios oficiales de Neovim son glibc y no funcionan de forma nativa en Alpine (musl). En Alpine, `install.sh` usa `apk add neovim` y avisa de la versión instalada.

- Alpine 3.23/edge: Neovim 0.11.7+/0.12.x, compatible con LazyVim.
- Alpine 3.22 o anterior: la versión de Neovim puede ser demasiado antigua (< 0.11.2). Actualiza Alpine o instala una versión más reciente manualmente.
- El CLI `tree-sitter` de Alpine puede ser anterior a 0.26.1. En ese caso el instalador extrae solo el ejecutable musl de `tree-sitter-cli` desde el repositorio `edge/community`; no actualiza el resto del sistema.
- Algunos servidores LSP que instala Mason son binarios glibc. En Alpine pueden no arrancar; en ese caso usa el paquete del sistema o ejecuta Neovim en modo `--lite`.

## RHEL / glibc antigua

Si el binario oficial no arranca por una glibc demasiado antigua, el instalador prueba automáticamente los builds de `neovim/neovim-releases`. Si tampoco funcionan, usa el paquete de tu distribución o compila Neovim desde fuente.

## Solución de problemas

**`Lazy sync` falla**

Revisa el log:

```sh
tail -n 100 ~/.cache/lvim-install.log
```

Comprueba que `git`, `curl`, `rg` y `fd` están en el `PATH`.

**Treesitter no resalta**

```sh
tree-sitter --version   # >= 0.26.1
gcc --version
:checkhealth nvim-treesitter
:TSInstall lua yaml dockerfile
```

**No aparecen los LSPs en modo lite**

Es lo esperado. Arranca sin modo lite:

```sh
NVIM_LITE=0 nvim
```

y usa `:Mason` para instalar servidores.

**El primer arranque tarda**

En modo completo, Mason instala los LSPs al abrir el primer archivo. Es normal. En modo lite no ocurre.

**Los LSPs de Node no arrancan**

Comprueba `node -v`. Varios servidores de Mason requieren Node >= 18. En Ubuntu/RHEL antiguos puede ser necesario instalar Node 18+ (NodeSource, nvm o el módulo de tu distribución).

**No copia al portapapeles por SSH**

Comprueba que tu terminal soporta OSC 52, que tmux tiene `set-clipboard on` y que no estás dentro de otra sesión que filtre la secuencia.

**`fd` no encontrado en Debian/Ubuntu**

El instalador crea el enlace `fd -> fdfind`. Si no lo hizo, ejecuta:

```sh
sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
```

## Seguridad

- No se incluyen claves ni credenciales.
- `.gitignore` excluye `.env`, `.env.*` y overrides locales.
- El instalador no ejecuta `git init`, `git add`, `git commit` ni `git push`.
- Revisa siempre `install.sh` antes de ejecutarlo en un servidor de producción.

## Créditos

Basado en [LazyVim](https://github.com/LazyVim/LazyVim), [lazy.nvim](https://github.com/folke/lazy.nvim), [Catppuccin](https://github.com/catppuccin/nvim), [Harpoon](https://github.com/ThePrimeagen/harpoon), [Neo-tree](https://github.com/nvim-neo-tree/neo-tree.nvim) y [CodeCompanion](https://github.com/olimorris/codecompanion.nvim).
