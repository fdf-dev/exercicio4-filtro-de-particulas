%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Funcao para implementar a reamostragem das particulas utilizando o
% algoritmo Low_variance_sampler
% Entrada:
%       particles = Conjunto de particulas contendo:
%                       particles(i,1) = posicao em x
%                       particles(i,2) = posicao em y
%                       particles(i,3) = orientacao theta
%                       particles(i,4) = peso das particulas
%       weights = vetor com os novos pesos
% Saida:
%       tmp = Novo conjunto de particulas reamostradas.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function tmp = low_variance_sampler( particles, weights )

    % Pega o tamanho do conjunto de particulas
    M = size(particles, 1);
    tmp = zeros(M,4);

    %------------------- Algoritmo Low_variance_sample --------------------
    % pag 86 of the Probabilistic Robotics book
    w = weights(:);
    s = sum(w);
    if s <= 0 || ~isfinite(s)
        w = ones(M,1)/M;           % pesos invalidos: assume uniformes
    else
        w = w / s;                 % normaliza
    end

    r = rand/M;                    % r ~ U(0, 1/M)
    c = w(1);                      % soma acumulada
    i = 1;
    for m = 1:M
        u = r + (m-1)/M;
        while u > c && i < M
            i = i + 1;
            c = c + w(i);
        end
        tmp(m,:) = particles(i,:);
        tmp(m,4) = w(i);               % mantem o peso da particula escolhida
    end
    %----------------------------------------------------------------------
end
