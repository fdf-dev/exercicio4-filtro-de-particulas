%%-------------------------------------------------------------------------
%%  Versao do particle_filter.m (Danilo Alves de Lima, UFLA) adaptada para
%%  a Atividade 4: escolha do reamostrador, tres estimadores de pose,
%%  comparacao com o ground truth e salvamento dos resultados.
%%-------------------------------------------------------------------------
clear all, close all, clc;

%% ------------------- Configuracao do experimento ------------------------
resampler  = 'low_variance';   % 'low_variance' ou 'systematic'
Np         = 800;              % numero de particulas
seed       = 1;                % semente (mesma semente = comparacao justa)
make_video = false;            % true grava robot.avi e probabilidade.avi
show_plots = true;             % false deixa a execucao bem mais rapida
frac_top   = 0.1;              % fracao das melhores particulas (media/mediana)
rng(seed);

%% Imagem representando o ambiente
map_filename = 'icex_4.pgm';
map = imread(map_filename);
map = binarize_map(map);   % 1 = navegavel (sem Image Processing Toolbox)
scale_map = 0.0962; % m/px
dt = .1;

%% ---------- Simula as posicoes de movimento do robo no ambiente ---------
n = 80;
x = linspace(36, 389, n);  y = linspace(119, 119, n);  th = linspace(0, 0, n);
n = 5;
x = [x linspace(389, 389, n)];  y = [y linspace(119, 119, n)];  th = [th linspace(0, -pi/2, n)];
n = 80;
x = [x linspace(389, 389, n)];  y = [y linspace(119, 347, n)];  th = [th linspace(-pi/2, -pi/2, n)];
n = 5;
x = [x linspace(389, 389, n)];  y = [y linspace(347, 347, n)];  th = [th linspace(-pi/2, -pi, n)];
n = 80;
x = [x linspace(389, 36, n)];   y = [y linspace(347, 347, n)];  th = [th linspace(-pi, -pi, n)];
n = 5;
x = [x linspace(36, 36, n)];    y = [y linspace(347, 347, n)];  th = [th linspace(pi, pi/2, n)];
n = 80;
x = [x linspace(36, 36, n)];    y = [y linspace(347, 119, n)];  th = [th linspace(pi/2, pi/2, n)];

v = sqrt((diff(x)).^2 + (diff(y)).^2)./dt; % pixels/s
w = -diff(th)./dt;                          % rad/s

xc = x(1);  yc = y(1);  thc = 0;

%% ------------------ Inicializa o filtro de particulas -------------------
P  = generateParticles(Np, map);
wp = ones(Np, 1);

K = length(v);
gt        = zeros(K,3);   % ground truth (pose real do robo)
path_max  = zeros(K,3);   % estimativa: particula de maior probabilidade
path_mean = zeros(K,3);   % estimativa: media das melhores particulas
path_med  = zeros(K,3);   % estimativa: mediana das melhores particulas

if make_video
    avi1 = VideoWriter('robot.avi');         avi1.FrameRate = 10; open(avi1);
    avi2 = VideoWriter('probabilidade.avi'); avi2.FrameRate = 10; open(avi2);
end
if show_plots
    fig1 = figure(1);
    fig2 = figure(2);
end
h = waitbar(0,'Please wait...');

%% ---------------- Loop principal do Filtro de Particulas ----------------
for k = 1:K

    waitbar(k/K, h)
    gt(k,:) = [xc yc thc];

    % Medicao "real" do robo
    [xo,yo,ro] = measurementModel([xc yc], thc, map, scale_map);

    % Movimento das particulas
    Ptemp = motionModel(v(k), w(k), P, map, dt);

    % Medicao de cada particula e calculo dos pesos
    for i = 1:Np
        [xmin, ymin, rmin] = measurementModel([Ptemp(i,1) Ptemp(i,2)], Ptemp(i,3), map, scale_map);
        nr = norm(rmin - ro);
        if nr > 0
            wp(i) = (1/nr);
        else
            wp(i) = 100000000;
        end
    end
    wp = wp./sum(wp);

    % ---- Estimativas da pose (ANTES da reamostragem, com os pesos wp) ----
    Ptemp(:,4) = wp;
    [pe_max, pe_mean, pe_med] = pose_estimates(Ptemp, frac_top);
    path_max(k,:)  = pe_max;
    path_mean(k,:) = pe_mean;
    path_med(k,:)  = pe_med;
    pose_pf = pe_max;

    % ---- Reamostragem ----
    if strcmp(resampler, 'systematic')
        P = systematic_resampling(Ptemp, wp);
    else
        P = low_variance_sampler(Ptemp, wp);
    end

    %----------------------- Imprime os resultados ------------------------
    if show_plots
        figure(1);
        show_map(map); hold on;
        plot(xc, yc, 'ro');
        plot(xo, yo, 'm.', 'linewidth', 1);
        plot(P(:,1), P(:,2), 'bs');
        plot(pe_max(1),  pe_max(2),  '*g');
        plot(pe_mean(1), pe_mean(2), 'xc', 'linewidth', 2);
        plot(pe_med(1),  pe_med(2),  '+y', 'linewidth', 2);
        hold off;
        xlabel('X'); ylabel('Y');
        title(['t = ' num2str(k*dt) ' (' resampler ')'])

        figure(2)
        stem3(P(:,1), P(:,2), P(:,4));
        axis([1 size(map,2) 1 size(map,1) 0 max(P(:,4))])
        xlabel('X'); ylabel('Y'); zlabel('p')
        title(['t = ' num2str(k*dt)])

        if make_video
            writeVideo(avi1, getframe(fig1));
            writeVideo(avi2, getframe(fig2));
        end
        pause(.01)
    end

    % Atualiza a pose do robo real
    xc = xc + cos(thc)*v(k)*dt;
    yc = yc + sin(thc)*v(k)*dt;
    thc = thc + w(k)*dt;
end

close(h)
if make_video, close(avi1); close(avi2); end

%% ------------------------ Erros e graficos ------------------------------
err = @(p) sqrt((p(:,1)-gt(:,1)).^2 + (p(:,2)-gt(:,2)).^2) * scale_map; % metros
e_max = err(path_max);  e_mean = err(path_mean);  e_med = err(path_med);

fprintf('--- %s | Np = %d | semente = %d ---\n', resampler, Np, seed);
fprintf('Maxima prob.: RMSE = %.3f m | erro final = %.3f m\n', rms(e_max),  e_max(end));
fprintf('Media:        RMSE = %.3f m | erro final = %.3f m\n', rms(e_mean), e_mean(end));
fprintf('Mediana:      RMSE = %.3f m | erro final = %.3f m\n', rms(e_med),  e_med(end));

figure(3); show_map(map); hold on;
plot(gt(:,1),        gt(:,2),        'k', 'LineWidth', 2);
plot(path_max(:,1),  path_max(:,2),  'r');
plot(path_mean(:,1), path_mean(:,2), 'b');
plot(path_med(:,1),  path_med(:,2),  'g');
legend('Ground truth','Maxima probabilidade','Media','Mediana');
title(['Caminhos estimados - ' resampler ' (Np = ' num2str(Np) ')']);

figure(4); hold on; grid on;
t = (1:K)*dt;
plot(t, e_max, 'r', t, e_mean, 'b', t, e_med, 'g');
xlabel('t [s]'); ylabel('erro de posicao [m]');
legend('Maxima probabilidade','Media','Mediana');
title(['Erro em relacao ao ground truth - ' resampler]);

save(['res_' resampler '_Np' num2str(Np) '.mat'], ...
     'gt','path_max','path_mean','path_med','e_max','e_mean','e_med');
