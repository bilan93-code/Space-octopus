% Re-spaced drain-to-cold-face lands on the separate carrier. A 3 K/W metal
% coin feeds each 8x8 land; the land has a separate 3.5 K/W path to plate.
for j=1:6
  c=xy(j,:); land=coverage(X,Y,h,c+[0 8],4,4,0).*(db>0);land=land/sum(land(:));
  hot=exp(-.5*((X-c(1)).^2+(Y-c(2)).^2)/2.5^2).*(db>0).*(1-void);
  hot(hot<.015*max(hot(:)))=0;hot=hot/sum(hot(:));which=find(land>0);
  contacts=contacts+land/3.5;
  for node=find(hot(:)>0)'
    ii=[ii;db(node)*ones(numel(which),1)];jj=[jj;db(which)];
    g=[g;hot(node)*land(which)/3.0];
  end
end
