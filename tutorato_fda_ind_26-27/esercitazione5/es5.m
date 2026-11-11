%% Esercitazione 5 - Modello compartimentale

% Il farmaco può essere somministrato sia tramite ingestione che tramite
% iniezione. L'obbiettivo è che il farmaco entri in circolo nel sangue.
% Attraverso l'iniezione l'entrata è immediata. Attraverso l'ingestione è
% necessario aspettare del tempo (k1).
% Il farmaco a un certo punto inizierà a essere eliminato dal sangue.
% Descriviamo ciò attraverso un modello compartimentale.
% Il sistema viene diviso in compartimenti, in questo caso due: tratto
% gastrointestinale e compartimento ematico.
clc
clear
close all

%% Es1 sola iniezione => u1 = 0

k1 = 1; % k1*x1 è ci dice quanto farmaco presente nel tratto
       % gastrointestinale viene assorbito (o eliminato) in un'ora.
k2 = 0.5;
b1 = 0.5;
b2 = 1;


A = [-k1, 0
    k1, -k2];
B = [0, 0; 0, b2];
C = [0, 1];
D = 0;

sys = ss(A, B, C, D);

% Studiamo la raggiungibilità: Il valore di uno stato è raggiungibile se
% esistono un istante di tempo finito t_r, e un ingresso u_r definito tra 0
% e t_r tale che il movimento forzato dello stato generato da u_r raggiunge
% in t_r quel valore.
% La raggiungibilità dipende dalle matrici A e B perché sono quelle
% presenti nel movimento forzato dello stato.
% Per studiare la raggiungibilità costruiamo la matrice di raggiungibilità
% a partire da A e B. Il sistema è completamente raggiungibile se e solo se
% il rango della matrice di raggiungibilità è pari al numero degli stati.

m_r = ctrb(sys);
if rank(m_r) == size(A, 1) 
    disp("Il sistema è completamente raggiungibile");
else
    disp("Il sistema non è completamente raggiungibile");
end 

% Il sistema considerando la sola iniezione non è completamente
% raggiungibile. Ha senso considerando che u1 = 0 e quindi non ho controllo
% su x1.

% Studiamo l'osservabilità. Il valore di uno stato x_o del sistema si dice non
% osservabile se per qualunque t_o finito, il movimento libero dell'uscita
% generato da x_o risulta 0. Un sistema privo di stati non osservabili si
% dice completamente osservabile.
% E' evidente che l'osservabilità dipende dalle matrice presenti nel
% movimento libero dell'uscita: C e A. Per capire se un sistema è
% completamente osservabile dobbiamo studiare il rango della matrice di
% osservabilità ottenuta a partire da C e A. Se il suo rango è pari al
% numero di stati allora il sistema è completamente osservabile. E' un se e
% solo se.

m_o = obsv(sys);
if rank(m_o) == size(A, 1) 
    disp("Il sistema è completamente osservabile");
else
    disp("Il sistema non è completamente osservabile");
end

% Il sistema con sola iniezione è completamente osservabile.
% Neanche qui siamo molto stupiti considerando che x2, l'uscita, tiene
% conto sia di x1 che x2 stesso.

% Ora calcoliamo la funzione di trasferimento. Si ricorda che la funzione
% di trasferimento essendo una relazione ingresso-uscita del sistema
% rappresenta solamente la parte raggiungibile e osservabile del sistema.

transfer_function = tf(sys)

% La matrice A ha due autovalori: -0.5 e -1.
% La funzione di trasferimento ha un polo in -0.5. Quindi -0.5 è un
% autovalore raggiungibile e osservabile.
% -1 è un autovalore non raggiungibile ma osservabile, e siccome è
% as.stabile (è negativo), in ogni caso non precluderebbe l'analisi della
% stabilità attraverso la funzione di trasferimento. 

%% Es2 sola ingestione => u2 = 0.

B2 = [b1, 0; 0, 0];
C2 = [1, 0];

sys2 = ss(A, B2, C2, D);

% Nota che adesso abbiamo la possibiltà di aumantare la concentrazione di
% farmaco in entrambi i due compartimenti attraverso l'ingestione.
% Questa volta la trasformata d'uscita riguarda la concentrazione di
% farmaco nel tratto gastrointestinale.

% Ci aspettiamo adesso che il sistema sia completamente raggiungibile.

m_r2 = ctrb(sys2);
if rank(m_r2) == size(A, 1) 
    disp("Il sistema è completamente raggiungibile");
else
    disp("Il sistema non è completamente raggiungibile");
end 

% Lo è.

% Ci aspettiamo adesso di non poter osservare più la componente x2 dello
% stato perché in uscita vediamo solo x1 che non è influenzata da x2.

m_o2 = obsv(sys2);
if rank(m_o2) == size(A, 1) 
    disp("Il sistema è completamente osservabile");
else
    disp("Il sistema non è completamente osservabile");
end

% Il sistema non è completamente osservabile, infatti guardando il
% movimento libero dell'uscita partendo da [0;10], questo parte da 0 e
% rimane a 0. Ciò che viene plottato è x1 che come già detto non dipende da
% x2.
initial(sys2, [0;10])


%% Es3

% clear
% clc
% close all

% Ci viene data una funzione di trasferimento con nessuno 0. Questa è
% moltiplicata da un fattore 2*(ω_n)^2. ω_n è la pulsazione naturale
% dell'unica coppia di poli complessi e coniugati della funzioni. E' la
% frequenza per cui nel diagramma di bode iniziano ad avere effetto sul
% modulo e sulla fase.
% I coefficienti del denominatore sono, partendo da quello corrispondente
% la grado maggiore: 1, 0.4*ω_n, (ω_n)^2.
% In questo caso lo smorzamento della coppia di poli complessi e coniugati
% è 0.4/2 = 0.2. Lo smorzamento ci dice quanto i poli sono immaginari, sul
% piano di Gauss è il coseno dell'angolo compreso tra l'asse reale e il
% polo. Se lo smorzamento è nullo allora significa che il polo (e quindi
% anche il suo coniugato) è sull'asse immaginario. Questo ci fa già capire
% che la risposta non oscillerà indefinitamente.

% Il primo punto ci richiede di calcolare ω_n tale che il tempo di
% assestamento della risposta allo scalino al 99% valga circa 5 sec.

% Iniziamo calcolando il guadagno a regime: G(0) = mu = 2.
% Se l'ingresso è uno scalino di ampiezza 1 allora a regime l'uscita y sarà
% uguale a 2.

% Se il sistema fosse del primo ordine posso riscrivere y(t) quando
% l'ingresso è uno scalino di ampiezza 1 come y(t) = G(0) * (1-e^at)

% Quindi in questo caso posso calcolare il tempo di assestamento al 99%
% indipendentemente da G(0).
% y(t_ass) = G(0) * (1-e^at_ass) = (0.99 * y(+inf)) = 0.99 * G(0).
% t_ass = 1/a * ln(0.01).
% a = -1/tau, tau > 0 è la costante di tempo del polo.
% Possiamo quindi ottenerla come tau = -t_ass /ln(0.01) = t_ass/ln(100)

% Ora ragioniamo col sistema del secondo ordine che in questo esercizio ha
% una coppia di poli complessi coniugati.
% Si può dimostrare che l'espressione di questi poli è p = -psi*w_n ±
% jw_n*sqrt(1-psi^2), psi è lo smorzamento.
% Si può dimostrate che la risposta allo scalino di un sistema del secondo
% ordine con una coppia di poli complessi e coniugati è proporzionale a
% e^psi*w_n*t * sin(...). e^psi*w_n*t gioca lo stesso ruolo di e^at.
% Dunque a = -psi_wn = -1/tau => tau = 1/psi*w_n = t_ass/ln(100)
% Ma allora w_n = ln(100) / (psi * t_ass)

smorzamento = 0.4/2; %psi

t_ass = 5;
w_n = (log(100) /(smorzamento*t_ass))

num = 2*w_n*w_n;
den = [1, 0.4*w_n, (w_n)^2];

sys3 = tf(num, den);
eig(sys3)

Tf = 10;
mu = dcgain(sys3);
[y,t]=step(sys3,Tf);
plot(t,y,'LineWidth',3)
hold on
line([0 Tf], 0.99*mu*[1 1], 'Color','y') % line draws a straight line passing
% through (0 0.99*mu*1) and (Tf, 0.99*mu*1)
line([0 Tf], 1.01*mu*[1 1], 'Color','r')
line([t_ass t_ass], [0 1.01*mu], 'Color','b')
grid on

se = 100*((max(y) - dcgain(sys3))/dcgain(sys3));