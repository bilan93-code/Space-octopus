function lib=add_gate_caps(lib,c,ls,rs)
% Add physical localized series ESL/ESR to both external gate capacitors.
repl=sprintf('LCAPH GHPIN CHL %gn\nRCAPH CHL CHC %g\nCADDH CHC SW %gn',ls,rs,c);
repl2=sprintf('LCAPL GLPIN CLL %gn\nRCAPL CLL CLC %g\nCADDL CLC SEXT %gn',ls,rs,c);
if ~isempty(strfind(lib,'CADDH GHPIN SW 1f'))
    lib=strrep(lib,'CADDH GHPIN SW 1f',repl);lib=strrep(lib,'CADDL GLPIN SEXT 1f',repl2);
else
    assert(numel(strfind(lib,'CADDH GLPIN SEXT 1f'))==1);lib=strrep(lib,'CADDH GLPIN SEXT 1f',repl2);lib=strrep(lib,'CADDL GHPIN SW 1f',repl);
end
end
