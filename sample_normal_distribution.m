function [x] = sample_normal_distribution(b)

    x = 0;

    for i = 1:12
        x = x + b*(1 - 2*rand);
    end
    
    x = 0.5*x;
    
end
