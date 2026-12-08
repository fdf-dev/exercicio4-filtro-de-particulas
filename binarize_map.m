%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Binariza o mapa pelo metodo de Otsu (substitui graythresh + im2bw, que
% exigem o Image Processing Toolbox).
% Entrada:  img = imagem lida com imread (uint8, tons de cinza ou RGB)
% Saida:    bw  = matriz logica (1 = regiao navegavel, 0 = obstaculo)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function bw = binarize_map(img)

    if islogical(img)
        bw = img;
        return;
    end
    if ndims(img) == 3
        img = mean(double(img), 3);   % RGB -> cinza
    end
    img = double(img);
    if max(img(:)) <= 1
        img = round(img * 255);       % imagem normalizada em [0,1]
    end
    img = min(max(round(img), 0), 255);

    % Histograma de 256 niveis
    counts = accumarray(img(:) + 1, 1, [256 1]);
    p      = counts / sum(counts);
    omega  = cumsum(p);                       % probabilidade acumulada
    mu     = cumsum(p .* (0:255)');           % media acumulada
    mu_t   = mu(end);

    % Variancia entre classes (Otsu)
    sigma_b = (mu_t*omega - mu).^2 ./ (omega .* (1 - omega));
    sigma_b(~isfinite(sigma_b)) = 0;
    [~, k] = max(sigma_b);
    level  = k - 1;                           % limiar em [0,255]

    bw = img > level;
end
