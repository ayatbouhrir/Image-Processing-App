function varargout = TP_imagerie(varargin)
% TP_IMAGERIE MATLAB code for TP_imagerie.fig
%
% Ce GUI permet de réaliser diverses opérations d'imagerie.
%
% Fonctions implémentées :
%   - Fichier (Ouvrir, Enregistrer, Quitter)
%   - Opérations ponctuelles (Contraste, Histogramme, Décalage, etc.)
%   - Bruit (Gaussien, Poivre & sel)
%   - Filtres passe-bas (moyenneur, gaussien, etc.)
%   - Filtres passe-haut (gradient, Sobel, Prewitt, etc.)
%   - Morphologie mathématique (érosion, dilatation, etc.)
%
% L'image d'origine est stockée dans handles.orig_img et reste
% inchangée. L'image à traiter est dans handles.courant_data.
%
% Chaque axe dans le .fig doit avoir le tag approprié :
%   - 'imgO' : affichage de l'image d'origine
%   - 'imgT' : affichage de l'image traitée

% --- INITIALISATION GUIDE (ne pas modifier)
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @TP_imagerie_OpeningFcn, ...
                   'gui_OutputFcn',  @TP_imagerie_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end
if nargout
   [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
   gui_mainfcn(gui_State, varargin{:});
end

end  % Fin de la fonction principale

% --- Executes just before TP_imagerie is made visible.
function TP_imagerie_OpeningFcn(hObject, eventdata, handles, varargin)
    handles.output = hObject;
    handles.orig_img = [];      % Image d'origine toujours fixe
    handles.courant_data = [];  % Image en cours de traitement
    guidata(hObject, handles);
end

% --- Outputs from this function are returned to the command line.
function varargout = TP_imagerie_OutputFcn(hObject, eventdata, handles) 
    varargout{1} = handles.output;
end









%% ==================== Menu Fichier ====================
function Menu_Fichier_Callback(hObject, eventdata, handles)
    % Callback vide pour le menu Fichier.
end

function Ouvrir_Callback(hObject, eventdata, handles)
    try
        [file, path] = uigetfile('*.*', 'Ouvrir une image');
        if isequal(file, 0), return; end
        img = imread(fullfile(path, file));
        handles.orig_img = img;         % Stockage de l'image d'origine
        handles.courant_data = img;       % Copie pour traitement
        axes(handles.imgO);
        imshow(handles.orig_img);
        axes(handles.imgT);
        imshow(handles.courant_data);
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors de l''ouverture de l''image : ' ME.message], 'Erreur');
    end
end

function Enregistrer_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.courant_data)
            errordlg('Aucune image à enregistrer.', 'Erreur');
            return;
        end
        [file, path] = uiputfile('*.png', 'Enregistrer votre image...');
        if isequal(file, 0), return; end
        imwrite(handles.courant_data, fullfile(path, file));
        msgbox('L''image traitée a bien été enregistrée.');
    catch ME
        errordlg(['Erreur lors de l''enregistrement de l''image : ' ME.message], 'Erreur');
    end
end

function Quitter_Callback(hObject, eventdata, handles)
    try
        delete(handles.figure1);
    catch ME
        errordlg(['Erreur lors de la fermeture de la fenêtre : ' ME.message], 'Erreur');
    end
end







%% ==================== Menu Opération ====================
function Menu_operation_Callback(hObject, eventdata, handles)
    % Callback vide pour le menu Opération.
end

function Contraste_Callback(hObject, eventdata, handles)
   
% hObject    handle to Contraste_12 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
image=handles.orig_img;
%[n,m]=size(image);
image = double(image);
%output=image;

%ima=imread('cameraman.tif');
[l c]=size(image);
image = double(image);
v=image;
for i=1:l
    for j=1:c
      fpixel = (image(i,j)-128)*5 + 128; 
    % on vérifie que la valeur obtenue est bien dans [0..255]
    if( fpixel>255 )
      fpixel = 255;
    else if( fpixel<0 )
      fpixel = 0;
        end 
    end
    
   v(i,j) = fpixel;
    end
end  
v=uint8(v); 
axes(handles.imgT);
imshow(v);
end



function Histogramme_Callback(hObject, eventdata, handles)
     % Vérifier si une image est chargée
    if ~isfield(handles, 'courant_data') || isempty(handles.orig_img)
        disp('Erreur : Aucune image chargée.');
        return;
    end

    % Récupérer l'image courante
    img = handles.orig_img;
    % Vérification si l'image est en couleur et conversion en niveaux de gris
    if ndims(img) == 3
        img = rgb2gray(img); % Convertir l'image couleur en niveaux de gris
    end

    % Conversion en uint8 pour le traitement de l'histogramme
    img = uint8(img);
    % Taille de l'image
    [l, c] = size(img);

    % Initialisation du vecteur d'histogramme
    vec = zeros(1, 256);

    % Calcul de l'histogramme manuellement
    for i = 1:l
        for j = 1:c
            niveau = img(i, j); % Niveaux de gris entre 0 et 255
            vec(niveau + 1) = vec(niveau + 1) + 1; % Incrémenter l'histogramme
        end
    end

    % Affichage de l'histogramme
    axes(handles.imgT);
    bar(0:255, vec, 'k'); % Affichage en barres noires
    title('Histogramme des niveaux de gris');
    xlabel('Valeurs des pixels');
    ylabel('Nombre de pixels');
end 

function Decalage_additif_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        L = 100;
        [l, c] = size(img);
        out = zeros(l, c);
        for i = 1:l
            for j = 1:c
                fpixel = img(i, j) + L;
                out(i, j) = min(max(fpixel, 0), 255);
            end
        end
        out = uint8(out);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du décalage additif : ' ME.message], 'Erreur');
    end
end

function mise_echelle_multiplicative_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        P = 1.5;
        [l, c] = size(img);
        out = zeros(l, c);
        for i = 1:l
            for j = 1:c
                fpixel = img(i, j) * P;
                out(i, j) = min(max(fpixel, 0), 255);
            end
        end
        out = uint8(out);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors de la mise à échelle multiplicative : ' ME.message], 'Erreur');
    end
end

function Inversion_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        out = uint8(255 - img);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors de l''inversion : ' ME.message], 'Erreur');
    end
end

function Seuillage_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        % Utiliser l'image d'origine pour le traitement
        img = handles.orig_img;
        % Convertir en niveaux de gris si l'image est en couleur
        if ndims(img) == 3
            imgGray = rgb2gray(img);
        else
            imgGray = img;
        end
        
        % Demande de saisie du seuil via une boîte de dialogue
        prompt = {'Entrez la valeur de seuil (0-255) :'};
        dlgtitle = 'Paramètres de seuillage';
        dims = [1 35];
        definput = {'128'};
        answer = inputdlg(prompt, dlgtitle, dims, definput);
        if isempty(answer)
            return; % L'utilisateur a annulé
        end
        seuil = str2double(answer{1});
        if isnan(seuil) || seuil < 0 || seuil > 255
            errordlg('La valeur du seuil doit être comprise entre 0 et 255.', 'Erreur');
            return;
        end
        
        % Appliquer le seuillage : pixels supérieurs ou égaux au seuil mis à 255, sinon à 0.
        out = uint8(zeros(size(imgGray)));
        out(imgGray >= seuil) = 255;
        
        % Afficher l'image seuillée dans l'axe de droite
        axes(handles.imgT);
        imshow(out);
        title(['Seuillage à ', num2str(seuil)]);
        
        % Mise à jour de l'image traitée dans handles
        handles.courant_data = out;
        guidata(hObject, handles);
        
    catch ME
        errordlg(['Erreur lors du seuillage : ' ME.message], 'Erreur');
    end
end

function Histogramme_non_normaliser_Callback(hObject, eventdata, handles)
    % Vérifier si une image est chargée
    if ~isfield(handles, 'courant_data') || isempty(handles.orig_img)
        disp('Erreur : Aucune image chargée.');
        return;
    end

    % Récupérer l'image courante et conversion en niveaux de gris si nécessaire
    img = handles.orig_img;
    if ndims(img) == 3
        img = rgb2gray(img);
    end

    % Calcul de l'histogramme non normalisé
    vec = imhist(img);

    % Affichage de l'histogramme
    axes(handles.imgT);
    bar(0:255, vec, 'k');
    title('Histogramme Non Normalisé');
    xlabel('Valeurs des pixels');
    ylabel('Nombre de pixels');
end

function Histogramme_normaliser_Callback(hObject, eventdata, handles)
 % Vérifier si une image est chargée
    if ~isfield(handles, 'courant_data') || isempty(handles.orig_img)
        disp('Erreur : Aucune image chargée.');
        return;
    end

    % Récupérer l'image courante et conversion en niveaux de gris si nécessaire
    img = handles.orig_img;
    if ndims(img) == 3
        img = rgb2gray(img);
    end

    % Calcul de l'histogramme normalisé
    vec = imhist(img) / numel(img);

    % Affichage de l'histogramme
    axes(handles.imgT);
    bar(0:255, vec, 'k');
    title('Histogramme Normalisé');
    xlabel('Valeurs des pixels');
    ylabel('Densité de probabilité');
end


function Histogramme_accumule_Callback(hObject, eventdata, handles)

 % Vérifier si une image est chargée
    if ~isfield(handles, 'courant_data') || isempty(handles.orig_img)
        disp('Erreur : Aucune image chargée.');
        return;
    end

    % Récupérer l'image courante et conversion en niveaux de gris si nécessaire
    img = handles.orig_img;
    if ndims(img) == 3
        img = rgb2gray(img);
    end

    % Calcul de l'histogramme accumulé
    vec = cumsum(imhist(img));

    % Affichage de l'histogramme
    axes(handles.imgT);
    plot(0:255, vec, 'k', 'LineWidth', 2);
    title('Histogramme Accumulé');
    xlabel('Valeurs des pixels');
    ylabel('Nombre cumulé de pixels');
end




%% ==================== Menu Bruit ====================
function Menu_bruit_Callback(hObject, eventdata, handles)
    % (Vide)
end

function Gaussien_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = handles.orig_img;
        Imgb = imnoise(img, 'gaussian', 0.01);
        axes(handles.imgT);
        imshow(Imgb);
        handles.courant_data = Imgb;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors de l''ajout de bruit gaussien : ' ME.message], 'Erreur');
    end
end

function Poivre_et_sel_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = handles.orig_img;
        Imgb = imnoise(img, 'salt & pepper', 0.02);
        axes(handles.imgT);
        imshow(Imgb);
        handles.courant_data = Imgb;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors de l''ajout de bruit poivre et sel : ' ME.message], 'Erreur');
    end
end







%% ==================== Menu Filtres Passe-Bas ====================
function Menu_Filtres_passe_bas_Callback(hObject, eventdata, handles)
    % (Vide)
end

function Filtres_lineaires_Callback(hObject, eventdata, handles)
    % (Vide)
end

function Menu_Filtres_non_lineaires_Callback(hObject, eventdata, handles)
    % (Vide)
end

function Menu_Filtre_Moyenneur_Callback(hObject, eventdata, handles)
    % (Vide)
end

function moyenneur_3_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [n, m] = size(img);
        b = img;
        H = (1/9)*[1 1 1; 1 1 1; 1 1 1];
        for x = 2:n-1
            for y = 2:m-1
                b(x, y) = sum(sum(img(x-1:x+1, y-1:y+1) .* H));
            end
        end
        out = uint8(b);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre moyenneur 3x3 : ' ME.message], 'Erreur');
    end
end

function moyenneur_5_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [n, m] = size(img);
        b = img;
        H = (1/25)*ones(5,5);
        for x = 3:n-2
            for y = 3:m-2
                b(x, y) = sum(sum(img(x-2:x+2, y-2:y+2) .* H));
            end
        end
        out = uint8(b);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre moyenneur 5x5 : ' ME.message], 'Erreur');
    end
end

function Filtre_Gaussien_Callback(hObject, eventdata, handles)
    % (Vide: rediriger selon le choix de filtre gaussien)
end

function gaussien_3_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [n, m] = size(img);
        b = img;
        H = (1/16)*[1 2 1; 2 4 2; 1 2 1];
        for x = 2:n-1
            for y = 2:m-1
                b(x, y) = sum(sum(img(x-1:x+1, y-1:y+1) .* H));
            end
        end
        out = uint8(b);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre gaussien 3x3 : ' ME.message], 'Erreur');
    end
end

function gaussien_5_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [n, m] = size(img);
        b = img;
        H = (1/256)*[1 4 6 4 1; 4 16 24 16 4; 6 24 36 24 6; 4 16 24 16 4; 1 4 6 4 1];
        for x = 3:n-2
            for y = 3:m-2
                b(x, y) = sum(sum(img(x-2:x+2, y-2:y+2) .* H));
            end
        end
        out = uint8(b);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre gaussien 5x5 : ' ME.message], 'Erreur');
    end
end

function Pyramidal_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [n, m] = size(img);
        b = img;
        H = (1/81)*[1 2 3 2 1; 2 4 6 4 2; 3 6 9 6 3; 2 4 6 4 2; 1 2 3 2 1];
        for x = 3:n-2
            for y = 3:m-2
                b(x, y) = sum(sum(img(x-2:x+2, y-2:y+2) .* H));
            end
        end
        out = uint8(b);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre pyramidal : ' ME.message], 'Erreur');
    end
end

function Conique_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [n, m] = size(img);
        b = img;
        H = (1/25)*[0 0 1 0 0; 0 2 2 2 0; 1 2 5 2 1; 0 2 2 2 0; 0 0 1 0 0];
        for x = 3:n-2
            for y = 3:m-2
                b(x, y) = sum(sum(img(x-2:x+2, y-2:y+2) .* H));
            end
        end
        out = uint8(b);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre conique : ' ME.message], 'Erreur');
    end
end

function Median_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [n, m] = size(img);
        out = img;
        for i = 2:n-1
            for j = 2:m-1
                fenetre = img(i-1:i+1, j-1:j+1);
                out(i, j) = median(fenetre(:));
            end
        end
        out = uint8(out);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre médian : ' ME.message], 'Erreur');
    end
end







%% ==================== Menu Filtres Passe-Haut ====================
function Filtres_passe_haut_Callback(hObject, eventdata, handles)
    % (Vide)
end

function Gradient_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [rows, cols] = size(img);
        outHor = zeros(rows, cols);
        outVer = zeros(rows, cols);
        maskHor = [0 0 0; -1 0 1; 0 0 0];
        maskVer = [0 -1 0; 0 0 0; 0 1 0];
        for i = 2:rows-1
            for j = 2:cols-1
                bloc = img(i-1:i+1, j-1:j+1);
                outHor(i, j) = sum(sum(bloc .* maskHor));
                outVer(i, j) = sum(sum(bloc .* maskVer));
            end
        end
        out = sqrt(outHor.^2 + outVer.^2);
        out = uint8(out);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre gradient : ' ME.message], 'Erreur');
    end
end

function Sobel_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [rows, cols] = size(img);
        outHor = zeros(rows, cols);
        outVer = zeros(rows, cols);
        maskHor = [-1 0 1; -2 0 2; -1 0 1];
        maskVer = [-1 -2 -1; 0 0 0; 1 2 1];
        for i = 2:rows-1
            for j = 2:cols-1
                bloc = img(i-1:i+1, j-1:j+1);
                outHor(i, j) = sum(sum(bloc .* maskHor));
                outVer(i, j) = sum(sum(bloc .* maskVer));
            end
        end
        out = sqrt(outHor.^2 + outVer.^2);
        out = uint8(out);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre Sobel : ' ME.message], 'Erreur');
    end
end

function Prewitt_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [rows, cols] = size(img);
        outHor = zeros(rows, cols);
        outVer = zeros(rows, cols);
        maskHor = [-1 0 1; -1 0 1; -1 0 1];
        maskVer = [-1 -1 -1; 0 0 0; 1 1 1];
        for i = 2:rows-1
            for j = 2:cols-1
                bloc = img(i-1:i+1, j-1:j+1);
                outHor(i, j) = sum(sum(bloc .* maskHor));
                outVer(i, j) = sum(sum(bloc .* maskVer));
            end
        end
        out = sqrt(outHor.^2 + outVer.^2);
        out = uint8(out);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre Prewitt : ' ME.message], 'Erreur');
    end
end

function Roberts_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [n, m] = size(img);
        b = zeros(n, m);
        for x = 1:n-1
            for y = 1:m-1
                b(x, y) = abs(img(x, y) - img(x+1, y+1)) + abs(img(x, y+1) - img(x+1, y));
            end
        end
        b(b < 25) = 0;
        out = uint8(b);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre Roberts : ' ME.message], 'Erreur');
    end
end

function Laplacien_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        img = double(handles.orig_img);
        [n, m] = size(img);
        b = zeros(n, m);
        M1 = [-1 -1 -1; -1 8 -1; -1 -1 -1];
        for i = 2:n-1
            for j = 2:m-1
                bloc = img(i-1:i+1, j-1:j+1);
                b(i, j) = sum(sum(bloc .* M1));
            end
        end
        out = uint8(b);
        axes(handles.imgT);
        imshow(out);
        handles.courant_data = out;
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre Laplacien : ' ME.message], 'Erreur');
    end
end

function canny_Callback(hObject, eventdata, handles)
    if isempty(handles.orig_img)
        errordlg('Aucune image chargée', 'Erreur');
        return;
    end
    img = handles.orig_img;
    if ndims(img) == 3
        img = rgb2gray(img);
    end
    out = edge(img, 'Canny');
    axes(handles.imgT);
    imshow(out);
    handles.courant_data = out;
    guidata(hObject, handles);
end

function Mar_hildreth_Callback(hObject, eventdata, handles)

% Fonction qui applique le filtre Marr-Hildreth pour détecter les contours
% et affiche les résultats dans des figures séparées.
% handles : Structure contenant les données, notamment l'image chargée.

% Appel de l'image stockée dans handles
image = handles.courant_data;

% Vérifier si l'image est valide
if isempty(image)
    errordlg('Aucune image chargée.', 'Erreur');
    return;
end

% Paramètres pour le filtre Marr-Hildreth
sigma = 2; % Écart type de la gaussienne
threshold = 0.05; % Seuil pour détecter les passages par zéro

% Convertir l'image en niveaux de gris si nécessaire
if size(image, 3) == 3
    image = rgb2gray(image);
end

% Étape 1 : Appliquer le filtre Laplacien-Gaussien
h = fspecial('log', [3 3], sigma); % Filtre LoG avec un noyau 3x3
filtered_img = imfilter(double(image), h, 'replicate');

% Étape 2 : Détection des passages par zéro
[rows, cols] = size(filtered_img);
contours = zeros(rows, cols);

for i = 2:rows-1
    for j = 2:cols-1
        % Extraire une fenêtre de 3x3 autour du pixel central
        patch = filtered_img(i-1:i+1, j-1:j+1);
        min_val = min(patch(:));
        max_val = max(patch(:));
        
        % Passage par zéro si min < 0 et max > 0 avec une amplitude > threshold
        if min_val < 0 && max_val > 0 && abs(max_val - min_val) > threshold
            contours(i, j) = 1;
        end
    end
end

% Étape 3 : Afficher les résultats
figure;
subplot(1, 2, 1);
imshow(image, []);
title('Image Originale');

subplot(1, 2, 2);
imshow(contours, []);
title('Contours détectés (Marr-Hildreth)');
end

function kirsh_Callback(hObject, eventdata, handles)
 if isempty(handles.orig_img)
        errordlg('Aucune image chargée', 'Erreur');
        return;
    end
    img = handles.orig_img;
    if ndims(img) == 3
        img = rgb2gray(img);
    end
    kirsch_filters = cat(3, ...
                            [-3 -3 5; -3 0 5; -3 -3 5], ...
                            [-3 5 5; -3 0 5; -3 -3 -3],...
                            [5 5 5; -3 0 -3; -3 -3 -3],...
                            [5 5 -3; 5 0 -3; -3 -3 -3],...
                            [5 -3 -3; 5 0 -3; 5 -3 -3],...
                            [-3 -3 -3; 5 0 -3; 5 5 -3],...
                            [-3 -3 -3; -3 0 -3; 5 5 5],...
                            [-3 -3 -3; -3 0 5; -3 5 5]);
    edge_maps = zeros([size(img), 8]);
    for i = 1:8
        edge_maps(:, :, i) = imfilter(double(img), kirsch_filters(:, :, i), 'same');
    end
    out = max(edge_maps, [], 3);
    axes(handles.imgT);
    imshow(uint8(out));
    handles.courant_data = uint8(out);
    guidata(hObject, handles);
end





%% ==================== Filtrage Fréquentiel ====================
function Menu_Filtrage_frequentiel_Callback(hObject, eventdata, handles)
    % (Vide)
end

function Filtre_passeBas_Callback(hObject, eventdata, handles)
    
% hObject    handle to FPB_17 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

I = handles.orig_img;
 F=fftshift(fft2(I)); 
% %calcul de la taille de l'image; 
%%pour conniatre le nombre de ligne et le nombre  des colonnes 
 M=size(F,1); 
 N=size(F,2); 
 P=size(F,3);
 %initialisation par 0
 H0=zeros(M,N); 
 D0=10; 
 M2=round(M/2); 
 N2=round(N/2); 
 H0(M2-D0:M2+D0,N2-D0:N2+D0)=1; %Le filtre
 for i=1:M 
  for j=1:N 
      %le produit matricielle 
      G(i,j)=F(i,j)*H0(i,j); 
 end 
 end 
 g=ifft2(G); %l'inverseur;
 %affichage de l'image 
 imshow(abs(g),[0,255]);

end

function Filtre_passe_bas_de_Butterworth_Callback(hObject, eventdata, handles)
    % hObject    handle to FPBB_18 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


I = handles.orig_img;
%I = imread('eight.tif');

F=fftshift(fft2(I)); %centrer le spectre 
%calcul de la taille de l'image; 
M=size(F,1); 
N=size(F,2); 
P=size(F,3);

H0=zeros(M,N); 
D0=20; 
M2=round(M/2); 
N2=round(N/2); 
H0(M2-D0:M2+D0,N2-D0:N2+D0)=1; % le filtre

for i=1:M 
for j=1:N 
%H(i,j)=1/(1+(H0(i,j)/D0)^(2*n)); %
G(i,j)=F(i,j)*H0(i,j); 
end 
end 

g=ifft2(G); 

%subplot(1,2,1);imshow(I);title('image originale'); 
%subplot(1,2,2);
imshow(abs(g),[0,255]);%title('image filtrée');
end 

function Filtre_passe_haut_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        if ndims(handles.orig_img) == 3
            I = rgb2gray(handles.orig_img);
        else
            I = handles.orig_img;
        end
        F = fftshift(fft2(double(I)));
        [M, N] = size(F);
        H1 = ones(M, N);
        D0 = 1;
        M2 = round(M/2); N2 = round(N/2);
        H1(M2-D0:M2+D0, N2-D0:N2+D0) = 0;
        G = F .* H1;
        g = ifft2(G);
        axes(handles.imgT);
        imshow(255 - abs(g), [0, 255]);
        handles.courant_data = uint8(255 - abs(g));
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre passe-haut fréquentiel : ' ME.message], 'Erreur');
    end
end

function Filtre_passe_haut_de_Butterworth_Callback(hObject, eventdata, handles)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end
        if ndims(handles.orig_img) == 3
            I = rgb2gray(handles.orig_img);
        else
            I = handles.orig_img;
        end
        F = fftshift(fft2(double(I)));
        [M, N] = size(F);
        D0 = 1; n_order = 3;
        [X, Y] = meshgrid(1:N, 1:M);
        centerX = ceil(N/2); centerY = ceil(M/2);
        D = sqrt((X - centerX).^2 + (Y - centerY).^2);
        H = 1./(1 + (D0./D).^(2*n_order));
        G = F .* H;
        g = ifft2(G);
        axes(handles.imgT);
        imshow(255 - abs(g), [0, 255]);
        handles.courant_data = uint8(255 - abs(g));
        guidata(hObject, handles);
    catch ME
        errordlg(['Erreur lors du filtre passe-haut de Butterworth : ' ME.message], 'Erreur');
    end
end





function Filtre_passe_bande_Callback(hObject, eventdata, handles)
 % Vérifier si une image est chargée
    if ~isfield(handles, 'courant_data') || isempty(handles.orig_img)
        disp('Erreur : Aucune image chargée.');
        return;
    end

    I = handles.orig_img;
    F = fftshift(fft2(I));
    
    % Dimensions de l'image
    M = size(F,1);
    N = size(F,2);
    
    % Initialisation du filtre passe-bande
    H0 = zeros(M, N);
    D0_low = 10; % Rayon interne
    D0_high = 30; % Rayon externe
    M2 = round(M/2);
    N2 = round(N/2);
    
    for i = 1:M
        for j = 1:N
            D = sqrt((i - M2)^2 + (j - N2)^2);
            if D >= D0_low && D <= D0_high
                H0(i, j) = 1;
            end
        end
    end
    
    % Filtrage dans le domaine fréquentiel
    G = F .* H0;
    g = ifft2(G);
    
    % Affichage de l'image filtrée
    axes(handles.imgT);
    imshow(abs(g), [0, 255]);
end



%% ==================== Menu Morphologie ====================
function Menu_Morphologie_Callback(hObject, eventdata, handles)
    % (Vide)
end

function Erosion_Callback(hObject, eventdata, handles)
try
    if isempty(handles.orig_img)
        errordlg('Aucune image chargée', 'Erreur');
        return;
    end
    img = handles.orig_img;
    se = stre
    l('disk', 4);
    erodedI = imerode(img, se);
    out = uint8(erodedI);
    axes(handles.imgT);
    imshow(out);
    handles.courant_data = out;
    guidata(hObject, handles);
catch ME
    errordlg(['Erreur lors de l''érosion : ' ME.message], 'Erreur');
end
end


function Delatation_Callback(hObject, eventdata, handles)
   try
    if isempty(handles.orig_img)
        errordlg('Aucune image chargée', 'Erreur');
        return;
    end
    img = handles.orig_img;
    se = strel('disk', 4);
    dilatedI = imdilate(img, se);
    out = uint8(dilatedI);
    axes(handles.imgT);
    imshow(out);
    handles.courant_data = out;
    guidata(hObject, handles);
catch ME
    errordlg(['Erreur lors de la dilatation : ' ME.message], 'Erreur');
end
end


function Ouverture_Callback(hObject, eventdata, handles)
   try
    if isempty(handles.orig_img)
        errordlg('Aucune image chargée', 'Erreur');
        return;
    end
    img = handles.orig_img;
    se = strel('disk', 4);
    O = imopen(img, se);
    out = uint8(O);
    axes(handles.imgT);
    imshow(out);
    handles.courant_data = out;
    guidata(hObject, handles);
catch ME
    errordlg(['Erreur lors de l''ouverture morphologique : ' ME.message], 'Erreur');
end
end

function Fermeture_Callback(hObject, eventdata, handles)
try
    if isempty(handles.orig_img)
        errordlg('Aucune image chargée', 'Erreur');
        return;
    end
    img = handles.orig_img;
    se = strel('disk', 4);
    F = imclose(img, se);
    out = uint8(F);
    axes(handles.imgT);
    imshow(out);
    handles.courant_data = out;
    guidata(hObject, handles);
catch ME
    errordlg(['Erreur lors de la fermeture morphologique : ' ME.message], 'Erreur');
end
end


function gradient_externe_Callback(hObject, eventdata, handles)

    % Calcul du gradient externe (Dilatation)
    try
        if isempty(handles.courant_data)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end

        img = handles.courant_data;
        se = strel('disk', 4); % Élément structurant
        dilatedI = imdilate(img, se); % Dilatation
        gradientExterne = double(dilatedI) - double(img); % Calcul du gradient

        out = uint8(gradientExterne);
        axes(handles.imgT);
        imshow(out);
        title(handles.imgT, 'Gradient Externe');

        handles.courant_data = out;
        guidata(hObject, handles);

    catch ME
        errordlg(['Erreur lors du calcul du gradient externe : ' ME.message], 'Erreur');
    end
end


function gradient_interne_Callback(hObject, eventdata, handles)

    % Calcul du gradient interne (Érosion)
    try
        if isempty(handles.courant_data)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end

        img = handles.courant_data;
        se = strel('disk', 4); % Élément structurant
        erodedI = imerode(img, se); % Érosion
        gradientInterne = double(img) - double(erodedI); % Calcul du gradient

        out = uint8(gradientInterne);
        axes(handles.imgT);
        imshow(out);
        title(handles.imgT, 'Gradient Interne');

        handles.courant_data = out;
        guidata(hObject, handles);

    catch ME
        errordlg(['Erreur lors du calcul du gradient interne : ' ME.message], 'Erreur');
    end
end


function Top_hat_white_Callback(hObject, eventdata, handles)


    % Transformation de chapeau blanc (Tophat)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end

        img = handles.orig_img;
        se = strel('disk', 5); % Élément structurant
        whiteTopHat = imtophat(img, se); % Application du chapeau blanc

        out = uint8(whiteTopHat);
        axes(handles.imgT);
        imshow(out);
        title(handles.imgT, 'Chapeau Blanc');

        handles.courant_data = out;
        guidata(hObject, handles);

    catch ME
        errordlg(['Erreur lors du traitement Top-hat blanc : ' ME.message], 'Erreur');
    end
end



        
 function Top_hat_black_Callback(hObject, eventdata, handles)


    % Transformation de chapeau noir (Bothat)
    try
        if isempty(handles.orig_img)
            errordlg('Aucune image chargée', 'Erreur');
            return;
        end

        img = handles.orig_img;
        se = strel('disk', 5); % Élément structurant
        blackTopHat = imbothat(img, se); % Application du chapeau noir

        out = uint8(blackTopHat);
        axes(handles.imgT);
        imshow(out);
        title(handles.imgT, 'Chapeau Noir');

        handles.courant_data = out;
        guidata(hObject, handles);

    catch ME
        errordlg(['Erreur lors du traitement Top-hat noir : ' ME.message], 'Erreur');
    end
end




%% ==================== Menu Hough ====================
function Menu_Harris_Callback(hObject, eventdata, handles)
    % (Vide)
end





function Detection_par_Harris_Callback(hObject, eventdata, handles)

% Détection des points d'intérêt (Harris Corner Detector)
% Cette fonction détecte les points d'intérêt dans l'image en cours de traitement.

% Vérifier si une image est chargée
if isempty(handles.orig_img)
    errordlg('Aucune image chargée.', 'Erreur');
    return;
end

% Charger l'image à partir de handles
img = handles.orig_img;

% Convertir en niveaux de gris si l'image est en couleur
if size(img, 3) == 3
    img = rgb2gray(img);
end

% Afficher l'image d'origine dans l'axe gauche
axes(handles.imgO);
imshow(img);
title('Image d''origine');

% Paramètres de l'algorithme Harris
sigma = 1;        % Écart-type du filtre gaussien
k = 0.04;         % Facteur de sensibilité (Harris)
w = 5 * sigma;    % Taille de la fenêtre
seuil = 50;       % Seuil pour la détection
r = 6;            % Rayon pour suppression non maximale
sze = 2 * r + 1;  % Taille de la fenêtre de suppression

% Convertir l'image en double pour la manipulation
imd = double(img);

% Définition des filtres de Sobel (pour dérivées)
dx = [-1 0 1]; 
dy = dx';

% Calcul des dérivées Ix et Iy
Ix = conv2(imd, dx, 'same');
Iy = conv2(imd, dy, 'same');

% Filtre gaussien
g = fspecial('gaussian', max(1, fix(w)), sigma);

% Calcul des termes de la matrice de structure
Ix2 = conv2(Ix.^2, g, 'same');  
Iy2 = conv2(Iy.^2, g, 'same');
Ixy = conv2(Ix .* Iy, g, 'same');

% Calcul de la réponse de Harris
R = (Ix2 .* Iy2 - Ixy.^2) - k * (Ix2 + Iy2).^2;

% Normalisation de R pour affichage
R1 = (1000 / max(max(R))) * R;

% Seuillage : suppression des valeurs inférieures au seuil
R1(R1 <= seuil) = 0;

% Suppression non maximale (garde seulement les max locaux)
MX = ordfilt2(R1, sze^2, ones(sze)); 
R11 = (R1 == MX) & (R1 > seuil); 

% Extraction des coordonnées des points détectés
[x, y] = find(R11);

% Afficher l'image traitée avec les points détectés
axes(handles.imgT);
imshow(img);
title('Points d''intérêt détectés');
hold on;
plot(y, x, 'r.', 'MarkerSize', 6);
hold off;

% Mise à jour des handles
guidata(hObject, handles);
end

function SUSAN_Callback(hObject, eventdata, handles)

% hObject    handle to SUSAN (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
im=handles.courant_data;
image=double(im);
[n,m]=size(image);
rayon=2;
alpha=50;
r=2;
alpha=alpha/100;
mask=zeros(2*rayon+1);
b=ones(rayon+1);
for i=1:rayon+1
    for j=1:rayon+1
        if (rayon==1)
           if(j>i)
            b(i,j)=0;
           end
         else
             if(j>i+1)
            b(i,j)=0;
         end
        end
    end
end
mask(1:rayon+1,rayon+1:2*rayon+1)=b;
mask(1:rayon+1,1:rayon+1)=rot90(b);
mask0=mask;
mask0=flipdim(mask0,1);
mask=mask0+mask;
mask(rayon+1,:)=mask(rayon+1,:)-1;
max_reponse=sum(sum(mask));
f=zeros(n,m);
for i=(rayon+1):n-rayon
    for j=(rayon+1):m-rayon
  
          image_courant=image(i-rayon:i+rayon,j-rayon:j+rayon);

    image_courant_mask=image_courant.*mask;

         inteniste_cental= image_courant_mask(rayon+1,rayon+1);
         s=exp(-1*(((image_courant_mask-inteniste_cental)/max_reponse).^6));
       somme=sum(sum(s));
%   si le centre du mask est un 0 il faut soustraire les zeros des filtres
                if (inteniste_cental==0)
                    somme=somme-length((find(mask==0)));
                end       
         f(i,j)=somme;           
     end
end
ff=f(rayon+1:n-(rayon+1),rayon+1:m-(rayon+1));
minf=min(min(ff));
maxf=max(max(f));
fff=f;
d=2*r+1;
temp1=round(n/d);
if (temp1-n/d)<0.5 &(temp1-n/d)>0
temp1=temp1-1;
end
temp2=round(m/d);
if (temp2-m/d)<0.5 &(temp2-m/d)>0
temp2=temp2-1;
end
fff(n:temp1*d+d,m:temp2*d+d)=0;
for i=(r+1):d:temp1*d+d
for j=(r+1):d:temp2*d+d
window=fff(i-r:i+r,j-r:j+r);
window0=window;
[xx,yy]=find(window0==0);
for k=1:length(xx)
window0(xx(k),yy(k))=max(max(window0));
end
minwindow=min(min(window0));
[y,x]=find(minwindow~=window & window<=minf+alpha*(maxf-minf) & window>0);
[u,v]=find(minwindow==window);
if length(u)>1
for l=2:length(u)
fff(i-r-1+u(l),j-r-1+v(l))=0 ;
end
end
if length(x)~=0
for l=1:length(y)
fff(i-r-1+y(l),j-r-1+x(l))=0 ;
end
end
end
end
seuil=minf+alpha*(maxf-minf);
[u,v]=find(minf<=fff & fff<=seuil );
subplot(1,2,2)
imshow(im)
hold on
plot(v,u,'.r','MarkerSize',10)
nombre_de_point_dinteret=length(v)
end


%% ==================== Fonctions de la Figure ====================
function figure1_CreateFcn(hObject, eventdata, handles)
    % Ne rien modifier ici.
end

function figure1_ButtonDownFcn(hObject, eventdata, handles)
    % Ne rien modifier ici.
end

function figure1_WindowButtonDownFcn(hObject, eventdata, handles)
    % Ne rien modifier ici.
end


% --- Executes on button press in pushbutton1.
function pushbutton1_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
end


% --- Executes on button press in pushbutton2.
function pushbutton2_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
end
