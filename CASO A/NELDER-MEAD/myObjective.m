% Archivo: myObjective.m (CORRECTO)
function f = myObjective(x)
    n = 5;
    divisor = sqrt((1:n)');  % Vector columna
    f = 1 + (1/4000) * sum(x.^2) - prod(cos(x ./ divisor));
end
