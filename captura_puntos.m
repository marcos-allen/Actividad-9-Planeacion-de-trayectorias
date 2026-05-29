%% CAPTURA DE PUNTOS CON MATLAB

% El código permite que el usuario abra una imagen, colocando la esquina
% inferior izquierda en el origen (0,0) y escalando su dimensión más grande
% a 100 unidades. El usuario puede seleccionar los puntos en la imagen y se 
% guarda la lista de puntos como variable en el workspace y también puede
% guardar en un archivo .mat con el nombre que elija.

clear; clc; close all;

% 1. Seleccionar y abrir la imagen mediante un cuadro de diálogo
[file, path] = uigetfile({'*.jpg;*.jpeg;*.png;*.bmp;*.tif', 'Archivos de Imagen (*.jpg, *.jpeg, *.png, *.bmp, *.tif)'}, 'Selecciona una imagen');
if isequal(file,0)
   disp('Se canceló la selección de la imagen');
   return;
end

% Leer la imagen
img = imread(fullfile(path, file));
[alto_px, ancho_px, ~] = size(img);

% 2. Calcular el factor de escala (Dimensión más larga = 100 unidades en total)
dimension_max_px = max(alto_px, ancho_px);
factor_escala = 100 / dimension_max_px;

% Calcular las dimensiones totales en la nueva escala
ancho = ancho_px * factor_escala;
alto = alto_px * factor_escala;

limites_X = [0, ancho];
limites_Y = [0, alto];

% 3. Mostrar la imagen con la esquina inferior izquierda en el origen
figure('Name', 'Marcador de Puntos', 'NumberTitle', 'off');

% Voltear verticalmente para que el plano cartesiano no la ponga de cabeza
img_derecha = flipud(img); 

% Pasar los límites a imshow
imshow(img_derecha, 'XData', limites_X, 'YData', limites_Y);

% Configurar los ejes cartesianos normales (X crece hacia la derecha e Y crece hacia arriba)
axis on;
set(gca, 'YDir', 'normal'); 
hold on;
grid on;

title('Haz clic para marcar puntos. Presiona ENTER o ESC para finalizar');
xlabel('Unidades (X)');
ylabel('Unidades (Y)');

% 4. Inicializar la lista (matriz) de puntos
lista_puntos = [];

disp('-> Comienza a marcar puntos en la ventana de la imagen');
disp('-> Presiona la tecla ENTER o ESC en el teclado para terminar');

% 5. Bucle interactivo para capturar puntos uno a uno
while true
    % ginput(1) captura un solo clic o pulsación de tecla
    [x, y, button] = ginput(1);
    
    % Si el usuario presiona Enter, Esc (código ascii 27) o la ventana se cierra, se sale del bucle
    if isempty(x) || isempty(y) || button == 27
        break;
    end
    
    % Guardar el punto en la lista
    lista_puntos = [lista_puntos; x, y];
    
    % Dibujar el punto de forma visual e inmediata sobre la imagen
    plot(x, y, 'ro', 'MarkerSize', 8, 'LineWidth', 2); % Círculo rojo
    text(x + ancho*0.01, y, sprintf('P_{%d}', size(lista_puntos,1)), ...
         'Color', 'yellow', 'FontSize', 10, 'FontWeight', 'bold');
end

hold off;
disp('--- PROCESO DE CAPTURA FINALIZADO ---');

% 6. Guardar los puntos con el nombre indicado por el usuario
if isempty(lista_puntos)
    disp('No se marcó ningún punto. No se guardará ningún archivo');
else
    fprintf('Se registraron un total de %d puntos.\n', size(lista_puntos, 1));
    
    % Solicitar al usuario la ruta y nombre del archivo a guardar
    [file_save, path_save] = uiputfile('*.mat', 'Guardar lista de puntos como...', 'lista_puntos.mat');
    
    if isequal(file_save, 0) || isequal(path_save, 0)
        disp('El usuario canceló el guardado del archivo. Los puntos siguen en la variable "lista_puntos"');
    else
        % Crear la ruta completa del archivo de destino
        archivo_destino = fullfile(path_save, file_save);
        
        % Guardar la matriz dentro del archivo .mat especificado
        save(archivo_destino, 'lista_puntos');
        
        fprintf('¡Éxito! Los puntos se han guardado correctamente en:\n --> %s\n', archivo_destino);
    end
end
