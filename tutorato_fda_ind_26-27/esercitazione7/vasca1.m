%% Esercitazione 7
clc
clear
close all

%% Il modello non lineare della vasca è ottenuto mediante un bilancio di
% massa di acqua: h_dot = 1/A_r * (q_e - (A_u*sqrt(2*g*(h-h_u)))).
% h è lo stato del sistema, è il livello [metri] di acqua nella vasca.
% q_e è la portata volumetrica [Volume/tempo] (l'ingresso del sistema) di
% acqua.
% g è il modulo dell'accelerazione di gravità-
% h_u è il livello dal fondo della vasca superiore rispetto all'area di
% fondo. L'onda sonora emessa dal sensore non riesce a percorrere tutta la
% profondità della vasca, al massimo riesce a percorrere la profondità fino
% a -(h_u) dal fondo della vasca.
% Si noti che q_u = (A_u*sqrt(2*g*(h-h_u))) è la portata di uscita dal
% rubinetto.

%% Costanti del modello della vasca

A_r = 0.08; % area di fondo
h_u = -0.095; % [m]
A_u=43*10^(-6); % area rubinetto
g=9.81;

%q_u = A_u*sqrt(2*g*(h-h_u));

% Usiamo una lookup table per descrivere l'attuatore.
% Una lookup table rappresenta un legame statico tra input e output.
% Nel caso della vasca l'attuatore è la pompa che introduce q_e.
% Lookup table attuatore (pompa)
Tn_A=0:0.5:5; % Tensioni normalizzate (input) (breakpoint)
Q_A=10^(-6)*[0 8.8 24.6 42.0 57.1 72.4 86.1 102.3 117.6 132.0 144.9]; % Portata volumetrica (output) (table data)
% Nota che l'ultimo valore di Q_A coincide con la portata massima della
% pompa.


% L'uscita del sistema è la misura, attraverso un sensore ad ultrasuoni,
% del livello della vasca. Questo sensore è anch'esso descritto attraverso
% una lookup table.
% Lookup table trasduttore (sensore a ultrasuoni)
h_s = 0:0.01:0.2; % livello vasca (input, breakpoint)
Tn_S = [4.5221 4.4452 4.2412 3.9653 3.7932 3.5179 3.2742 3.0624 2.8349 2.5936 2.3522 2.1423 1.9151 1.6591 1.4251 1.1892 0.9053 0.7329 0.4750 0.2664 0.0471];
% Tensione normalizzata (output, table data)
% Nota che l'ultimo valore di h_s coincide con la profondità della vasca
% (0.2 m).

%% 2)
A_step = 3.2;
x0 = 0.1;
% NB l'origine del riferimento con cui misuriamo il livello della vasca è
% fissato a +0.095 m rispetto al fondo.

% Dalla simulazione si evince una relazione inversa tra tensione del
% sensore e livello reale della vasca proprio come ci si aspetterebbe
% considerata la funzione descritta dalla lookup table.
% Infatti inizialmente il livello è 0 la tensione 4.5221 V, a regime il
% livello è 0.1412 m e infatti la tensione del sensore è 1.3971 V

%%3)
x0 = [0.1];
[x_bar, u_bar, y_bar, dx] = trim('nl_mdl', x0, [], [], [1], [], []);

% Ricorda che u_bar e y_bar sono tensioni, la portata volumetrica di
% equilibrio è  84.11 * 10^-6 a cui effettivamente corrisponde una tensione
% normalizzata di 2.9 V. Stesso discorso per il livello di equilibrio, la
% corrispondente tensione normalizzata è 2.9 V (y_bar).

[A,B,C,D] = linmod('nl_mdl', x_bar, u_bar);
sys = ss(A,B,C,D);
g_s = tf(sys);
bode(g_s);

% La banda passante è stata ottenuta a occhio guardando sul diagramma di
% bode del modulo. La frequenza che corrisponde a |G(0)|_db - 3 db è
% 0.0259. Questa è inversamente proporzional al tempo di assestamento che
% in questo caso coincide con la costante di tempo dell'unico polo della
% g(s) del sistema.

t_ass = -(5/eig(g_s));
bw = bandwidth(g_s);
%%4)

% Il primo scalino a regime è circa 2.956 V a cui corrisponde una portata
% volumetrica di 84.5*10^-6 m^3/s.
% Il secondo a regime è circa 3.22 V, a cui corrisponde una portata di 93.3
% * 10^-6 m^3/s.

% Ha senso che il livello si assesti a un valore più alto nel secondo caso.

% Inoltre nel primo caso la differentra il nonlineare e il linearizzato è
% minore rispetto alla differenza nel secondo caso. Non ci stupisce perché
% il linearizzato compie un errore maggiore tanto più ci si allontana dal
% punto usato per l'approssimazione.
