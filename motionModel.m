%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Funcao para implementar o modelo de movimento por velocidades de um robo
% nao-holonomico em um conjunto de particulas
% Entrada:
%       v = velocidade linear das particulas
%       omega = velocidade angular das particulas
%       particles = Conjunto de particulas contendo:
%                       particles(i,1) = posicao em x
%                       particles(i,2) = posicao em y
%                       particles(i,3) = orientacao theta
%                       particles(i,4) = peso das particulas
%       map = mapa binarizado
%       dt = intervalo de tempo (delta t) para realizar a simulacao
% Saida:
%       Ptemp = Novo conjunto de particulas com a pose atualizada.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Ptemp = motionModel(v, w, particles, map, dt)

    % Numero de particulas
    m = size(particles, 1);

    % Inicializa matriz para receber as particulas
    Ptemp = zeros(m,4);

    % Dimensao do mapa
    [lin, col] = size(map);

    % Parametros de ruido do modelo de movimento (AJUSTAR)
    % sigma_v     = a1*|v| + a2*|w|
    % sigma_w     = a3*|v| + a4*|w|
    % sigma_gamma = a5*|v| + a6*|w|
    alpha = [0.05 0.01 0.001 0.05 0.0005 0.001];

    % Para cada particula, atualiza o movimento
    for i = 1:m

        % Posicao atual da particula
        x = particles(i,1);
        y = particles(i,2);
        th = particles(i,3);

        %----- Implementa a funcao sample_motion_model(u_t,x_(t-1)) -------
        % x_(t-1) = (x, y, th)
        % x_t = (x_l, y_l, th_l)
        % u_t = (v, w)

        % Velocidades com ruido
        v_hat = v + sample_normal(0, alpha(1)*abs(v) + alpha(2)*abs(w));
        w_hat = w + sample_normal(0, alpha(3)*abs(v) + alpha(4)*abs(w));
        g_hat =     sample_normal(0, alpha(5)*abs(v) + alpha(6)*abs(w));

        if abs(w_hat) < 1e-6
            % Evita divisao por zero: movimento em linha reta
            x_l = x + v_hat*cos(th)*dt;
            y_l = y + v_hat*sin(th)*dt;
        else
            r = v_hat / w_hat;
            x_l = x - r*sin(th) + r*sin(th + w_hat*dt);
            y_l = y + r*cos(th) - r*cos(th + w_hat*dt);
        end
        th_l = th + w_hat*dt + g_hat*dt;
        %------------------------------------------------------------------

        % Se o movimento caiu fora do mapa ou entrou no obstaculo,
        % recalcula aleatoriamente
        if ( (x_l>col) || (y_l>lin) || (x_l<1) || (y_l<1) || (map(round(y_l), round(x_l)) == 0) )

            % Gera um particula aleatoriamente
            Paux = generateParticles(1, map);

            % Particulas temporarias
            Ptemp(i,1) = Paux(1,1);
            Ptemp(i,2) = Paux(1,2);
            Ptemp(i,3) = Paux(1,3);
        else
            % Particulas temporarias
            Ptemp(i,1) = x_l;
            Ptemp(i,2) = y_l;
            Ptemp(i,3) = th_l;
        end

        % Definicao do peso da particula
        Ptemp(i,4) = particles(i,4);
    end
end

% Amostragem da normal N(mu, sigma^2) pela soma de 12 uniformes (item 2.1)
function s = sample_normal(mu, sigma)
    s = mu + sigma * (sum(rand(1,12)) - 6);
end
