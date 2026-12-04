% Round-only physical interlock model and comparator/clear margins.
% Run in this folder: runmat --offline - < brake_interlock.m
sch=fileread('../../electronics/controller.circuit');
bom=fileread('../../electronics/bom.tsv');
required={'component BR_U2 = { part = "TLV3011BIDBVR" }','component BR_R26 = { part = "RC0805FR-0713K3L" }','component BR_R27 = { part = "RC0805FR-07100KL~BR" }','net.BR_TRIP, BR_U2.P3, BR_R26.P2, BR_R27.P1','net.BR_CS, BR_U1.P5, BR_U2.P4, BR_U8.P4, BR_R20.P1','BR_J9.P2, BR_U2.P1, BR_U3.P1, BR_U4.P1, BR_U5.P1, BR_U6.P1, BR_R10.P1','net.BR_NREQ, BR_U6.P2, BR_Q3.P3, BR_R13.P1','net.BR_CLK, BR_U6.P3, BR_U11.P4','net.BR_PERMIT, BR_U7.P3, BR_U7.P4, BR_U9.P4, BR_R16.P1','net.BR_RUN, BR_U7.P6, BR_U9.P2, BR_R15.P1','net.BR_GATE_DR, BR_U9.P7, BR_R17.P1','net.BR_PVDR, BR_U9.P5, BR_R19.P1'};
for i=1:numel(required); assert(contains(sch,required{i})); end
assert(contains(bom,sprintf('BR_U2\tTI\tTLV3011BIDBVR\t')));
assert(contains(bom,sprintf('BR_R26\tYageo\tRC0805FR-0713K3L\t')));
% State of the async-clear DFF, then both combinational command paths.
% A reset-button edge clocks NOT REQUEST. Wired low clear always takes priority.
% Columns: q_previous, 24ok, 12ok, 3v3ok, thermostop_closed, current_ok,
% manual_rising_edge, release_request, chopper_comparator_on.
z=0:511; flags=zeros(9,numel(z));
for j=1:9; flags(j,:)=mod(floor(z/2^(j-1)),2); end
q=logical(flags(1,:)); clr=all(flags(2:6,:)==1); edge=logical(flags(7,:)); request=logical(flags(8,:)); chop=logical(flags(9,:));
armed=clr & ((q & ~edge) | (~request & edge)); bypass=armed & request; main=bypass & chop;
assert(~any(armed(~clr)) && ~any(main(~clr)) && ~any(bypass(~clr)));
assert(~any(main(~request)) && ~any(main(~chop)) && ~any(armed(~q & ~edge)));
assert(sum(main)==1 && sum(bypass)==2 && sum(armed)==8);
% Distinguish an electrical command from welded semiconductor conduction.
fprintf('Schematic/BOM interlock bindings %d. Exhaustive static states %d. Q1 drive %d; Q2 drive %d. All five clear sources dominate a simultaneous arm edge.\n',numel(required)+2,numel(z),sum(main),sum(bypass));
% Reference bounds include line/load/temp allowance; comparator aggregate +/-20mV.
% Divide actual 1% BR_R5/6 (150k/10k), BR_R7/8 (64.9k/10k), BR_R26/27.
reflo=1.198; refhi=1.286; voff=.020; tol=.01;
for top=[150 64.9]
 low=(reflo-voff)*(1+top*(1-tol)/(10*(1+tol)));
 high=(refhi+voff)*(1+top*(1+tol)/(10*(1-tol)));
 fprintf('Brake UV %.1fk/10k: earliest-to-latest DC threshold %.3f..%.3f V.\n',top,low,high);
end
rmin=.03*.98; rmax=.03*1.02; gmin=20*.9975; gmax=20*1.0025; vinerr=100e-6;
% BR_U3/U4 retain the original independent references above. BR_U2 now uses B.
reflo=1.212; refhi=1.271;
bmin=100*.99/(100*.99+13.3*1.01); bmax=100*1.01/(100*1.01+13.3*.99);
ilo=((reflo*bmin-voff)/gmax-vinerr)/rmax; ihi=((refhi*bmax+voff)/gmin+vinerr)/rmin;
V=25.2; L=.30; t=25e-6; iadd=V*t/L; residual=2-ihi-iadd;
fprintf('Nominal trip %.5f A; static %.5f..%.5f A. At intact Lmin %.2f H and TOTAL 25us delay, upper %.5f A.\n',1.242*100/113.3/.60,ilo,ihi,L,ihi+iadd);
fprintf('If delay starts only after a specified comparator overdrive, remaining permissive overdrive at that corner %.2f mV.\n',1000*residual*rmin*gmin);
for od=[.005 .010 .020]
 fprintf('Overdrive %.0fmV + 25us subsequent lag: conditional %.5f A peak.\n',1000*od,ihi+od/(gmin*rmin)+iadd);
end
assert(ilo>1.69 && ihi+.020/(gmin*rmin)+iadd<2);
% Current-limited source may still have a charged output capacitor. The
% conduction path is a series C-R-L circuit after source disconnection. For
% underdamped cases, use the exact solution and first zero of di/dt. This is
% a sensitivity for an OUTSIDE supply/cable capacitance, not the populated C15.
for cap=[1e-6 10e-6 100e-6 1000e-6]
 Ls=20e-6; R=.10; alpha=R/(2*Ls); wd=sqrt(1/(Ls*cap)-alpha^2);
 tp=atan(wd/alpha)/wd; peak=V/(Ls*wd)*exp(-alpha*tp)*sin(wd*tp);
 fprintf('Disconnected, charged external C %.0fuF, 20uH/0.1ohm short: unconstrained first peak %.2f A at %.1f us, E_C %.3f mJ.\n',cap*1e6,peak,tp*1e6,.5*cap*V^2*1000);
end
% External thermostat wiring 1k series / 22k pulldown. Sink assertion tested
% at the board when the external NC contact is closed; opening the contact
% discharges through only the on-board pulldown if all open drains remain off.
Vu=3.465; Rseries=990; Rlow=21780; Rhigh=22220; maxSink=Vu/Rseries;
vhi=3.135*Rlow/(1010+Rlow); voL=.2; low_load=(Vu-voL)/Rseries-voL/Rhigh;
fprintf('CLR_N released >=%.3f V; each of four open-drain silicon sources alone must sink %.3f mA at VOL=0.20 V under high feed. Short-circuit input <=%.3f mA.\n',vhi,1000*low_load,1000*maxSink);
for cap=[.1e-9 1e-9 10e-9]; fprintf('Thermostop opening, cable+input %.1f nF: to conservative 30%% VCC <=%.1f us after electrical contact separation.\n',cap*1e9,-Rhigh*cap*log(.3)*1e6); end
assert(vhi>.7*3.135 && low_load<.0035);
