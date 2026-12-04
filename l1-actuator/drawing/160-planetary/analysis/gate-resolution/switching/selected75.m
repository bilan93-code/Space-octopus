function [ls,c]=selected75(ls,c,state,c8ls,c8pf,cint)
% Preserve driver's source/negative-rail diode paths. Use the manufacturer
% CLAMP pin connected in both states. The 'open' condition removes its silicon
% sink action only; C8 and the pin capacitance are still installed.
    a=regexp(ls,'(?m)^RLOCAL (\S+) CCLAMP ([0-9.]+)$','tokens','once');assert(numel(a)==2);gate=char(a{1});rtotal=str2double(a{2});b=regexp(ls,'(?m)^LLOCAL CCLAMP NEG ([0-9.]+)n$','tokens','once');assert(numel(b)==1);lwhole=str2double(b{1});
    p=regexp(ls,'(?m)^RGATE GF \S+ ([0-9.]+)$','tokens','once');before=str2double(p{1});if abs(before-67.32)<.001,after=74.25;elseif abs(before-68.68)<.001,after=75.75;else,assert(abs(before-68)<.001);after=75;end
    ls=strrep(ls,[' ' sprintf('%.7g',before) sprintf('\n')],[' ' sprintf('%.7g',after) sprintf('\n')]);
    sink=1e9;if state==1,sink=rtotal-.08;end
    new=sprintf('LLOCAL %s GCLT %.7gn\nRGCLTR GCLT CLPIN7 .08\nRLOCAL CLPIN7 CLPIN8 %.12g\nLCLRET CLPIN8 NEG .5n\nCCLPIN CLPIN7 CLPIN8 %gp\nLC8 CLPIN7 CSPAD %gn\nRC8 CSPAD CSDIE .07\nC8 CSDIE CLPIN8 %gp',gate,lwhole-.5,sink,cint,c8ls,c8pf);
    ls=regexprep(ls,'(?m)^RLOCAL [^\n]+\nLLOCAL [^\n]+',new);
end
