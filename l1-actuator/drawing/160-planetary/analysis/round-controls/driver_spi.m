% Six-PWM DRV8353S diagnostic template. No GPIO, PWM or bus I/O is performed.
% Reference SPI word layout from TI SLVSDY6A, tables 7/8 and 14..18.
clear
% Keep COAST set, report OT warning, all legs off on a driver OCP. No CLR_FLT.
ctl=2^10+2^7+2^2;
% Real device code 0000 / 0011: 50 mA source / 300 mA sink, test hypothesis.
gate=3;
hs_unlocked=3*256+gate; hs_locked=6*256+gate;
ls=3*256+gate; % 4 us peak-current drive, PWM-cycle retry clear disabled.
ocp=2*256+5; % 200 ns internal setting, latched OCP, 1 us deglitch, 0.2 V.
csa=2^9; % SP inputs, VREF/2, 5 V/V, SEN OCP on at 0.25 V.
addr=[2 3 2 4 5 6 3]; data=[ctl hs_unlocked ctl ls ocp csa hs_locked];
% Ensure independent torque inhibit before waking SPI, and keep it throughout.
fprintf('Diagnostic COAST-only writes. Read back 11 data bits separately after each write.\n');
for i=1:numel(addr)
    tx=addr(i)*2048+data(i);
    rd=32768+addr(i)*2048;
    assert(floor(tx/2048)==addr(i) && mod(tx,2048)==data(i));
    assert(floor(rd/32768)==1 && mod(floor(rd/2048),16)==addr(i));
    fprintf('addr 0x%02X, write 0x%04X, read 0x%04X, expected data 0x%03X\n',addr(i),tx,rd,data(i));
end
% Prior state may be locked; COAST (bit 2) is writable independently.
% Confirm complete reg 2 after unlock/rewrite. The data returned while
% writing reflect the OLD 11-bit value per the IC's SPI specification.
assert(bitget(ctl,3)==1 && bitget(ctl,1)==0 && bitget(ctl,2)==0);
assert(bitget(ctl,11)==1 && bitget(ctl,10)==0 && bitget(ctl,9)==0);
assert(bitand(floor(ocp/64),3)==0 && bitand(ocp,15)==5);
assert(bitand(floor(csa/64),3)==0 && bitget(csa,6)==0 && bitand(csa,3)==0);
expected=[ctl hs_locked ls ocp csa];
bad=0;good=0;
for k=1:5
    rx=expected(k)+31*2048; % unused upper five bits deliberately nonzero
    assert(mod(rx,2048)==expected(k));good=good+1;
    for bit=0:10
        fault=bitxor(rx,2^bit); assert(mod(fault,2048)~=expected(k));
        bad=bad+1;
    end
end
fprintf('Verified %d normal readbacks and detection of %d single-bit data faults. Read fault status 0x8000/0x8800 and keep all actuators inhibited.\n',good,bad);
