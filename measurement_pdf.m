%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Densidade p(z_k | x_t, m) do modelo de feixe (Probabilistic Robotics,
% cap. 6.3): mistura de p_hit, p_unexp, p_max e p_rand.
% Entrada:
%       z     = valores (escalar ou vetor) de leitura, em pixels
%       zstar = leitura esperada (ray casting)
%       zmax  = alcance maximo do sensor (pixels)
% Saida:
%       p     = densidade avaliada em cada z (mesmo tamanho de z)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function p = measurement_pdf(z, zstar, zmax)

    % Pesos da mistura (somam 1)
    z_hit   = 0.70;
    z_unexp = 0.10;
    z_max   = 0.05;
    z_rand  = 0.15;

    % Parametros dos modelos
    sigma_hit = 4;       % desvio padrao do ruido (px), igual ao do sensor
    lambda    = 0.02;    % taxa da exponencial de p_unexp (1/px)
    w_max     = 1;       % largura (px) da janela que representa z = zmax

    % --- p_hit: gaussiana truncada em [0, zmax] ---
    pg  = exp(-0.5*((z - zstar)/sigma_hit).^2) / (sqrt(2*pi)*sigma_hit);
    eta = 1 / (0.5*(erf((zmax - zstar)/(sigma_hit*sqrt(2))) ...
                  - erf((0    - zstar)/(sigma_hit*sqrt(2)))));
    p_hit = pg * eta .* (z >= 0 & z <= zmax);

    % --- p_unexp: exponencial truncada, apenas para z < zstar ---
    if zstar > 0
        p_unexp = lambda*exp(-lambda*z) / (1 - exp(-lambda*zstar)) .* (z >= 0 & z < zstar);
    else
        p_unexp = zeros(size(z));
    end

    % --- p_max: pico em z = zmax (aproximado por janela estreita) ---
    p_max = (z >= zmax - w_max & z <= zmax) / w_max;

    % --- p_rand: uniforme em [0, zmax) ---
    p_rand = (z >= 0 & z < zmax) / zmax;

    p = z_hit*p_hit + z_unexp*p_unexp + z_max*p_max + z_rand*p_rand;
end
