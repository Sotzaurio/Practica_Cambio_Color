% ============================================
% Reemplazo robusto de color (LAB + morfología)
% ============================================

% 1) Cargar imagen
I = imread('CarpetaVerde.jpg');     % <-- tu archivo
figure(1); imshow(I); title('Imagen original');

% 2) Parámetros (color objetivo y color nuevo)
R_obj = 94;   % Rojo del color objetivo (0-255)
G_obj = 164;  % Verde del color objetivo (0-255)
B_obj = 47;   % Azul del color objetivo (0-255)

R_new = 0;    % Rojo del color nuevo (0-255)
G_new = 0;    % Verde del color nuevo (0-255)
B_new = 255;  % Azul del color nuevo (0-255)

% --- Tolerancia de color en LAB (ΔE CIE76) ---
% 10-20 = estricto a medio | 20-35 = medio | 35-50 = amplio
tolE = 22;

% 3) Convertir a LAB y crear máscara por distancia de color
I_d = im2double(I);                          % [0,1]
I_lab = rgb2lab(I_d);                        % Imagen a LAB
tgt_lab = rgb2lab(reshape([R_obj,G_obj,B_obj]/255, [1 1 3]));  % Color objetivo a LAB

deltaE = sqrt(sum( (I_lab - tgt_lab).^2 , 3));   % Distancia ΔE (CIE76)
mask = deltaE <= tolE;                            % Máscara base

% 4) Limpieza/expansión de máscara (morfología)
se1 = strel('disk',2);            % kernel pequeño para limpiar bordes
se2 = strel('disk',3);            % kernel un poco más grande para cerrar huecos
mask = imopen(mask, se1);         % quita puntitos de ruido
mask = imclose(mask, se2);        % cierra “huequitos” en el interior
mask = imfill(mask, 'holes');     % rellena agujeros
mask = imdilate(mask, strel('disk',1));  % expande 1 px para cubrir orillas

% (Opcional) Visualizar máscara
% figure; imshow(mask); title('Máscara final');

% 5) Reemplazar color donde mask==true
I_mod = I;
canalR = I_mod(:,:,1);
canalG = I_mod(:,:,2);
canalB = I_mod(:,:,3);

canalR(mask) = uint8(R_new);
canalG(mask) = uint8(G_new);
canalB(mask) = uint8(B_new);

I_mod(:,:,1) = canalR;
I_mod(:,:,2) = canalG;
I_mod(:,:,3) = canalB;

% 6) Mostrar resultado
figure(2); imshow(I_mod); title('Imagen con color reemplazado (LAB + morfología)');

% ===== Tips =====
% - Si aún ves bordes verdes: sube tolE (p.ej. 28–32) o aumenta imdilate a disk(2).
% - Si se “contamina” demasiado (agarra partes que no quieres): baja tolE o elimina la dilatación.
% - Si no tienes rgb2lab: dime y te paso la versión con HSV (hue + saturación) o refuerzo la tuya con morfología.
