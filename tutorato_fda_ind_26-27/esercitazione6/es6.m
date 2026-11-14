clc
clear
close all
%% Esercitazione 6

%% Da rivedere prima argomento su libro controlli

s = tf('s');

tau_zero_vec = [-20, -5, -0.1, 5, 20];
t_f = 100;

figure(1)
ax1 = subplot(1,1,1); hold(ax1, 'on')

title(ax1, "Risposta allo scalino al variare di tau"), xlabel(ax1, ...
    "Time [s]"), ylabel(ax1,'y')


for i = 1:length(tau_zero_vec)
    tau_zero = tau_zero_vec(i);
    sys = tf(10*(1+tau_zero*s)/(1+10*s));
    t_ass = -tau_zero;
    [y, t] = step(sys, t_f);
    plot(ax1, t, y, 'DisplayName', sprintf('tau = %g' , tau_zero))

    drawnow
end
legend(ax1, 'show')