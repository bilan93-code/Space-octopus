raw=readmatrix('operating.csv','NumHeaderLines',1);
% Column 6 begins winding temperature. Compare individual component maxima.
for mode=[0 1 2]
    c4=raw(raw(:,1)==6 & raw(:,2)==4 & raw(:,3)==45 & raw(:,4)==mode,:);
    c3=raw(raw(:,1)==6 & raw(:,2)==3 & raw(:,3)==45 & raw(:,4)==mode,:);
    assert(size(c4,1)>0 && size(c3,1)>0);
    if mode==1
        coarse=c3(mod(c3(:,5),10)==0,:);fine=c3;
        delta=max(fine(:,6:13),[],1)-max(coarse(:,6:13),[],1);
        fprintf('3mm peak temperature uplift 10 to 5 degree locked grid: ');fprintf('%.5f ',delta);fprintf('K.\n');
    end
    c3=c3(mod(c3(:,5),10)==0,:);
    difference=max(c3(:,6:13),[],1)-max(c4(:,6:13),[],1);
    fprintf('Case 6 mode %d, 3mm minus 4mm peak T for motor/brake/FET/shunt/driver/cap/laminate/plate: ',mode);fprintf('%.4f ',difference);fprintf('K.\n');
end
fprintf('All operating cases: max node residual %.3g W, max global energy residual %.3g W and min thermal stiffness %.5f W/K.\n',max(raw(:,21)),max(raw(:,22)),min(raw(:,23)));
