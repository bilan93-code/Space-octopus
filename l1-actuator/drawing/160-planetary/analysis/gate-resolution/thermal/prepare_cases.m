kernel=load('kernel.mat');q0=kernel.q0;b0=kernel.b0;cp=kernel.cp;tor=readmatrix('torque-inputs.csv');drv=readmatrix('driver-inputs.csv');
p=19+(1:30);
scenario=[1 12000 0 0;2 12000 0 0;3 20000 0 0;4 20000 0 0;1 12000 1 0;2 12000 1 0;3 20000 1 0;4 20000 1 0;1 10000 1 0;2 10000 1 0;2 20000 1 0;2 12000 1 1;4 20000 1 1;5 0 0 0;2 12000 1 2;4 20000 1 2;3 12000 1 0;4 12000 1 0;2 12000 1 3;4 12000 1 3;2 12000 1 4;4 20000 1 4;1 12000 1 5;2 12000 1 5;3 12000 1 5;4 12000 1 5;3 20000 1 5;4 20000 1 5;2 10000 1 5;2 20000 1 5;2 12000 1 6;4 20000 1 6;2 12000 1 7;4 20000 1 7;2 12000 1 8;4 12000 1 8;4 20000 1 8;2 20000 1 8;1 12000 1 8;2 12000 1 9;4 20000 1 9;2 12000 1 10;4 20000 1 10;3 12000 2 5;4 12000 2 5;3 12000 2 8;4 12000 2 8;5 0 0 5;1 12000 2 5;2 12000 2 5;1 12000 2 8;2 12000 2 8;1 12000 3 5;2 12000 3 5;1 12000 3 8;2 12000 3 8];
if isfield(kernel,'placed') && kernel.placed;scenario=scenario(scenario(:,4)==5 | scenario(:,4)>=7,:);end
if exist('asymmetric','var') && asymmetric;scenario=scenario(scenario(:,3)>=2 & scenario(:,4)==8,:);end
ncase=size(scenario,1);B0=zeros(49,ncase);Q0=B0;C0=zeros(3,ncase);meta=zeros(ncase,10);
for sim=1:size(scenario,1)
  k=scenario(sim,1);fs=scenario(sim,2);guard=scenario(sim,3);thermal=scenario(sim,4);
  moving=(k==3 || k==4);park=k==5;
  if park;pk=0;pkbase=1;static=0;eta=0;
  else;pkbase=tor(k,4);pk=pkbase;if guard;pk=tor(k,6);end;if guard>=2;pk=(sqrt((tor(k,5)+.20+.095)^2+1.15^2)+(4/3)*.192527)/.995;end;static=~moving;eta=tor(k,2);end
  ripple12=[.19 .22 .48*20/12 .49*20/12];
  pp=0;if ~park;pp=ripple12(k)*12000/fs;end
  if guard==2 && moving;pp=.52*20000/fs;end
  if guard==2 && static;pp=pp+.02;end
  if guard==3;pp=.52*20000/fs;end
  % Two independent 0.50 us pole-edge errors at 54 V and 156 uH.
  if ~park;pp=pp+ceil(1000*(4/3)*54/156e-6*(2*.50e-6))/1000;end
  % A completely asymmetric systematic pole-edge error can move the entire
  % 0.462 A range to one side of the predicted mean. Double that term here
  % because body-diode, current RMS and commutation use half the total range.
  if exist('asymmetric','var') && asymmetric && ~park;pp=pp+.462;end
  if thermal==2 && ~park;pp=54/(3*156e-6*fs);end
  idx=find(drv(:,1)==fs);tile=drv(idx,2)+drv(idx,3)+drv(idx,4);
  ext=6*drv(idx,5);sav=drv(idx,8);q=q0(:,k);b=b0(:,k);cap=cp(:,k);
  if guard==3
    % Combine static concentration with the moving gearbox, core/drag, bank
    % and common plate loads at full 1rpm as a deliberately harsh crossover.
    q=max(q,q0(:,k+2));b=max(b,b0(:,k+2));cap=max(cap,cp(:,k+2));
  end
  q(16)=sav;
  % Independent, electrically insulated tile-to-plate thermal link. No
  % power returns through a source/Kelvin signal conductor in this model.
  q(p(27:29))=q(p(27:29))+2*tile;
    scale_current=pkbase;if guard==3;scale_current=min(pkbase,tor(k+2,4));end
  Q0(:,sim)=q;B0(:,sim)=b;C0(:,sim)=cap;meta(sim,:)=[pk scale_current moving park eta pp tile ext sav guard];
end
save('setup.mat','Q0','B0','C0','meta','scenario');
