%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Amostragem por rejeicao (rejection sampling).
% Entrada:
%       f    = handle da densidade (nao precisa estar normalizada)
%       a, b = intervalo de amostragem
% Saida:
%       q    = amostra com densidade proporcional a f em [a, b]
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function q = rejection_sampling(f, a, b)

    % Limite superior da densidade (envelope constante)
    fmax = 1.05 * max(f(linspace(a, b, 1000)));

    q = (a + b)/2;                 % valor de seguranca
    for it = 1:10000
        x = a + (b - a)*rand;      % proposta uniforme em [a,b]
        u = fmax*rand;             % altura uniforme em [0,fmax]
        if u < f(x)                % aceita se estiver sob a curva
            q = x;
            return;
        end
    end
end
