% Gate-voltage extraction from electrically instrumented native RunMat cases.
data=fileread('device/die-pin.csv');
names={'installed_fine','installed_slow','coupon_fine','coupon_long_rated','coupon_longweak','coupon_long20_fine'};
labels={'Original drive, 11.43 A','Slower original drive, 11.43 A','Negative-bias coupon, 11.43 A','Coupon with longer loops, 11.43 A','Coupon with longer loops, 15.59 A','Coupon with longer loops, 20.00 A'};
f=fopen('gate-voltages.svg','w');
fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="532" viewBox="0 0 1000 532" role="img"><title>Peak quiet gate voltage at the die and package leads</title>');
fprintf(f,'<rect width="1000" height="532" fill="white"/><g font-family="Arial, Helvetica, sans-serif" fill="#192b3a"><text x="32" y="46" font-size="26" font-weight="bold">Peak voltage on the switch commanded off</text>');
fprintf(f,'<text x="32" y="76" font-size="16">RunMat switching simulations at 54 V, with separate measurements at the die and package leads</text>');
fprintf(f,'<circle cx="45" cy="111" r="6" fill="#14685b"/><text x="59" y="117" font-size="15">Package leads</text><path d="M 214 104 l 7 7 -7 7 -7 -7 Z" fill="#75508b"/><text x="230" y="117" font-size="15">Inside MOSFET</text>');
left=370;scale=223;
for v=[-.5 0 .5 1 1.5]
    x=left+(v+.65)*scale;
    fprintf(f,'<path d="M %.2f 160 V 438" stroke="#d4dce0"/><text x="%.2f" y="463" text-anchor="middle" font-size="14">%.1f V</text>',x,x,v);
end
x=left+1.15*scale;
fprintf(f,'<path d="M %.2f 151 V 438" stroke="#b05825" stroke-width="2" stroke-dasharray="5 4"/><text x="%.2f" y="145" text-anchor="middle" fill="#913f16" font-size="14">+0.50 V screen</text>',x,x);
for k=1:numel(names)
    row=regexp(data,['(?m)^' names{k} ',[^,]+,[^,]+,([^,]+),[^,]+,([^,]+),'],'tokens','once');
    assert(~isempty(row));die=str2double(row{1});pin=str2double(row{2});y=182+(k-1)*47;xp=left+(pin+.65)*scale;xd=left+(die+.65)*scale;
    fprintf(f,'<text x="32" y="%.2f" font-size="16">%s</text><path d="M %.2f %.2f H %.2f" stroke="#85949a" stroke-width="2"/>',y+5,labels{k},xp,y,xd);
    fprintf(f,'<circle cx="%.2f" cy="%.2f" r="6" fill="#14685b" stroke="white"/><path d="M %.2f %.2f l 7 7 -7 7 -7 -7 Z" fill="#75508b" stroke="white"/>',xp,y,xd,y-7);
end
fprintf(f,'<text x="32" y="506" font-size="15">These peaks are simulation results. Channel current and switching energy need separate tests.</text></g></svg>');fclose(f);
