%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Estima a pose do robo a partir das particulas (ANTES da reamostragem,
% quando os pesos ainda sao informativos).
% Entrada:  P = particulas (M x 4), frac = fracao das melhores (ex.: 0.1)
% Saida:    pose_max, pose_mean, pose_med = [x y theta]
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [pose_max, pose_mean, pose_med] = pose_estimates(P, frac)

    if nargin < 2, frac = 0.1; end

    % 1) Ponto de maxima probabilidade
    [~, idx] = sort(P(:,4), 'descend');
    pose_max = P(idx(1), 1:3);

    % Conjunto das particulas de maior probabilidade
    K   = max(5, round(frac*size(P,1)));
    top = P(idx(1:K), :);

    % 2) Media (angulo pela media circular)
    pose_mean = [mean(top(:,1)), mean(top(:,2)), ...
                 atan2(mean(sin(top(:,3))), mean(cos(top(:,3))))];

    % 3) Mediana (angulo mediano relativo ao da melhor particula)
    dth = atan2(sin(top(:,3) - pose_max(3)), cos(top(:,3) - pose_max(3)));
    pose_med = [median(top(:,1)), median(top(:,2)), pose_max(3) + median(dth)];
end
