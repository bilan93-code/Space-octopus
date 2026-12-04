% Separate model voltage screens, energy shape and hard-device thermal budget.
% A hard-device pass alone does not clear quiet switching, EMI or real hardware.
a=dlmread('sweep.csv',',',1,1);
e=dlmread('electrical.csv',',',1,1);
g=dlmread('criteria.csv',',',1,1);
budgets=readmatrix('../energy/release-curves.csv');
f=fopen('energy-screen.csv','w');fprintf(f,'id,corner,ron_ohm,roff_ohm,modeled_phase_A,carrier_Hz,static_transfer,hard_pair_budget_uJ,switching_proxy_uJ,raw_terminal_uJ,proxy_margin_uJ,listed_electrical_checks\n');
for fs=[12000 20000]
    for eta=[.75 .65]
        curve=budgets(budgets(:,1)==fs & abs(budgets(:,2)-eta)<.00001,:);
        assert(~isempty(curve));
        for i=1:size(a,1)
            cur=a(i,4);hi=max(curve(:,3));if cur>hi+.0006;continue;end
            b=interp1(curve(:,3),curve(:,4),min(cur,hi),'linear');
            fprintf(f,'c%03d,%d,%.5g,%.5g,%.4f,%.0f,%.2f,%.5f,%.5f,%.5f,%.5f,%d\n',i,a(i,1),a(i,2),a(i,3),cur,fs,eta,b,e(i,12),e(i,8),b-e(i,12),g(i,10));
        end
    end
end
fclose(f);
