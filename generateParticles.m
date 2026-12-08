%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Funcao geradora de particulas aleatorias
% Entrada:
%       m = numero de particulas
%       map = imagem binaria do mapa
% Saida:
%       particles = particulas sorteadas aleatoriamente
%                   em toda a dimensão do mapa com os 
%                   seguintes parametros (x, y, theta, 
%                   weigth)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function particles = generateParticles(m, map)

    % Retorna a dimensao da imagem
    [lin,col] = size(map);
    
    particles = zeros(m, 4);
    
    i = 1;
    while (i <= m)
        % Sorteia o x
        x = col*rand;
        if (x <= 1)   
            x = 1;
        elseif (x>=col)
            x = col;
        end
        
        % Sorteia o y
        y = lin*rand;
        if (y<=1)
            y = 1;
        elseif (y>=lin)
            y = lin;
        end
        
        % Sorteia a orientacao
        th = 2*pi*rand;
        
        % Salva se for um valor valido (onde 1 representa area navegavel)
        if (map(round(y), round(x)) == 1)
            
            particles(i,1) = x;
            particles(i,2) = y;
            particles(i,3) = th; % orientacao
            particles(i,4) = 1/m; % peso das particulas
            
            % proxima particula
            i = i+1;
        end
    end
end