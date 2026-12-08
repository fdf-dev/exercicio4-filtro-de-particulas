%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Mostra o mapa binario em tons de cinza (substitui imshow, que exige o
% Image Processing Toolbox). Eixo y para baixo, como em imagem.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function show_map(map)
    imagesc(double(map), [0 1]);
    colormap(gray(256));
    axis image;
    set(gca, 'YDir', 'reverse');
end
