% Compare refinements on identical operating rows; merge temperature bounds.
A=readmatrix('33nF-placed.csv');B=readmatrix('33nF-fine.csv');C=readmatrix('33nF-interpolated.csv');
assert(all(all(A(:,1:9)==B(:,1:9))) && all(all(A(:,1:9)==C(:,1:9))));
f=abs(A(:,15:23)-B(:,15:23));disp('Largest absolute 4 mm / 3 mm discrepancy by motor, brake, FET, shunts, analog, capacitors, PCB, tile, plate (K)');disp(max(f,[],1));
fprintf('Maximum nodal residual %.3g W and whole-system closure %.3g W.\n',max(max([A(:,32);B(:,32)])),max(max([A(:,33);B(:,33)])));
out=[A(:,1:4),max(A(:,15:23),B(:,15:23)),max(A(:,24),B(:,24)),min(A(:,26),B(:,26)),min(A(:,31),B(:,31)),A(:,13),min(A(:,14),B(:,14)),A(:,34)];
writematrix(out,'candidate-comparison.csv');
for k=1:size(A,1)
  if A(k,4)==5 || A(k,4)==8
   fprintf('m%d %.0fHz guard%d hw%d: worst-grid winding %.2f brake %.2f Q %.2f high/low shunt %.2f analog %.2f capacitor %.2f PCB %.2f tile %.2f plate %.2f C; %.2f W local, %.2f K spare, %.2f C max remote sink, heat-factor %.3f; shelf/interp board delta %.2f K.\n',out(k,1),out(k,2),out(k,3),out(k,4),out(k,5:13),out(k,14:16),out(k,18),A(k,21)-C(k,21));
  end
end
