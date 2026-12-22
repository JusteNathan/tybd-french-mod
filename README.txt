Thank You Bus Driver - traduction francaise
============================================

Contenu :
  mod/ThankYouBusDriver_French_P.pak
  mod/ThankYouBusDriver_French_P.utoc
  mod/ThankYouBusDriver_French_P.ucas   <- les 3 fichiers du mod (a copier dans Content/Paks)
  Traduction-Francaise.sh               <- lanceur Linux (menu : installer, desinstaller, etat)
  Traduction-Francaise.bat              <- lanceur Windows (menu : installer, desinstaller, etat)
  Traduction-Francaise.ps1              <- script appele par le .bat

Le lanceur trouve le dossier du jeu tout seul, copie les 3 fichiers du mod
dans ThankYouBusDriver/Content/Paks, et sait aussi les retirer.

LINUX
  Dans un terminal, depuis ce dossier :
    bash Traduction-Francaise.sh
  Menu : 1 Installer, 2 Desinstaller, 3 Etat. Le script s'arrete apres l'action.

  Sans menu (ligne de commande) :
    bash Traduction-Francaise.sh install
    bash Traduction-Francaise.sh uninstall
    bash Traduction-Francaise.sh status
  Si le jeu n'est pas detecte, ajoute le dossier Paks :
    bash Traduction-Francaise.sh install --path "/chemin/.../ThankYouBusDriver/Content/Paks"

WINDOWS
  Double-clic sur Traduction-Francaise.bat -> menu (1 Installer, 2 Desinstaller, 3 Etat).
  En ligne de commande :
    Traduction-Francaise.bat install
    Traduction-Francaise.bat uninstall
    Traduction-Francaise.bat status
    Traduction-Francaise.bat install --path "D:\SteamLibrary\steamapps\common\Thank You Bus Driver\ThankYouBusDriver\Content\Paks"

Guide complet (a copier dans un guide Steam) : GUIDE-STEAM.md

REGLES
  - Fermer le jeu avant d'installer ou de desinstaller.
  - Ne pas installer le mod espagnol (ThankYouBusDriver_Spanish_*) en meme temps.
  - Desinstaller = supprimer les 3 fichiers ThankYouBusDriver_French_P.* du dossier Paks.
    Le jeu revient a l'anglais ; aucun fichier original du jeu n'est modifie.
  - Apres une mise a jour Steam du jeu, relancer "Etat" : s'il indique
    "different du mod", la traduction peut etre partielle et le mod doit etre reconstruit.
  - Le dossier "mod" peut etre copie tel quel sur Windows (meme fichiers).
