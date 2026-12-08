clc; clear; close all;

samples = 1000;

a1=0.01;
a2=0.05;
a3=0.01;
a4=0.05;
a5=0.0001;
a6=0.0005;

x = 0;
y = 0;
th = pi/4;
v=40;
w=pi/45;
dt = 1;

figure (1)
plot(x,y,'r*')

for i=1:samples
    
    x = 0;
    y = 0;
    th = pi/4;
    
    for j = 1:4
    
        v_cha = v + sample_normal_distribution(a1*abs(v) + a2*abs(w));
        w_cha = w + sample_normal_distribution(a3*abs(v) + a4*abs(w));
        gama = sample_normal_distribution(a5*abs(v) + a6*abs(w));

        if(w_cha ~= 0)
            x = x - v_cha*sin(th)/w_cha + v_cha*sin(th + w_cha*dt)/w_cha;
            y = y + v_cha*cos(th)/w_cha - v_cha*cos(th + w_cha*dt)/w_cha;    
        end
        
        th = th + w_cha*dt + gama*dt;
        th = mod(th, 2*pi);
        
        figure (1)
        
        hold on;
        plot(x,y,'.b')
        hold off;
    end
end

