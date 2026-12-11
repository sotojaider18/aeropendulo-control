clc
clf
clear all
close all

num=[-11.75 0.2961];   

den=[1 3.568 8.481e-5];


Gp=tf(num,den)
%%
figure(1)
bode(Gp)
grid on

ki= 0.00005
kp= 0.2
numc=[kp ki/kp];

denc=[1 0];

Gc=tf(numc,denc)


GL=Gp*Gc

figure(2)
bode(GL)
grid on

figure(3)
nyquist(GL)
grid on