#!/usr/bin/env bash
set -euo pipefail

echo "GitHub username (sin @):"
read -r GH_USER

echo "Repository name (se creará/usarará en tu cuenta):"
read -r GH_REPO

if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git no está instalado. Instálalo y vuelve a intentar."
  exit 1
fi

# Si existe gh y el repo no existe, lo creamos público
if command -v gh >/dev/null 2>&1; then
  if ! gh repo view "$GH_USER/$GH_REPO" >/dev/null 2>&1; then
    echo "Creando repo $GH_USER/$GH_REPO con GitHub CLI..."
    gh repo create "$GH_USER/$GH_REPO" --public --confirm
  else
    echo "Repo $GH_USER/$GH_REPO ya existe, continuando..."
  fi
else
  echo "GitHub CLI (gh) no encontrado. Asegúrate de crear el repo manualmente en GitHub si aún no existe."
fi

# Inicializamos git y empujamos
if [ ! -d .git ]; then
  git init
fi
git add .
git commit -m "Initial commit" || true
git branch -M main || true

# Configurar remoto (HTTPS por compatibilidad)
if git remote | grep -q '^origin$'; then
  git remote remove origin
fi
git remote add origin "https://github.com/$GH_USER/$GH_REPO.git"

echo "Subiendo a GitHub..."
git push -u origin main

# Activar Pages si existe gh (no falla si ya estaba activado)
if command -v gh >/dev/null 2>&1; then
  echo "Intentando activar GitHub Pages (branch: main / path: /)..."
  gh api "repos/$GH_USER/$GH_REPO/pages" -X POST -F "source[branch]=main" -F "source[path]=/" || true
  echo "Si Pages no queda activo, ve a Settings → Pages y selecciona Source: main / root."
else
  echo "Ahora ve a Settings → Pages y selecciona Source: main / root para activar tu sitio."
fi

echo
echo "Listo. Cuando Pages esté activo, tu sitio será:"
echo "https://$GH_USER.github.io/$GH_REPO/"
