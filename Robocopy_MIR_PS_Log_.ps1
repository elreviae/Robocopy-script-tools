<# 
FR : Script PowerShell pour copier des dossiers, sous-dossiers et fichiers 
de "source" vers "destination" en utilisant la commande "robocopy" avec sortie de log.

NOTE : Version utilisant l'option /MIR pour une copie en mode MIRoir.
------------------------
EN : PowerShell script to copy folders, subfolders and files from "source" to "destination" using the "robocopy" command with log output.

NOTE : Version using the /MIR option for a MIRror-mode copy.

Maxime DES TOUCHES - Update 2026 | https://github.com/elreviae ------------
#>

#Requires -RunAsAdministrator

# Source et destination sans antislash final (ex: "\\SRV-NAME-01\Shared-Folder" ou "D:\MY-FOLDER\DATA")
$source = "\\SRV-NAME-01\Shared-Folder"
$destination = "\\SRV-NAME-02\Shared-Folder"

# Sécurité critique : vérifier que la source est accessible avant d'appliquer /MIR (évite d'effacer la destination)
if (!(Test-Path $source)) {
    Write-Error "Erreur critique : Le chemin source '$source' est inaccessible. Arrêt du script."
    exit 1
}

# Timestamp pour le nom du fichier
$timeStamp = $(Get-Date -format dd-MM-yyyy-HHmm)

# Chemin fichier de log
$logFile = "$PSScriptRoot\RobocopyLog_MIR_$timeStamp.txt"  # $PSScriptRoot pointe vers le répertoire du script

# Créer le dossier de log si nécessaire
if (!(Test-Path (Split-Path $logFile))) {
    New-Item -ItemType Directory -Path (Split-Path $logFile) -Force | Out-Null
}

# Exécuter robocopy avec les options suivantes :
# /MIR : Met en MIRoir une arborescence. Si un fichier est créé sur la source il va être copié vers la cible. Si un fichier est supprimé sur la source, il le sera également sur la cible.
# /SEC : Permet de migrer les droits NTFS
# /ZB : Utilise le mode de redémarrage réseau et bascule en mode sauvegarde (SeBackupPrivilege) si l'accès est refusé
# /R:3 : Nombre de tentatives en cas d'échec (3 tentatives)
# /W:5 : Temps d'attente entre tentatives (5 secondes)
# /LOG: : Spécifie le fichier de log
# /NP : Ne pas afficher la progression (utile pour les logs)

robocopy "$source" "$destination" /MIR /SEC /ZB /R:3 /W:5 /LOG:"$logFile" /NP

# Vérification du code de retour Robocopy (>= 8 indique une erreur)
if ($LASTEXITCODE -ge 8) {
    Write-Warning "Synchronisation miroir terminée avec des erreurs (Code : $LASTEXITCODE). Vérifiez le log : $logFile"
    exit $LASTEXITCODE
} else {
    Write-Host "Synchronisation miroir terminée avec succès. Vérifiez le log à l'emplacement : $logFile"
    exit 0
}