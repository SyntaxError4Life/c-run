Commande `c-run` similaire à `go run` pour lancer un code `.c` avec les arguments de `gcc` **sans** laisser de traces.

Installation/update :
```bash
source <(curl -fsSL https://raw.githubusercontent.com/SyntaxError4Life/c-run/refs/heads/main/install.sh)
```

Suppresion :
```bash
sed -i '/# >>> c-run setup >>>/,/# <<< c-run setup <<</d' ~/.bashrc && unset -f c-run
```

Ne fait que **bashrc** pour le moment et qu'**un seul** fichier à la fois ! 

---

### Pour configurer le bouton de lancement dans VScode/VScodium :

1. Installez l'extension [code-runner](https://open-vsx.org/vscode/item?itemName=formulahendry.code-runner)
2. Faites `ctrl + ,` pour rentrer dans les paramètres
3. Cliquez sur le bouton pour accéder à la config, le `settings.json` de l'app
4. Mettez ceci à la fin :
```json
}
    "code-runner.runInTerminal": true,
    "code-runner.executorMap": {
        "c": "cd $dir && c-run $fileName"
    },
}
```
Et vous pourrez lancer un fichier C comme vous lancez un python !!