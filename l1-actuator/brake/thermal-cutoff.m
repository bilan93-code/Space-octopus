% Ground winding thermostat and wetting harness. The 250 ms pull timeout is separate.
clear
Vlo=3.135; Vhi=3.465; Rwet=47; Rseries=1000; Rdown=22000; tol=0.01;
Iwetmin=Vlo/(Rwet*(1+tol));
Pwetmax=Vhi^2/(Rwet*(1-tol));
Vclearmin=Vlo*(Rdown*(1-tol))/(Rseries*(1+tol)+Rdown*(1-tol));
Ifaultmax=Vhi/(Rseries*(1-tol));
Tnormal=81.86; Tfirst=85; Tlast=95; Tceiling=100;
fprintf('3.3V rail +/-5%%. Minimum contact wetting %.2f mA, maximum resistor dissipation %.3f W.\n',1000*Iwetmin,Pwetmax)
fprintf('Healthy latch-clear minimum %.3f V. Worst ground-fault sink via harness %.2f mA.\n',Vclearmin,1000*Ifaultmax)
fprintf('Normal modeled margin to earliest trip %.2f K; hot spot, lag, uncertainty and afterheat allowance above latest trip %.2f K.\n',Tfirst-Tnormal,Tceiling-Tlast)
assert(Iwetmin>0.050 && Pwetmax<0.5 && Vclearmin>0.7*Vlo && Ifaultmax<0.004)
