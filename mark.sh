#!/bin/bash

DOSSIER=$(basename $(pwd))
PRENOM=$(cat readme.txt | cut -d' ' -f1)
NOM=$(cat readme.txt | cut -d' ' -f2)
Note=0
CSV="./note.csv"

factorielle() {
    local n=$1
    local fact=1

    for ((i=1; i<=n; i++))
    do
        fact=$((fact * i))
    done

    echo "$fact"
}

affichage_note() {
    echo "Nom , Prenom , Note"
    echo "$NOM , $PRENOM , $Note"
}

generer_csv() {
    echo "Nom,Prenom,Note" > $CSV
    echo "'$NOM','$PRENOM',$Note" >> $CSV
}

# Algorithme de calcul de note -------------------------------------------------------------------------------------------------------
# Test Compilation
make

if [ $? -ne 0 ]; then
    generer_csv
    exit 1
fi

# Succès de la compilation
Note=$((Note + 2))

# test factorielle de 1 à 10
Note=$((Note + 5))
ECHEC=0

for ((i=1; i<=10; i++))
do
    RESULTAT=$(./factorielle $i)
    ATTENDU=$(factorielle $i)
    if [ "$RESULTAT" -ne "$ATTENDU" ]; then
        ECHEC=1
    fi
done

if [ $ECHEC -eq 1 ]; then
    Note=$((Note - 5))
fi

# cas particulier de la factorielle de 0
RESULTAT=$(./factorielle 0)
ATTENDU=1
if [ "$RESULTAT" -eq "$ATTENDU" ]; then
    Note=$((Note + 3))
fi

# signature int factorielle( int number )
if grep -qE "^int factorielle\( int number \);?[[:space:]]*$" header.h
then
    Note=$((Note + 2))
fi

# Test sans argument
RESULTAT=$(./factorielle)
ATTENDU="Erreur: Mauvais nombre de parametres"

if [ "$RESULTAT" = "$ATTENDU" ]; then
    Note=$((Note + 4))
fi

# Test argument négatif
RESULTAT=$(./factorielle -1)
ATTENDU="Erreur: nombre negatif"

if [ "$RESULTAT" = "$ATTENDU" ]; then
    Note=$((Note + 4))
fi

#MALUS -------------------------------------------------------------------------------------------------------
# Test longueur des lignes
if ! awk 'length > 80 {found=1} END {exit found}' main.c header.h; then
    Note=$((Note - 2))
fi

# Test indentation
if ! awk '
{
    # Supprimer les \r (fins de ligne Windows)
    gsub(/\r/, "")

    # Compter les espaces en debut de ligne
    spaces = 0
    while (substr($0, spaces+1, 1) == " ") spaces++
    content = substr($0, spaces+1)

    # Ignorer lignes vides et directives preprocesseur
    if (content == "" || substr(content, 1, 1) == "#") next

    # Accolades
    if (content == "{" || content == "}") {
        if (content == "}") depth--
        if (spaces != depth * 2) bad=1
        if (content == "{") depth++
    }
    # Ligne normale
    else {
        if (spaces != depth * 2) bad=1
    }
}
END { exit bad }
' main.c; then
    Note=$((Note - 2))
fi

# Test make clean
make clean
if [ -f "factorielle" ]; then
    Note=$((Note - 2))
fi

# Test présence du fichier header.h
if [ ! -f "header.h" ]; then
    Note=$((Note - 2))
fi

generer_csv
#affichage_note