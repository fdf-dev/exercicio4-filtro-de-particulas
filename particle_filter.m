%%-------------------------------------------------------------------------
%%  Programa desenvolvido por Danilo Alves de Lima para fins
%%  didáticos de graduação e pós-graduação na Universidade
%%  Federal de Lavras - UFLA
%%-------------------------------------------------------------------------

% Limpa espaço de trabalho e variáveis de ambiente
clear all, close all, clc;

%% Imagem representando o ambiente
map_filename = 'icex_4.pgm';

% Carrega a imagem do mapa e a binariza (0 e 1, onde 1 representa regiao 
% navegavel)
map = imread(map_filename);
map = im2bw(map, graythresh(map));

% Define a escala do mapa em metros por pixel
scale_map = 0.0962; % m/px

% Delta t (menor variacao de tempo)
dt = .1;

%%
%----------- Simula as posicoes de movimento do robo no ambiente ----------
% Anda reto (esquerda para direita)
n = 80;
x = linspace(36, 389, n);
y = linspace(119, 119, n);
th = linspace(0, 0, n);

% Gira -90 graus (horario)
n = 5;
x = [x linspace(389, 389, n)];
y = [y linspace(119, 119, n)];
th = [th linspace(0, -pi/2, n)];

% Anda reto (cima para baixo)
n = 80;
x = [x linspace(389, 389, n)];
y = [y linspace(119, 347, n)];
th = [th linspace(-pi/2, -pi/2, n)];

% Gira -90 graus (horario)
n = 5;
x = [x linspace(389, 389, n)];
y = [y linspace(347, 347, n)];
th = [th linspace(-pi/2, -pi, n)];

% Anda reto (direita para esquerda)
n = 80;
x = [x linspace(389, 36, n)];
y = [y linspace(347, 347, n)];
th = [th linspace(-pi, -pi, n)];

% Gira -90 graus (horario)
n = 5;
x = [x linspace(36, 36, n)];
y = [y linspace(347, 347, n)];
th = [th linspace(pi, pi/2, n)];

% Anda reto (baixo para cima)
n = 80;
x = [x linspace(36, 36, n)];
y = [y linspace(347, 119, n)];
th = [th linspace(pi/2, pi/2, n)];

% Mapeamento das velocidades ao longo do trajeto (v, omega)
v = sqrt((diff(x)).^2 + (diff(y)).^2)./dt; % pixels/s
w = -diff(th)./dt; % rad/s

% configuracao inicial do robo (x, y, theta)
xc = x(1);
yc = y(1);
thc = 0;
%--------------------------------------------------------------------------
%%
%----------------- Inicializa o filtro de particulas ----------------------
% Numero de particulas
Np = 800;

% Sorteia as particulas iniciais
P = generateParticles(Np, map);

% Inicia vetor de pesos
wp = ones(Np, 1);

%%
%----------------------- Inicia a gravacao de video -----------------------
avi1 = VideoWriter('robot.avi');
avi1.FrameRate = 10;
open(avi1);
avi2 = VideoWriter('probabilidade.avi');
avi2.FrameRate = 10;
open(avi2);

fig1 = figure(1);
fig2 = figure(2);

% Barra de progresso
h = waitbar(0,'Please wait...');
%--------------------------------------------------------------------------

%%
% Loop do principal do Filtro de Particulas
for k = 1:length(v)
    
    % Atualiza barra de progresso
    waitbar(k/length(v), h)
    
    % Simula a medicao real do robo no mapa utilizando o modelo do sensor
    [xo,yo,ro] = measurementModel([xc yc], thc, map, scale_map);
    
    % Simula o movimento das particulas no mapa dado as velocidades (v,
    % omega) do robo real
    Ptemp = motionModel(v(k), w(k), P, map, dt); % v pixels/ dt
    
    % Realiza a medicao sensorial do laser para cada particula na nova 
    % posicao "imitando" o robo real
    for i = 1:Np
        % Realiza a medicao de cada particula no mapa
        [xmin, ymin, rmin] = measurementModel([Ptemp(i,1) Ptemp(i,2)], Ptemp(i,3), map, scale_map);

        % Define o peso das particulas como sendo a norma euclidiana da 
        % diferenca entre as medicoes da particula e do robo
        nr = norm(rmin - ro);
        if nr > 0
            wp(i) = (1/nr);
        else
            wp(i) = 100000000;
        end
    end
    
    % Normaliza o peso das particulas para representar a probabilidade 
    % w_i = p(z|x_i)
    wp = wp./sum(wp);
        
    % Realiza a reamostragem das partículas de menor peso (RE-SAMPLE)
    P = low_variance_sampler(Ptemp, wp);
    %P = systematic_sampling(Ptemp, wp);
    
    % Pose estimada pelo filtro de particulas (particula de maior prob.)
    [max_weigth, index] = max(P(:,4));
    pose_pf = P(index,:);
    %----------------------------------------------------------------------
    
    %----------------------- Imprime os resultados ------------------------
    figure(1);
    imshow(map); hold on;
    plot(xc, yc, 'ro'); % robo
    plot(xo, yo, 'm.', 'linewidth', 1);
    plot(P(:,1), P(:,2), 'bs'); 
    plot(pose_pf(:,1), pose_pf(:,2), '*g'); 
    hold off;
    xlabel('X');
    ylabel('Y');
    title(['t = ' num2str(k*dt)])
    
    %
    figure(2)
    stem3(P(:,1), P(:,2), P(:,4));
    axis([1 size(map,2) 1 size(map,1) 0 max(P(:,4))])
    xlabel('X');
    ylabel('Y');
    zlabel('p')
    title(['t = ' num2str(k*dt)])
    
    F1 = getframe(fig1);
    F2 = getframe(fig2);
    writeVideo(avi1,F1);
    writeVideo(avi2,F2);

    pause(.1)
    %----------------------------------------------------------------------
    
    % Atualiza a pose do robo
    xc = xc + cos(thc)*v(k)*dt;
    yc = yc + sin(thc)*v(k)*dt;
    thc = thc + w(k)*dt;
end

% Fecha os arquivos de video
close(h)
close(avi1);
close(avi2);
