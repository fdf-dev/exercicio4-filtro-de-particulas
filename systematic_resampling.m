%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Reamostragem sistematica (systematic_resampling)
% Entrada:  particles (M x 4) e weights (vetor com os pesos)
% Saida:    tmp = particulas reamostradas (pesos = 1/M)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function tmp = systematic_resampling( particles, weights )

    M = size(particles, 1);
    tmp = zeros(M,4);

    w = weights(:);
    s = sum(w);
    if s <= 0 || ~isfinite(s)
        w = ones(M,1)/M;
    else
        w = w / s;
    end

    % Funcao de distribuicao acumulada
    c = cumsum(w);

    % Limiar inicial u1 ~ U(0, 1/M]
    u = rand/M;
    i = 1;

    for j = 1:M
        % Pula ate o proximo limiar ser alcancado
        while u > c(i) && i < M
            i = i + 1;
        end
        tmp(j,:) = particles(i,:);   % insere
        tmp(j,4) = w(i);             % mantem o peso da particula escolhida
        u = u + 1/M;                 % incrementa limiar
    end
end
