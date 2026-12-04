% Native RunMat 0.7.2. Dedicated power portion of a new Ø138 mm carrier, entirely in mm.
resume=fileread('../../round-power/coupon-hardware/power_packages.circuit'); sh=fileread('../integration/extra_packages.circuit');
fp=char(resume);j=strfind(sh,'footprint WSK');fp=[fp sprintf('\n') char(extractAfter(sh,j(1)-1))];
f=fopen('carrier_packages.circuit','w');fprintf(f,'%s\n',fp);
fp2(f,'MLCC1210',1.425,[1.26 2.71],[-2.31 -1.61 2.31 1.61],[3.2 2.5 2.5]);fp2(f,'R0603',.75,[.8 .95],[-1.4 -.7 1.4 .7],[1.6 .8 .55]);
fprintf(f,'footprint PRESS8={pads=[{number="1",shape=rect,layers=smd,at=[0,0],size=[8,8],mask=true,paste=false}],courtyard=rect([-4,-4],[4,4])}\n');
fprintf(f,'footprint SPLIT_CONTACT={pads=[{number="1",shape=rect,layers=smd,at=[0,1.76],size=[3.40,2.10],mask=true,paste=false},{number="2",shape=rect,layers=smd,at=[0,-1.76],size=[3.40,2.10],mask=true,paste=false}],courtyard=rect([-1.85,-2.95],[1.85,2.95])}\n');
for n=1:3;id=sprintf('LINK%d',n);fprintf(f,'footprint %s={pads=[',id);for j=1:n;if j>1;fprintf(f,',');end;fprintf(f,'{number="%d",shape=rect,layers=smd,at=[%.3f,0],size=[1.10,1.5]}',j,(j-(n+1)/2)*1.70);end;fprintf(f,'],courtyard=rect([%.3f,-.95],[%.3f,.95])}\n',-(n-1)*.85-.70,(n-1)*.85+.70);end;fclose(f);
function fp2(f,id,o,sz,cy,b);fprintf(f,'footprint %s={ pads=[',id);for j=1:2;if j>1;fprintf(f,',');end;fprintf(f,'{number="%d",shape=rect,layers=smd,at=[%.3f,0],size=[%.3f,%.3f]}',j,(2*j-3)*o,sz);end;fprintf(f,'],courtyard=rect([%.3f,%.3f],[%.3f,%.3f]),body={size=[%.3f,%.3f],height=%.3f}}\n',cy,b);end
