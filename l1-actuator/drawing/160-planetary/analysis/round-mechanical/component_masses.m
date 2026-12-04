function [xy,m,can,lug,refs]=component_masses()
% Board-borne package masses in grams. Weigh assembled hardware to replace them.
a=regexp(fileread('../../electronics/placement.tsv'),'(?m)^([^\t\r\n]+)\t([^\t\r\n]+)\t([-0-9.]+)\t([-0-9.]+)\t','tokens');
n=length(a); xy=zeros(n,2);m=zeros(n,1); can=false(n,1);lug=false(n,1);refs=cell(n,1);
for j=1:n
 t=a{j}; refs{j}=char(t{1}); pkg=char(t{2}); xy(j,:)=[str2double(t{3}),str2double(t{4})]/1000;
 if strcmp(pkg,'RADIAL16_P7_5'); g=14;can(j)=true;
 elseif strcmp(pkg,'REDCUBE7460307');g=6;lug(j)=true;
 elseif contains(pkg,'TO220');g=2;
 elseif contains(pkg,'2x15');g=3.0;
 elseif strcmp(pkg,'KK2');g=0.85;
 elseif strcmp(pkg,'DO201');g=1.15;
 elseif strcmp(pkg,'DIP14');g=1.1;
 elseif strcmp(pkg,'DIP8');g=0.60;
 elseif strcmp(pkg,'H9') || contains(pkg,'1x06');g=0.65;
 elseif startsWith(pkg,'H') || startsWith(pkg,'PinHeader');g=0.24;
 elseif contains(pkg,'1210');g=0.12;
 elseif contains(pkg,'2512');g=0.07;
 elseif contains(pkg,'0805') || contains(pkg,'0603');g=0.012;
 elseif contains(pkg,'SOT');g=0.013;
 elseif contains(pkg,'TSSOP') || contains(pkg,'QFN') || strcmp(pkg,'SO8');g=0.15;
 elseif strcmp(pkg,'VOM4');g=0.17;
 elseif contains(pkg,'SMB');g=0.12;
 else;error(['Unassigned package mass: ' pkg]);end
 m(j)=g/1000;
end
assert(n==156 && sum(can)==3 && sum(lug)==5);
end
