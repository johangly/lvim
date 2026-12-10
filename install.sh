#!/bin/sh
# Instalador idempotente de LazyVim para Linux.
# Uso: ./install.sh [--lite] [--no-lite] [--user] [--copy] [--force]
set -eu

START_MARK="# >>> lvim NVIM_LITE >>>"
END_MARK="# <<< lvim NVIM_LITE <<<"

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
LOG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}"
LOG_FILE="$LOG_DIR/lvim-install.log"
STAMP=$(date +%Y%m%d-%H%M%S)

LITE=0
PERSIST_LITE=0
REMOVE_LITE=0
USER_INSTALL=0
COPY_CONFIG=0
FORCE=0

PATH="$HOME/.local/bin:/usr/local/bin:${PATH:-}"
export PATH

usage() {
  cat <<'EOF'
Uso: ./install.sh [opciones]

Opciones:
  --lite       Activa NVIM_LITE=1 y lo persiste en los rc del shell.
  --no-lite    Elimina el bloque NVIM_LITE de los rc del shell.
  --user       Instala Neovim en ~/.local (sin tocar /opt).
  --copy       Copia la configuración en ~/.config/nvim en vez de enlazarla.
  --force      Reinstala Neovim aunque la versión ya coincida.
  -h, --help   Muestra esta ayuda.

El modo por defecto instala Neovim en /opt/nvim y /usr/local/bin/nvim
usando sudo. Si no hay permisos, cae automáticamente a ~/.local.
EOF
}

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

warn() {
  echo "AVISO: $*" >&2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --lite)
      LITE=1
      PERSIST_LITE=1
      REMOVE_LITE=0
      ;;
    --no-lite)
      LITE=0
      PERSIST_LITE=0
      REMOVE_LITE=1
      ;;
    --user)
      USER_INSTALL=1
      ;;
    --copy)
      COPY_CONFIG=1
      ;;
    --force)
      FORCE=1
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Opción desconocida: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

# Si el shell ya exporta NVIM_LITE, respetarlo salvo que se pida --no-lite.
if [ "$REMOVE_LITE" -eq 0 ]; then
  case "$(printf '%s' "${NVIM_LITE:-}" | tr '[:upper:]' '[:lower:]')" in
    1 | true | yes) LITE=1 ;;
  esac
fi

[ -f "$SCRIPT_DIR/init.lua" ] || fail "No se encuentra init.lua en $SCRIPT_DIR"
[ -f "$SCRIPT_DIR/lazyvim.json" ] || fail "No se encuentra lazyvim.json en $SCRIPT_DIR"

# No ejecutar el instalador completo con sudo: sudo se usa solo para pasos del sistema.
if [ "$(id -u)" -eq 0 ] && [ -n "${SUDO_USER:-}" ]; then
  fail "Ejecuta ./install.sh como usuario normal, no con sudo."
fi

SUDO=""
if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
elif command -v sudo >/dev/null 2>&1; then
  SUDO="sudo"
elif command -v doas >/dev/null 2>&1; then
  SUDO="doas"
fi

run_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif [ "$SUDO" = "sudo" ]; then
    sudo "$@"
  elif [ "$SUDO" = "doas" ]; then
    doas "$@"
  else
    return 1
  fi
}

can_root() {
  run_root true >/dev/null 2>&1
}

TMP_DIR=$(mktemp -d)
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT
trap 'cleanup; exit 1' HUP INT TERM

# ---------------------------------------------------------------------------
# Gestor de paquetes
# ---------------------------------------------------------------------------
if command -v apt-get >/dev/null 2>&1; then
  PKG=apt
elif command -v dnf >/dev/null 2>&1; then
  PKG=dnf
elif command -v yum >/dev/null 2>&1; then
  PKG=yum
elif command -v pacman >/dev/null 2>&1; then
  PKG=pacman
elif command -v apk >/dev/null 2>&1; then
  PKG=apk
elif command -v zypper >/dev/null 2>&1; then
  PKG=zypper
else
  PKG=none
fi

install_packages() {
  [ "$#" -gt 0 ] || return 0
  case "$PKG" in
    apt)
      run_root apt-get update || return 1
      run_root env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$@" || return 1
      ;;
    dnf)
      if ! run_root dnf install -y "$@"; then
        run_root dnf install -y epel-release || return 1
        run_root dnf install -y "$@" || return 1
      fi
      ;;
    yum)
      if ! run_root yum install -y "$@"; then
        run_root yum install -y epel-release || return 1
        run_root yum install -y "$@" || return 1
      fi
      ;;
    pacman)
      run_root pacman -Sy --needed --noconfirm "$@" || return 1
      ;;
    apk)
      run_root apk add --no-cache "$@" || return 1
      ;;
    zypper)
      run_root zypper --non-interactive install "$@" || return 1
      ;;
    *)
      return 1
      ;;
  esac
}

need_deps=0
for cmd in git curl tar gzip unzip make; do
  command -v "$cmd" >/dev/null 2>&1 || need_deps=1
done
if ! command -v gcc >/dev/null 2>&1 && ! command -v cc >/dev/null 2>&1; then
  need_deps=1
fi
if ! command -v rg >/dev/null 2>&1; then
  need_deps=1
fi
if ! command -v fd >/dev/null 2>&1 && ! command -v fdfind >/dev/null 2>&1; then
  need_deps=1
fi
if [ "$LITE" -eq 0 ]; then
  command -v node >/dev/null 2>&1 || need_deps=1
  command -v npm >/dev/null 2>&1 || need_deps=1
fi

if [ "$need_deps" -eq 1 ]; then
  case "$PKG" in
    apt)
      CORE_DEPS="git curl tar gzip ca-certificates"
      BUILD_DEPS="build-essential"
      SEARCH_DEPS="ripgrep fd-find"
      EXTRA_DEPS="unzip"
      ;;
    dnf | yum)
      CORE_DEPS="git curl tar gzip ca-certificates"
      BUILD_DEPS="gcc gcc-c++ make"
      SEARCH_DEPS="ripgrep fd-find"
      EXTRA_DEPS="unzip"
      ;;
    pacman)
      CORE_DEPS="git curl tar gzip ca-certificates"
      BUILD_DEPS="base-devel"
      SEARCH_DEPS="ripgrep fd"
      EXTRA_DEPS="unzip"
      ;;
    apk)
      CORE_DEPS="git curl tar gzip ca-certificates"
      BUILD_DEPS="build-base"
      SEARCH_DEPS="ripgrep fd"
      EXTRA_DEPS="unzip libgcc"
      ;;
    zypper)
      CORE_DEPS="git curl tar gzip ca-certificates"
      BUILD_DEPS="gcc gcc-c++ make"
      SEARCH_DEPS="ripgrep fd"
      EXTRA_DEPS="unzip"
      ;;
    *)
      fail "No se reconoce el gestor de paquetes. Instala git, curl, tar, gzip, gcc, make, unzip, ripgrep y fd manualmente."
      ;;
  esac

  NODE_DEPS=""
  if [ "$LITE" -eq 0 ]; then
    NODE_DEPS="nodejs npm"
  fi

  echo "==> Instalando dependencias con $PKG..."
  # Listas de paquetes separadas por espacios; el word splitting es intencional.
  # shellcheck disable=SC2086
  if ! install_packages $CORE_DEPS $BUILD_DEPS $SEARCH_DEPS $EXTRA_DEPS $NODE_DEPS; then
    fail "No se pudieron instalar las dependencias. Revisa los repositorios de tu distribución."
  fi
fi

# Debian/Ubuntu instala el binario como fdfind; LazyVim busca fd.
if ! command -v fd >/dev/null 2>&1; then
  if command -v fdfind >/dev/null 2>&1; then
    if can_root; then
      run_root ln -sfn "$(command -v fdfind)" /usr/local/bin/fd || warn "No se pudo enlazar fd en /usr/local/bin."
    else
      mkdir -p "$HOME/.local/bin"
      ln -sfn "$(command -v fdfind)" "$HOME/.local/bin/fd"
    fi
  else
    fail "No se encontró fd/fdfind. Instálalo y vuelve a ejecutar el instalador."
  fi
fi

command -v rg >/dev/null 2>&1 || fail "No se encontró ripgrep (rg). Instálalo y vuelve a ejecutar el instalador."

if [ "$LITE" -eq 0 ] && command -v node >/dev/null 2>&1; then
  node_major=$(node -v 2>/dev/null | sed 's/^v//' | cut -d. -f1)
  if [ -n "$node_major" ] && [ "$node_major" -lt 18 ] 2>/dev/null; then
    warn "Node $(node -v) es antiguo; varios LSPs de Mason requieren Node >= 18."
  fi
fi

# ---------------------------------------------------------------------------
# Neovim
# ---------------------------------------------------------------------------
nvim_version() {
  "$1" --version 2>/dev/null | sed -n '1s/^NVIM v//p'
}

version_ge() {
  awk -v a="$1" -v b="$2" 'BEGIN {
    sub(/^v/, "", a); sub(/-.*/, "", a);
    sub(/^v/, "", b); sub(/-.*/, "", b);
    na = split(a, A, "."); nb = split(b, B, ".");
    for (i = 1; i <= 3; i++) {
      ai = (i <= na) ? A[i] + 0 : 0;
      bi = (i <= nb) ? B[i] + 0 : 0;
      if (ai > bi) exit 0;
      if (ai < bi) exit 1;
    }
    exit 0;
  }'
}

NVIM_BIN=""

install_neovim_alpine() {
  if command -v nvim >/dev/null 2>&1; then
    current=$(nvim_version "$(command -v nvim)")
    if version_ge "$current" "0.11.2"; then
      NVIM_BIN=$(command -v nvim)
      warn "Alpine: se usa Neovim de apk ($current); el binario oficial es glibc y no es nativo en musl."
      return 0
    fi
  fi

  echo "==> Instalando Neovim desde apk..."
  run_root apk add --no-cache neovim || return 1
  NVIM_BIN=$(command -v nvim) || return 1
  current=$(nvim_version "$NVIM_BIN")
  version_ge "$current" "0.11.2" || {
    fail "La versión de Neovim de Alpine ($current) es demasiado antigua; LazyVim requiere >= 0.11.2."
  }
  warn "Alpine: se usa Neovim de apk ($current); el binario oficial es glibc y no es nativo en musl."
}

download_neovim() {
  repo_url=$1
  archive=$2
  rm -rf "$TMP_DIR/nvim-extract"
  mkdir -p "$TMP_DIR/nvim-extract"
  curl -fsSL --retry 3 --connect-timeout 20 -o "$archive" "$repo_url" || return 1
  tar -xzf "$archive" -C "$TMP_DIR/nvim-extract" || return 1
  candidate="$TMP_DIR/nvim-extract/nvim-linux-$arch"
  [ -x "$candidate/bin/nvim" ] || return 1
  "$candidate/bin/nvim" --version >/dev/null 2>&1 || return 1
  printf '%s\n' "$candidate"
}

install_neovim_release() {
  case "$(uname -m)" in
    x86_64 | amd64) arch="x86_64" ;;
    aarch64 | arm64) arch="arm64" ;;
    *)
      fail "Arquitectura no soportada para los binarios oficiales: $(uname -m). En Alpine usa apk; en otras distribuciones instala Neovim manualmente."
      ;;
  esac

  tag=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/neovim/neovim/releases/latest 2>/dev/null | sed 's#.*/tag/##' || true)
  case "$tag" in
    v[0-9]*) ;;
    *) tag="" ;;
  esac
  latest=${tag#v}

  if [ "$USER_INSTALL" -eq 1 ]; then
    prefix="$HOME/.local/opt/nvim"
    bin_dir="$HOME/.local/bin"
    system_prefix=0
  else
    prefix="/opt/nvim"
    bin_dir="/usr/local/bin"
    system_prefix=1
    if [ "$(id -u)" -ne 0 ] && ! can_root; then
      warn "Sin root/sudo; se usará ~/.local/opt/nvim y ~/.local/bin."
      prefix="$HOME/.local/opt/nvim"
      bin_dir="$HOME/.local/bin"
      system_prefix=0
    fi
  fi

  if [ "$FORCE" -eq 0 ] && [ -x "$prefix/bin/nvim" ]; then
    installed=$(nvim_version "$prefix/bin/nvim")
    if [ -n "$latest" ] && version_ge "$installed" "$latest"; then
      NVIM_BIN="$prefix/bin/nvim"
      if [ "$system_prefix" -eq 1 ]; then
        run_root mkdir -p "$bin_dir" || fail "No se pudo crear $bin_dir."
        run_root ln -sfn "$prefix/bin/nvim" "$bin_dir/nvim" || fail "No se pudo enlazar nvim en $bin_dir."
      else
        mkdir -p "$bin_dir" || fail "No se pudo crear $bin_dir."
        ln -sfn "$prefix/bin/nvim" "$bin_dir/nvim" || fail "No se pudo enlazar nvim en $bin_dir."
      fi
      echo "==> Neovim $installed ya instalado en $prefix."
      return 0
    fi
  fi

  echo "==> Descargando la última versión estable de Neovim..."
  archive="$TMP_DIR/nvim.tar.gz"
  if [ -n "$tag" ]; then
    primary="https://github.com/neovim/neovim/releases/download/$tag/nvim-linux-$arch.tar.gz"
    fallback="https://github.com/neovim/neovim-releases/releases/download/$tag/nvim-linux-$arch.tar.gz"
  else
    primary="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.tar.gz"
    fallback="https://github.com/neovim/neovim-releases/releases/latest/download/nvim-linux-$arch.tar.gz"
  fi

  src=""
  if ! src=$(download_neovim "$primary" "$archive"); then
    warn "El binario principal no arranca (posible glibc antigua); probando neovim-releases."
    src=""
    if ! src=$(download_neovim "$fallback" "$archive"); then
      fail "No se pudo instalar Neovim. Prueba el paquete de tu distribución o revisa https://github.com/neovim/neovim-releases"
    fi
  fi

  if [ "$system_prefix" -eq 1 ]; then
    run_root mkdir -p "$(dirname "$prefix")" || fail "No se pudo crear el directorio de instalación."
    if [ -e "$prefix" ]; then
      backup="$prefix.bak.$STAMP"
      run_root mv "$prefix" "$backup" || fail "No se pudo hacer backup de $prefix."
      echo "==> Backup de Neovim anterior: $backup"
    fi
    run_root mv "$src" "$prefix" || fail "No se pudo mover Neovim a $prefix."
    run_root mkdir -p "$bin_dir" || fail "No se pudo crear $bin_dir."
    run_root ln -sfn "$prefix/bin/nvim" "$bin_dir/nvim" || fail "No se pudo enlazar nvim en $bin_dir."
  else
    mkdir -p "$(dirname "$prefix")"
    if [ -e "$prefix" ]; then
      backup="$prefix.bak.$STAMP"
      mv "$prefix" "$backup"
      echo "==> Backup de Neovim anterior: $backup"
    fi
    mv "$src" "$prefix"
    mkdir -p "$bin_dir"
    ln -sfn "$prefix/bin/nvim" "$bin_dir/nvim"
  fi

  NVIM_BIN="$prefix/bin/nvim"
  "$NVIM_BIN" --version >/dev/null 2>&1 || fail "Neovim no arranca después de la instalación."
}

if [ "$PKG" = "apk" ]; then
  install_neovim_alpine || fail "No se pudo instalar Neovim con apk."
else
  install_neovim_release
fi

[ -n "$NVIM_BIN" ] || fail "No se pudo determinar el binario de Neovim."
[ -x "$NVIM_BIN" ] || fail "El binario de Neovim no es ejecutable: $NVIM_BIN"

# ---------------------------------------------------------------------------
# tree-sitter CLI (requerido por nvim-treesitter main)
# ---------------------------------------------------------------------------
tree_sitter_ok() {
  command -v tree-sitter >/dev/null 2>&1 || return 1
  version=$(tree-sitter --version 2>/dev/null | awk 'NR == 1 { print $2 }')
  [ -n "$version" ] && version_ge "$version" "0.26.1"
}

if ! tree_sitter_ok; then
  echo "==> Instalando tree-sitter CLI..."
  if [ "$PKG" = "apk" ]; then
    # Alpine estable puede traer una CLI anterior a 0.26.1. Se extrae solo el
    # ejecutable musl de edge para no arrastrar nodejs/wasi-sdk en modo lite.
    warn "Alpine: extrayendo tree-sitter-cli desde edge."
    mkdir -p "$TMP_DIR/ts-apk" "$TMP_DIR/ts-extract"
    if run_root apk fetch --repository https://dl-cdn.alpinelinux.org/alpine/edge/community \
      --allow-untrusted -o "$TMP_DIR/ts-apk" tree-sitter-cli >/dev/null 2>&1; then
      set -- "$TMP_DIR"/ts-apk/tree-sitter-cli-*.apk
      if [ -f "$1" ] && tar -xzf "$1" -C "$TMP_DIR/ts-extract"; then
        if [ -x "$TMP_DIR/ts-extract/usr/bin/tree-sitter" ]; then
          run_root mkdir -p /usr/local/bin
          run_root cp "$TMP_DIR/ts-extract/usr/bin/tree-sitter" /usr/local/bin/tree-sitter
          run_root chmod 755 /usr/local/bin/tree-sitter
        fi
      fi
    fi

    # Último recurso: paquete de la rama actual (puede instalar nodejs).
    if ! tree_sitter_ok; then
      run_root apk add --no-cache tree-sitter-cli libgcc || warn "No se pudo instalar tree-sitter-cli desde apk."
    fi
  else
    case "$(uname -m)" in
      x86_64 | amd64) ts_arch="x64" ;;
      aarch64 | arm64) ts_arch="arm64" ;;
      *) ts_arch="" ;;
    esac
    if [ -n "$ts_arch" ]; then
      ts_gz="$TMP_DIR/tree-sitter.gz"
      if curl -fsSL --retry 3 --connect-timeout 20 -o "$ts_gz" \
        "https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-$ts_arch.gz"; then
        gzip -dc "$ts_gz" >"$TMP_DIR/tree-sitter"
        chmod 755 "$TMP_DIR/tree-sitter"
        if can_root; then
          run_root cp "$TMP_DIR/tree-sitter" /usr/local/bin/tree-sitter
          run_root chmod 755 /usr/local/bin/tree-sitter
        else
          mkdir -p "$HOME/.local/bin"
          cp "$TMP_DIR/tree-sitter" "$HOME/.local/bin/tree-sitter"
          chmod 755 "$HOME/.local/bin/tree-sitter"
        fi
      else
        warn "No se pudo descargar tree-sitter CLI."
      fi
    fi
  fi
fi

tree_sitter_ok || fail "tree-sitter CLI >= 0.26.1 no está disponible. Instálalo y vuelve a ejecutar el instalador."

# ---------------------------------------------------------------------------
# Configuración
# ---------------------------------------------------------------------------
resolved_config=""
if [ -e "$CONFIG_DIR" ] || [ -L "$CONFIG_DIR" ]; then
  resolved_config=$(readlink -f "$CONFIG_DIR" 2>/dev/null || true)
fi

if [ "$resolved_config" = "$SCRIPT_DIR" ]; then
  echo "==> La configuración ya está enlazada a $SCRIPT_DIR."
else
  mkdir -p "$(dirname "$CONFIG_DIR")"
  if [ -e "$CONFIG_DIR" ] || [ -L "$CONFIG_DIR" ]; then
    backup="$CONFIG_DIR.bak.$STAMP"
    mv "$CONFIG_DIR" "$backup" || fail "No se pudo hacer backup de $CONFIG_DIR."
    echo "==> Backup de configuración anterior: $backup"
  fi

  if [ "$COPY_CONFIG" -eq 1 ]; then
    mkdir -p "$CONFIG_DIR"
    copy_tar="$TMP_DIR/config.tar"
    tar -C "$SCRIPT_DIR" --exclude=.git -cf "$copy_tar" . || fail "No se pudo empaquetar la configuración."
    tar -C "$CONFIG_DIR" -xf "$copy_tar" || fail "No se pudo copiar la configuración."
    echo "==> Configuración copiada en $CONFIG_DIR."
  else
    ln -s "$SCRIPT_DIR" "$CONFIG_DIR" || fail "No se pudo enlazar $CONFIG_DIR."
    echo "==> Configuración enlazada: $CONFIG_DIR -> $SCRIPT_DIR"
  fi
fi

# ---------------------------------------------------------------------------
# NVIM_LITE persistente
# ---------------------------------------------------------------------------
remove_lite_block() {
  file=$1
  tmp="$file.lvim-tmp.$$"
  awk -v start="$START_MARK" -v end="$END_MARK" '
    $0 == start { skip = 1; next }
    $0 == end { skip = 0; next }
    !skip { print }
  ' "$file" >"$tmp" || return 1
  cat "$tmp" >"$file"
  rm -f "$tmp"
}

add_lite_block() {
  file=$1
  [ -f "$file" ] || return 0
  if grep -qF "$START_MARK" "$file" && grep -qF "export NVIM_LITE=1" "$file"; then
    return 0
  fi
  cp -p "$file" "$file.bak.$STAMP" || return 1
  remove_lite_block "$file" || return 1
  {
    printf '\n%s\n' "$START_MARK"
    printf 'export NVIM_LITE=1\n'
    printf '%s\n' "$END_MARK"
  } >>"$file"
}

if [ "$PERSIST_LITE" -eq 1 ] || [ "$REMOVE_LITE" -eq 1 ]; then
  rc_found=0
  for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
    [ -f "$rc" ] || continue
    rc_found=1
    if [ "$PERSIST_LITE" -eq 1 ]; then
      add_lite_block "$rc" || warn "No se pudo actualizar $rc."
    elif grep -qF "$START_MARK" "$rc"; then
      cp -p "$rc" "$rc.bak.$STAMP" || warn "No se pudo hacer backup de $rc."
      remove_lite_block "$rc" || warn "No se pudo limpiar $rc."
    fi
  done
  if [ "$rc_found" -eq 0 ]; then
    if [ "$PERSIST_LITE" -eq 1 ]; then
      touch "$HOME/.profile" || warn "No se pudo crear ~/.profile."
      add_lite_block "$HOME/.profile" || warn "No se pudo persistir NVIM_LITE en ~/.profile."
    fi
  fi
fi

# ---------------------------------------------------------------------------
# Sincronización de plugins
# ---------------------------------------------------------------------------
mkdir -p "$LOG_DIR"
: >"$LOG_FILE"

run_with_timeout() {
  seconds=$1
  shift
  if command -v timeout >/dev/null 2>&1; then
    timeout "$seconds" "$@"
  else
    "$@"
  fi
}

sync_once() {
  if [ "$LITE" -eq 1 ]; then
    run_with_timeout 300 env NVIM_LITE=1 "$NVIM_BIN" --headless "+Lazy! sync" +qa
  else
    run_with_timeout 300 "$NVIM_BIN" --headless "+Lazy! sync" +qa
  fi
}

echo "==> Sincronizando plugins con LazyVim (puede tardar un poco)..."
i=1
while [ "$i" -le 2 ]; do
  if ! sync_once >>"$LOG_FILE" 2>&1; then
    echo "--- Últimas líneas del log ---" >&2
    tail -n 40 "$LOG_FILE" >&2 || true
    fail "Lazy sync falló. Revisa $LOG_FILE"
  fi
  i=$((i + 1))
done

# Preinstala parsers de Treesitter. El resto se puede instalar con :TSInstall.
PARSERS="bash c diff dockerfile html javascript jsdoc json json5 lua luadoc luap markdown markdown_inline printf python query regex toml tsx typescript vim vimdoc xml yaml"
{
  printf 'local langs = {\n'
  for parser in $PARSERS; do
    printf '  "%s",\n' "$parser"
  done
  cat <<'LUA'
}
local ok, ts = pcall(require, "nvim-treesitter")
if not ok then
  io.stderr:write("No se pudo cargar nvim-treesitter: " .. tostring(ts) .. "\n")
  os.exit(1)
end
local installed_ok, install_err = pcall(function()
  ts.install(langs):wait(300000)
end)
if not installed_ok then
  io.stderr:write("Error instalando parsers: " .. tostring(install_err) .. "\n")
  os.exit(1)
end
LUA
} >"$TMP_DIR/parsers.lua"

echo "==> Preinstalando parsers de Treesitter..."
if [ "$LITE" -eq 1 ]; then
  parser_sync() {
    run_with_timeout 420 env NVIM_LITE=1 "$NVIM_BIN" --headless "+Lazy! load nvim-treesitter" "+luafile $TMP_DIR/parsers.lua" +qa
  }
else
  parser_sync() {
    run_with_timeout 420 "$NVIM_BIN" --headless "+Lazy! load nvim-treesitter" "+luafile $TMP_DIR/parsers.lua" +qa
  }
fi
if ! parser_sync >>"$LOG_FILE" 2>&1; then
  warn "No se pudieron preinstalar todos los parsers; se instalarán al abrir Neovim (revisa $LOG_FILE)."
fi

# ---------------------------------------------------------------------------
# Resumen
# ---------------------------------------------------------------------------
echo
echo "Instalación completada."
echo "  Neovim: $NVIM_BIN ($("$NVIM_BIN" --version | head -n 1))"
echo "  Config: $CONFIG_DIR"
if [ "$LITE" -eq 1 ]; then
  echo "  Modo:   lite (sin Mason/LSP automáticos)"
else
  echo "  Modo:   completo (Mason instalará LSPs al abrir el primer archivo)"
fi
echo "  Log:    $LOG_FILE"
echo
echo "Abre Neovim con: nvim"
echo "Primeros pasos: :Lazy  |  :Mason (modo completo)  |  :checkhealth"
if [ "$PERSIST_LITE" -eq 1 ]; then
  echo "Recarga tu shell o abre una sesión nueva para aplicar NVIM_LITE=1."
fi
