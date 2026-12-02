#!/bin/bash

MARKER_START="# >>> c-run setup >>>"
MARKER_END="# <<< c-run setup <<<"

# Détecte le fichier rc du shell courant
if [ -n "$ZSH_VERSION" ]; then
    RC_FILE="$HOME/.zshrc"
elif [ -n "$BASH_VERSION" ]; then
    RC_FILE="$HOME/.bashrc"
else
    RC_FILE="$HOME/.bashrc"
fi

# Crée le fichier rc s'il n'existe pas
touch "$RC_FILE"

# Supprime l'ancienne version de la fonction si elle existe
if grep -q "$MARKER_START" "$RC_FILE"; then
    sed -i "/$MARKER_START/,/$MARKER_END/d" "$RC_FILE"
fi

# Ajoute la fonction à la fin du fichier rc
cat >> "$RC_FILE" << 'EOF'
# >>> c-run setup >>>
c-run() {
    if [ -z "$1" ]; then
        echo "c-run: erreur: nom de fichier manquant" >&2
        return 1
    fi

    local source_file="$1"
    shift
    local exec_file
    exec_file=$(mktemp)

    trap 'rm -f "$exec_file"' INT

    gcc -Wall -Wextra -Wstrict-prototypes -Werror -std=c17 "$source_file" -o "$exec_file" "$@"
    local gcc_status=$?

    if [ $gcc_status -ne 0 ]; then
        echo "--- c-run: la compilation a échoué (gcc a retourné le code $gcc_status) ---" >&2
        rm -f "$exec_file"
        trap - INT
        return $gcc_status
    fi

    "$exec_file"
    local exec_status=$?

    rm -f "$exec_file"
    trap - INT

    return $exec_status
}
# <<< c-run setup <<<
EOF

# Recharge le fichier rc dans le shell courant
source "$RC_FILE"

# Utilise 'return' au lieu de 'exit' pour ne pas fermer le terminal de l'utilisateur
# si le script est sourcé. Si le script est exécuté normalement (sh install.sh), 
# le 'return' va simplement ignorer l'erreur silencieusement.
return 0 2>/dev/null || exit 0