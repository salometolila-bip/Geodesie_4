function MATLAB_to_TEXT(TAB,nom_fichier) % tableau, nom du fichier d'écriture, boléen pour ajouter des lignes horizontales
%% code adapté de Gemini
%%%%%%%%%%%%%%%%%% passage en fichiers txt recopiables pour êtres inclus en latex %%%%%%%%%%%%%%%%%%%
% 1. Définition des dimensions du tableau
[nombre_lignes, nombre_colonnes]=size(TAB);

% 4. Spécificateur de format
% On utilise 'f' pour float. Le format '%6.2f' signifie : 
% - 8 : largeur minimale du champ (incluant le point décimal et le signe)
% - .4 : deux décimales après la virgule
%specificateur_flottant = ['%' num2str(precision_decimale) 'f']; 
% Pour cet exemple, nous allons utiliser directement '%8.4f' pour plus de clarté:
format_element = '%12.8f'; %8.4f'

% 5. Ouverture du fichier en mode écriture ('w')
fileID = fopen(nom_fichier, 'w');

if fileID == -1
    error('Impossible d''ouvrir le fichier pour l''écriture.');
end

% 6. Construction de la chaîne de formatage complète
% Le format doit répéter '%6.2f&' pour les (N-1) premières colonnes,
% puis terminer par '%6.2f\n' pour la dernière colonne.
separateur_element = [format_element '    ']; % e.g., '%6.2f&'
format_final = [format_element '\n'];

% Utilisation de repmat pour générer la chaîne complète
chaine_format_complete = [repmat(separateur_element, 1, nombre_colonnes-1) format_final];


% 7. Boucle pour parcourir chaque ligne du tableau et écrire dans le fichier
disp('Écriture des données...');

for i = 1:nombre_lignes
    % Récupération de la ligne courante
    ligne_courante = TAB(i, :);
    
    % Écrire la ligne dans le fichier
    % Note : MATLAB gère les décimales avec le point (standard anglo-saxon).
    fprintf(fileID, chaine_format_complete, ligne_courante);


end

% 8. Fermeture du fichier
fclose(fileID);

disp(['---']);
disp(['Les données flottantes ont été écrites dans le fichier : ', nom_fichier]);
disp(['Format utilisé pour chaque nombre : ', format_element]);
end