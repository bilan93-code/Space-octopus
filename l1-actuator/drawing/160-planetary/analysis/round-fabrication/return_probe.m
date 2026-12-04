function return_probe(src,dest)
% Write an isolated layout copy with explicit, diagnostic reference-gap rules.
% Its directory must already contain the matching controller.circuit and libraries.
s=strtrim(fileread(src));assert(strcmp(s(end),'}') && ~strcmp(src,dest));
nets=regexp('KS_U_P KS_U_N KS_V_P KS_V_N KS_W_P KS_W_N DRV_UH DRV_UL DRV_VH DRV_VL DRV_WH DRV_WL PWM_UH PWM_UL PWM_VH PWM_VL PWM_WH PWM_WL SPI_CLK SPI_MOSI SPI_MISO DRV_nCS SENSE_U SENSE_V SENSE_W OC_HI OC_LO','\S+','match');
f=fopen(dest,'w');assert(f>=0);fprintf(f,'%s\n',s(1:end-1));for k=1:numel(nets);n=char(nets{k});fprintf(f,'    rule review_%s = { select = ":net(%s)", return_path = true, return_gap_max = 0.5 mm }\n',n,n);end
fprintf(f,'}\n');fclose(f);
end
