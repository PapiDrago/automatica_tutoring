clc
clear
close all

%% Dall' esercitazione 7

%% Costanti del modello della vasca

A_r = 0.08; % area di fondo
h_u = -0.095; % [m]
A_u=43*10^(-6); % area rubinetto
g=9.81;

%q_u = A_u*sqrt(2*g*(h-h_u));

Tn_A=0:0.5:5; % Tensioni normalizzate (input) (breakpoint)
Q_A=10^(-6)*[0 8.8 24.6 42.0 57.1 72.4 86.1 102.3 117.6 132.0 144.9];

h_s = 0:0.01:0.2;
Tn_S = [4.5221 4.4452 4.2412 3.9653 3.7932 3.5179 3.2742 3.0624 2.8349 2.5936 2.3522 2.1423 1.9151 1.6591 1.4251 1.1892 0.9053 0.7329 0.4750 0.2664 0.0471];

%%3)
x0 = 0.1;
[x_bar, u_bar, y_bar, dx] = trim('nl_mdl', x0, [], [], [1], [], []);

[A,B,C,D] = linmod('nl_mdl', x_bar, u_bar);
sys = ss(A,B,C,D);
g_s = tf(sys);

%% Esercitazione 8

% G(s) = -0.007729/(s+0.002696)

% Criterio di Nyquist

nyquist(g_s);
[num,den] = tfdata(g_s, 'v'); % con l'argomento 'v' l'oggetto restituito
% dalla funzione è una tupla di vettori riga.

k = (1/(abs(dcgain(g_s)))-0.0001);
%-k*abs(num(2)/den(2))>-1
%k < 1/(abs(num(2)/den(2)));
r_s = k;
l_s = r_s*g_s;

nyquist(l_s);

bw_factor = 153;
k = (bw_factor-1)/dcgain(g_s);
r_s = k;
l_s = r_s*g_s;
f_s = l_s/(1+l_s);
bandwidth(f_s)/bandwidth(g_s)

figure
bode(g_s, l_s, f_s)
grid on
legend('G(s)', 'L(s)', 'F(s)', 'Location', 'southwest')
title('Bode di G, L e F')



% Criterio di Bode


dcgain(l_s) % > 0 ?
[Gm, Pm]=margin(l_s) % Pm > 0 ?

%% 4

T_inv_x = fliplr(Tn_S);
T_inv_y = fliplr(h_s);

%% 5

% Il sistema parte in condizioni nominali e con errore nullo poiché il
% setpoint è inizialmente 0.1 m (2.3522 V), ovvero pari all'uscita di equilibrio
% che è l'iniziale uscita del sistema.
% A t = 200 s il setpoint diventa A = 0.18 m (0.475 V).
% A t = 200 s quindi l'errore va da 0 a -1.8772 V (0.475-2.3522) corrispondente
% in metri a (0.18 m-0.10 m). E' questo il valore iniziale dell'errore
% durante il transitorio. Questo serve per comprendere che l'ampiezza dello
% scalino che perturba il sistema non è A = 0.18 m (0.475 V) ma la
% differenza tra il valore iniziale e finale dello scalino. Dunque
% l'ampiezza che useremo nel teorema del valore finale è -1.8772 V.
% Calcoliamo l'errore a transitorio esaurito usando il teorema
% del valore finale: lim s*E(s) = S(s)*Y_0(s) => s*S(s)*A/s =
% ((s + 0.002696)/(s + 0.4125)) * -1.8772 = -0.0123 V.

% Nota che siccome l'anello chiuso è privo di azione integrale, il livello
% della vasca non si assesta esattammente a 0.18 m.
% Infatti y_inf = lim sF_s = dcgain(F_s)* -1.8772 = -1.8649 V.
% Siamo partiti da 2.3522 V e quindi arriviamo a 2.3522 - 1.8649 = 0.4873 V
% che corrisponde a 0.4873 > 0.4750 (0.18 m).

%
f_s = minreal(f_s);
[num_f,den_f] = tfdata(f_s, 'v');
T_f = 1/den_f(2);
epsilon = 1;
t_a = -T_f* log(0.01*epsilon) % tempo di assestamento

5/bandwidth(f_s) % tempo di assestamento