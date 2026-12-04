% Consume csv files unpacked by run.sh to a temporary directory.
dirname=getenv('REFINEMENT_TRACE_DIR');assert(~isempty(dirname));
ids={'r03','r17','r23'};expected=[.45081745 .62209294 .67506194];
for j=1:3
    d=dlmread([dirname '/' ids{j} '.csv'],',',1,0);assert(abs(max(d(:,3))-expected(j))<1e-7);
    if j==2,trace=d;end
end
x=trace(:,1);cut=x>.48 & x<.98;t=x(cut);v=trace(cut,:);
f=fopen('gate-waveform.svg','w');fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="920" height="448" viewBox="0 0 920 448"><rect width="920" height="448" fill="white"/><g font-family="Arial,sans-serif" fill="#172535">');
fprintf(f,'<text x="72" y="39" font-size="24" font-weight="bold">Quiet gate during hard turn-on</text><text x="72" y="64" font-size="15">54 V bus · 13.1905 A · 90.9 Ω turn-on · +13.2 / −1.35 V rails · 1 Ω, 2 nH engaged clamp</text>');
left=76;top=99;wid=565;hei=268;lo=-2.7;hi=1.0;xl=.48;xr=.98;
for tick=-2:.5:1
    yy=top+(hi-tick)*hei/(hi-lo);fprintf(f,'<path d="M %.1f %.1f h %.1f" stroke="#e1e6eb"/><text x="63" y="%.1f" font-size="13" text-anchor="end">%.1f</text>',left,yy,wid,yy+4,tick);
end
for tick=.5:.1:.9
    xx=left+(tick-xl)*wid/(xr-xl);fprintf(f,'<path d="M %.1f %.1f v %.1f" stroke="#e1e6eb"/><text x="%.1f" y="389" font-size="13" text-anchor="middle">%.1f</text>',xx,top,hei,xx,tick);
end
fprintf(f,'<text x="71" y="90" font-size="13">VGS (V)</text><text x="252" y="420" font-size="15">Time from simulation start (µs)</text>');
colors={'#00758b','#b24436'};
for j=1:2
    fprintf(f,'<polyline fill="none" stroke="%s" stroke-width="2.5" points="',colors{j});coords=[left+(t-xl)*wid/(xr-xl),top+(hi-v(:,j+1))*hei/(hi-lo)];fprintf(f,'%.2f,%.2f ',coords.');fprintf(f,'"/>');
end
yy=top+(hi-.5)*hei/(hi-lo);fprintf(f,'<path d="M %.1f %.1f h %.1f" stroke="#343e4a" stroke-dasharray="5 5" fill="none"/>',left,yy,wid);
[val,ix]=max(v(:,3));xx=left+(t(ix)-xl)*wid/(xr-xl);yy=top+(hi-val)*hei/(hi-lo);fprintf(f,'<circle cx="%.2f" cy="%.2f" r="4" fill="#b24436"/>',xx,yy);
fprintf(f,'<text x="663" y="127" font-size="16" font-weight="bold">At the die peak</text><text x="663" y="153" font-size="14">0.6931 µs</text><text x="663" y="192" font-size="15" fill="#b24436">Intrinsic gate   +0.622 V</text><text x="663" y="222" font-size="15" fill="#00758b">Package leads  −1.125 V</text><text x="663" y="266" font-size="14">Dashed line</text><text x="663" y="287" font-size="14">+0.50 V quiet-gate limit</text><text x="663" y="341" font-size="13">Native model, case r17</text></g></svg>');fclose(f);
