function [lib,deck]=gauge(lib,deck)
% Change numerical reference only. The physical supply, source returns, stimulus
% and energy probes remain relative to the same two physical terminals.
 deck=strrep(deck,'connect = [net.BUS, U1.BUS]','connect = [net.GND, U1.BUS]');deck=strrep(deck,'connect = [net.GND, U1.RET]','connect = [net.BUS, U1.RET]');deck=regexprep(deck,'dc = ([0-9.]+) V','dc = -$1 V');deck=strrep(deck,'p = net.CMD, pulse =','p = net.CMD, n = net.BUS, pulse =');
 names={'VDSLO','VGSLO','VGSHI','VSH','POWER','CRAW','CSA'};
 for j=1:length(names),lib=strrep(lib,[' ' names{j} ' RET '],[' ' names{j} ' BUS ']);end
end
