%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Funcao para implementar o modelo de medicao de um sensor laser
% Entrada:
%       p = posicao (x,y) do robo no mapa
%       theta = orientacao do robo no mapa
%       map = mapa binarizado
%       scale = escala do mapa em metros por pixel
% Saida:
%       x_min = vetor contendo posicao x do mapa onde detectou-se o
%               obstaculo para cada uma das n leituras do sensor laser.
%       y_min = vetor contendo posicao y do mapa onde detectou-se o
%               obstaculo para cada uma das n leituras do sensor laser.
%       r_min = vetor contendo a distancia entre o robo e a posicao do mapa
%               onde detectou-se o obstaculo para cada uma das n leituras
%               do sensor laser.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [xmin, ymin, rmin] = measurementModel(p, theta, map, scale)

    % Numero de leituras do laser
    n = 30;

    % Dimensao do mapa
    [lin, col] = size(map);

    % Posicoes do robo
    x = p(1);
    y = p(2);

    % Vetor de angulos de leitura do laser
    th = (theta-(pi/2)):pi/(n-1):(theta+(pi/2));

    %----------------------- Parametros do sensor -------------------------
    dmax = round(10/scale); % maxima distancia do laser (10 metros em pixels)
    d = 1;                  % Resolucao do laser (px)
    z_max = dmax;
    %----------------------------------------------------------------------

    r = d:d:dmax; % vetor de resolucao

    % Inicializa variaveis
    rmin = zeros(size(th))+dmax;
    xmin = x+(dmax*cos(th));
    ymin = y+(dmax*sin(th));

    % Para cada angulo
    for j = 1:length(th)
        % Implementa o algoritmo Ray Casting
        for i = 1:length(r)

            % Posicao de colisao
            px = x+(r(i)*cos(th(j)));
            py = y+(r(i)*sin(th(j)));

            % Verifica colisao com o mapa
            if ( (px>col) || (py>lin) || (px<1) || (py<1) || (map(round(py), round(px)) == 0) )
                break;
            end
        end

        %-------- r(i) e o valor de z_k* (z_kstar) pelo ray casting -------
        z_kstar = r(i);

        %---------------- Modelo completo + rejection sampling ------------
        % Densidade p(z_k | x_t, m) = mistura de p_hit, p_unexp, p_max, p_rand
        f = @(z) measurement_pdf(z, z_kstar, z_max);

        % Amostra a leitura q (medida ruidosa) da densidade
        q = rejection_sampling(f, 0, z_max);
        %------------------------------------------------------------------

        % Posicao de colisao
        px = x+(q*cos(th(j)));
        py = y+(q*sin(th(j)));

        rmin(j) = q;
        xmin(j) = px;
        ymin(j) = py;
    end
end
