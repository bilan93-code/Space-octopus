% Audit native pin-to-net connectivity independently of the abstract arming logic.
s=char(fileread('trip_frontend.circuit'));n={'KILL_H','TIMER_PERMIT','CLEAR_N','COMPOSITE_FAULT','TRIP_HS','ARM_EDGE','ARM_ELIGIBLE','FLOAT_TRIP','FLOAT_OK','PAIR_CONFLICT','STARTUP','POR_OK','DRIVE_ENABLE','RAILS_GOOD','ARM_RAW','UP_U','DN_U','UP_V','DN_V','UP_W','DN_W','GND_FLOAT_VBUS','GND_LOGIC','MON_U','HI_U','LO_U','MON_V','HI_V','LO_V','MON_W','HI_W','LO_W','POS_OK_U','NEG_OK_U','POS_OK_V','NEG_OK_V','POS_OK_W','NEG_OK_W','UH','UL','VH','VL','WH','WL'};
p={'U_ARM.QB JP.P5','U_ARM.Q JP.P6','U_ARM.CLR_N U_CLEAR.Y','U_FAULT.Y4 U_CLEAR.B','U_ISO.OUT U_CLEAR.A','U_POL.Y6 U_ARM.CLK','U_D.Y U_ARM.D','U_OK.Y U_ISO.IN','U_OK.G U_UV.RESET_N','U_COLL.Y4 U_FAULT.B1','U_POL.Y4 U_FAULT.B4','U_POR.RESET_N U_POL.A4','JP.P4 U_POL.A2','JP.P7 U_POL.A3','JP.P8 R_MAN.A','JH.P1 RHB_U.B','JH.P2 RB_U.B','JH.P3 RHB_V.B','JH.P4 RB_V.B','JH.P5 RHB_W.B','JH.P6 RB_W.B','JH.P7 JH.P8 JH.P9 JPWR.P2 U_ISO.GND1','JP.P2 JP.P9 JCMD.P7 JCMD.P8 JCMD.P9 U_ISO.GND2','US_U.IN1P US_U.IN2N','US_U.IN2P','US_U.IN1N','US_V.IN1P US_V.IN2N','US_V.IN2P','US_V.IN1N','US_W.IN1P US_W.IN2N','US_W.IN2P','US_W.IN1N','US_U.OUT1 U_OK.A','US_U.OUT2 U_OK.B','US_V.OUT1 U_OK.C','US_V.OUT2 U_OK.D','US_W.OUT1 U_OK.E','US_W.OUT2 U_OK.F','JCMD.P1 U_COLL.A1 U_ANY.A1','JCMD.P2 U_COLL.B1 U_ANY.B1','JCMD.P3 U_COLL.A2 U_ANY.A2','JCMD.P4 U_COLL.B2 U_ANY.B2','JCMD.P5 U_COLL.A3 U_ANY.A3','JCMD.P6 U_COLL.B3 U_ANY.B3'};
n=[n,{'ALL_PWM_LOW','BUTTON_RELEASED','READY_SET_N','RELEASE_WITNESS','RELEASE_WITNESS_N','DATA_N'}];
p=[p,{'U_POL.Y1 U_READY.B4','U_BUTTON.Y U_READY.B1','U_READY.Y1 U_READY.A2','U_READY.Y2 U_READY.B3 U_READY.A4','U_READY.Y3 U_READY.B2','U_READY.Y4 U_D.A'}];
checks=0;assert(numel(n)==numel(p));
for j=1:numel(n)
 marker=['connect=[net.' n{j} ','];pos=strfind(s,marker);assert(numel(pos)==1);
 section=s(pos(1)+numel(marker):end);stop=strfind(section,']');row=[',' section(1:stop(1)-1) ','];t=strsplit(p{j},' ');
 for k=1:numel(t);assert(~isempty(strfind(row,[',' t{k} ','])));checks=checks+1;end
end
fprintf('%d schematic pin-to-net assertions passed across %d named nets.\n',checks,numel(n));
