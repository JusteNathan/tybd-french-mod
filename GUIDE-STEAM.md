# Traduction française — Thank You Bus Driver

[FR] Traduction complète du jeu en français. Installation en 2 minutes, désinstallation propre, aucun fichier du jeu n'est modifié.

**Téléchargement :** [LIEN DU MOD — à coller ici]

---

## Ce que contient le mod

Trois fichiers, à placer dans le dossier `Content/Paks` du jeu :

- `ThankYouBusDriver_French_P.pak`
- `ThankYouBusDriver_French_P.utoc`
- `ThankYouBusDriver_French_P.ucas`

Le mod ne remplace rien : il ajoute des fichiers. Supprimez-les et le jeu revient en anglais.

---

## Installation — Windows (recommandé)

1. Décompressez l'archive du mod dans un dossier, par exemple `Documents\TYBD-FR`.
2. Fermez Thank You Bus Driver s'il est ouvert.
3. Double-cliquez sur **`Traduction-Francaise.bat`**.
4. Le script détecte tout seul le dossier du jeu. Tapez **`1`** puis **Entrée** pour installer.
5. Lancez le jeu. Les textes sont en français.

« Traduction française installée dans : ... » = c'est bon.

### Installation manuelle (si le script échoue)

1. Dans Steam : clic droit sur **Thank You Bus Driver** → **Gérer** → **Parcourir les fichiers locaux**.
2. Ouvrez `ThankYouBusDriver` puis `Content` puis `Paks`.
3. Copiez-y les trois fichiers `ThankYouBusDriver_French_P.*`.
4. Lancez le jeu.

### Le jeu est sur un autre disque ?

Le script lit les bibliothèques Steam et trouve le jeu où qu'il soit. S'il ne le trouve pas, lancez :

```
Traduction-Francaise.bat install --path "D:\SteamLibrary\steamapps\common\Thank You Bus Driver\ThankYouBusDriver\Content\Paks"
```

---

## Installation — Linux / Steam Deck

1. Décompressez l'archive du mod.
2. Ouvrez un terminal dans ce dossier.
3. Fermez le jeu, puis lancez :

```
bash Traduction-Francaise.sh
```

4. Tapez **`1`** puis **Entrée** pour installer.
5. Lancez le jeu. Les textes sont en français.

### Sans menu

```
bash Traduction-Francaise.sh install
bash Traduction-Francaise.sh uninstall
bash Traduction-Francaise.sh status
```

Le script détecte Steam (`~/.steam`, `~/.local/share/Steam`, Flatpak, `/media`, `/mnt`). Sinon :

```
bash Traduction-Francaise.sh install --path "/chemin/.../ThankYouBusDriver/Content/Paks"
```

---

## Désinstaller

Relancez le script et choisissez **`2`** (Désinstaller). Il supprime les trois fichiers du mod. Le jeu revient en anglais.

Ou en ligne de commande : `install --path` remplacé par `uninstall`.

---

## Vérifier l'installation

Choisissez **`3`** (État) dans le menu. Le script affiche pour chaque fichier :

- `installe (identique au mod)` — tout va bien.
- `absent` — le mod n'est pas installé.
- `present mais different du mod` — une mise à jour Steam a changé le jeu. Le mod doit être reconstruit : signalez-le sur la page du mod.

---

## Problèmes fréquents

**Le jeu reste en anglais**
- Le jeu était-il fermé pendant l'installation ? Fermez-le et recommencez.
- Vérifiez que les trois fichiers sont dans `ThankYouBusDriver/Content/Paks` (pas dans le dossier `Paks` d'un autre jeu).
- Choisissez **`3`** (État) pour voir ce que le script voit.

**« Le mod espagnol est installé dans ce dossier »**
- Les deux mods ne peuvent pas cohabiter. Supprimez les fichiers `ThankYouBusDriver_Spanish_*` du dossier `Paks`, puis relancez l'installation.

**« Le jeu est lancé »**
- Fermez complètement le jeu (vérifiez avec le Gestionnaire des tâches / `pgrep` sous Linux) et relancez le script.

**« Jeu introuvable automatiquement »**
- Passez le dossier `Paks` à la main avec `--path "chemin complet"`.

---

## Bon à savoir

- Aucun fichier original du jeu n'est modifié.
- Le mod est en français uniquement dans le jeu ; il ne change rien d'autre.
- Après une grosse mise à jour Steam, vérifiez l'état avec l'option 3.
- Le dossier `mod` peut être copié tel quel de Windows vers Linux et inversement (mêmes fichiers).

---

## Signaler un problème

Indiquez : Windows ou Linux, votre version du jeu (après mise à jour ?), l'écran où la traduction manque, et le texte exact affiché en anglais. Avec ça, la correction est rapide.
