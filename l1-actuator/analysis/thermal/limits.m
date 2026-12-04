% Run after thermal.m for candidate acceptance intervals. No PCB geometries
% are altered. All temperatures here are relative to a +45 C remote sink.
clear
angles=0:5:355;
fprintf('Maximum allowable brake winding/housing R (K/W), all angle samples & 1rpm. Guarded cycling 0.655W = (8.25+11.39)J x 2/min; unscreened 0.726W = (9.07+12.71)J x 2/min.\n');
for corner=[1 2 3]
for rplate=[0.0001 0.1 0.2]
    c=[45 rplate 2.13 12 0.50 2 2 1 7 0.75 1 0.655 Inf .630];
    if corner>=2; c(10)=0.70; c(8)=2; c(6)=6; end
    if corner==3; c(12)=0.726; c(14)=0.699; end
    for threshold=[85 82]
        minR=Inf; minMode=0; minAngle=0;
        for angle=[angles -1]
            mode=1; th=angle;
            if angle<0; mode=2; th=0; end
            [T,M,rhs,q25,b,C,G]=solve_point(mode,th,c);
            % Open the trial 7 K/W link; fix coil heat to the loss at threshold
            % (positive feedback) and solve the remaining 17-node network.
            keep=[1:5 7:18];
            A=M(keep,keep); A(4,4)=A(4,4)-1/c(9);
            load=rhs(keep);
            qcoil=q25(6)+b(6)*(threshold-25);
            load(4)=load(4)+qcoil;
            reduced=A\load;
            Rcrit=(threshold-reduced(4))/qcoil;
            if Rcrit<minR; minR=Rcrit; minMode=mode; minAngle=th; end
            % Reinsert only the altered conductance, retaining every other
            % term of the network point. Solve and verify the full 18x18
            % equations independently of the reduced 17-node formulation.
            edge=zeros(18,1); edge(6)=1; edge(4)=-1;
            Mcheck=M+(1/Rcrit-1/c(9))*(edge*edge');
            fullT=zeros(18,1); fullT(keep)=reduced; fullT(6)=threshold;
            residual_W=max(abs(Mcheck*fullT-rhs));
            if residual_W>=1e-6
                fprintf('Reinserted W residual %.8g corner %d mode %d angle %.0f Rplate %.4f Cap %.1f\n',residual_W,corner,mode,th,rplate,threshold);
            end
            assert(residual_W<1e-6);
        end
        fprintf('corner %d Rplate %.4f  Tcap %.1f  Rcoil_to_shell <= %.3f  limiting mode %d angle %.0f\n',corner,rplate,threshold,minR,minMode,minAngle);
    end
end
end
fprintf('Candidate paths under external 45 C, two pulls/min incl slow tail. Limits: motor<=100, brake<85 (target 82), FET<=125, board<=95.\n');
base=[45 .20 2.13 12 .50 2 2 1 7 .75 1 .655 Inf .630];
D=repmat(base,7,1);
D(2,9)=3;
D(3,13)=10;
D(4,9)=3; D(4,10)=.70; D(4,6)=6; D(4,8)=2;
D(5,13)=10; D(5,10)=.70; D(5,6)=6; D(5,8)=2;
D(6,:)=D(4,:); D(6,9)=2.30; D(6,2)=0.10;
D(7,:)=D(6,:); D(7,12)=.726; D(7,14)=.699;
for k=1:size(D,1)
  cfg=D(k,:); peak=zeros(1,4);
  for angle=[angles -1]
    mode=1; th=angle;
    if angle<0; mode=2; th=0; end
    [T,M,rhs,q25,b,C,G]=solve_point(mode,th,cfg);
    peak=max(peak,[max(T(1:3)),T(6),max(T(7:12)),T(16)]);
  end
  fprintf('case %d plate/sink %.2f coil/shell %.2f coil/plate %.2f transfer %.2f SwFac %.1f: motor %.2f brake %.2f fet %.2f board %.2f C\n',k,cfg(2),cfg(9),cfg(13),cfg(10),cfg(8),peak(1),peak(2),peak(3),peak(4));
end
