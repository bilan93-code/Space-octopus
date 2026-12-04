% Run from this directory. Sheet temperatures in deg C, distances in mm.
% Q tabs are separately clamped to the plate. Only the lead/bulk fraction
% of their calculated losses enters the laminate in this screen.
layout = fileread('../../controller/controller.circuit.layout');
refs = {'RS1','RS2','RS3','Q1','Q2','Q3','Q4','Q5','Q6','U1', ...
        'J1','J2','J3','J4','J5','BR_Q1','BR_Q2','BR_RS1','BR_U1','BR_U8'};
xy = zeros(numel(refs),2);
for i=1:numel(refs)
    token = regexp(layout,['footprint ' refs{i} ' = \{[^\n]*?at = \[([^\]]+)\]'],'tokens','once');
    assert(~isempty(token),refs{i});
    xy(i,:) = sscanf(token{1},'%f, %f')';
end
mounts = [4.5 4.5;132.5 4.5;4.5 82.5;132.5 82.5;4.5 153.5;132.5 153.5];
plate_C = 45;
% From RunMat drive budgets and coupling screen. Design-case estimated heat,
% not measured dissipation; coil and dump-resistor currents are off-board heat.
fet_lead_fraction = 2/(2+35);
fet_heat_W = 11.88*fet_lead_fraction;
moving_W = [2.08/3*[1 1 1],fet_heat_W/6*ones(1,6),2.40, ...
            1.87*[0.24 0.16 0.2 0.2 0.2], 0.23 0.10 0.02 0.18 0.22];
hold_W = moving_W;
peak_share = [2/3 1/6 1/6];
cases = {'mounts only','dielectric-only strips','target-conductance strips'};
fprintf('Conduction screen. Plate %.1f C, laminate-only motor and brake stage heat %.2f W.\n',plate_C,sum(moving_W));
fprintf('Q1-Q6 total %.2f W, %.3f W of this assigned to laminate.\n',11.88,fet_heat_W);
fprintf('Settled plate solve. Values are laminate cell temperatures, deg C.\n');
fprintf('Cell mm  contact                     film  load        max     shunt     driver   energy error (W)\n');
nominal_image = [];
for cell_mm=[5 2.5]
    for spreader_on=0:2
        for film_scale=[0.6 1.0]
            max_hold = [-Inf -Inf -Inf]; closure=0;
            for locked_phase=1:3
                hold_W(1:3) = 2.08*circshift(peak_share,locked_phase-1,2);
                [p, ec, temp, gx, gy] = spread_board(cell_mm,spreader_on,film_scale,plate_C,xy,hold_W,mounts);
                max_hold = max(max_hold,p);
                closure = max(closure,ec);
                if cell_mm==2.5 && spreader_on==2 && film_scale==0.6 && locked_phase==2
                    nominal_image = temp;
                    x_readout = gx;
                    y_readout = gy;
                end
            end
            fprintf('%7.1f  %-26s  %.1f   locked %8.2f %9.2f %10.2f %12.3g\n', ...
                    cell_mm,cases{spreader_on+1},film_scale,max_hold,closure);
            [p, ec] = spread_board(cell_mm,spreader_on,film_scale,plate_C,xy,moving_W,mounts);
            fprintf('%7.1f  %-26s  %.1f   moving %8.2f %9.2f %10.2f %12.3g\n', ...
                    cell_mm,cases{spreader_on+1},film_scale,p,ec);
        end
    end
end
assert(~isempty(nominal_image));
writematrix(nominal_image,'plate-temperature.csv');
writematrix(x_readout,'plate-x-mm.csv');
writematrix(y_readout,'plate-y-mm.csv');

function [report,error_W,temperature,x,y] = spread_board(cell_mm,spreader_on,film_scale,plate,xy,pwr,mounts)
    % Integrate conductance across each rectangular finite-volume face.
    % Fiber laminate and copper-fill surrogate, both in W/K per square.
    nx = round(137/cell_mm);
    ny = round(158/cell_mm);
    dx=137/nx; dy=158/ny; x=((1:nx)-0.5)*dx; y=((1:ny)-0.5)*dy;
    [X,Y]=meshgrid(x,y);
    % Approximate in-plane laminate floor plus homogenized copper coverage.
    % In1 ground dominates the motor side. The name film_scale denotes the
    % uncertain copper continuity and in-plane spreading contribution.
    cu_thick_mm = 0.015+0.038*(Y>=78);
    sheet_W_per_K=0.25*0.00155+390*0.001*film_scale*cu_thick_mm;
    m=reshape(1:(nx*ny),ny,nx);
    a=m(:,1:end-1); b=m(:,2:end);
    ga=sheet_W_per_K(:,1:end-1); gb=sheet_W_per_K(:,2:end);
    gx=2*ga.*gb./(ga+gb)*dy/dx;
    c=m(1:end-1,:); d=m(2:end,:);
    gc=sheet_W_per_K(1:end-1,:); gd=sheet_W_per_K(2:end,:);
    gy=2*gc.*gd./(gc+gd)*dx/dy;
    ii=[a(:);c(:)]; jj=[b(:);d(:)]; g=[gx(:);gy(:)];
    S=sparse([ii;jj;ii;jj],[ii;jj;jj;ii],[g;g;-g;-g],nx*ny,nx*ny);
    sink=zeros(ny,nx);
    heat=zeros(ny,nx);
    % Contacts near the real mounting positions. The small routed holes and
    % contact shapes are homogenized to the neighboring finite-volume cells.
    for j=1:size(mounts,1)
        radius2=(X-mounts(j,1)).^2+(Y-mounts(j,2)).^2;
        weight=exp(-0.5*radius2/(3.5^2));
        sink=sink+0.15*weight/sum(weight(:));
    end
    if spreader_on
        % Proposed electrically isolated thermal interface strips, total
        % conductances include interfaces. Compare to mounts only. Board
        % stresses/voltages and complete stack require hardware verification.
        shunt_strip=X>=34 & X<=116 & Y>=138 & Y<=147;
        driver_pad=X>=64 & X<=83 & Y>=111 & Y<=123;
        brake_strip=X>=46 & X<=107 & Y>=49 & Y<=65;
        contact_W_per_K = [0.12 0.035 0.15];
        if spreader_on==2
            contact_W_per_K = [0.90 0.30 0.45];
        end
        sink=sink+contact_W_per_K(1)*shunt_strip/sum(shunt_strip(:));
        sink=sink+contact_W_per_K(2)*driver_pad/sum(driver_pad(:));
        sink=sink+contact_W_per_K(3)*brake_strip/sum(brake_strip(:));
    end
    for j=1:size(xy,1)
        % Finite package/land spreading radius, normalized per source.
        sigma=3;
        if j==10; sigma=2.2; end
        radius2=(X-xy(j,1)).^2+(Y-xy(j,2)).^2;
        weight=exp(-0.5*radius2/(sigma^2));
        heat=heat+pwr(j)*weight/sum(weight(:));
    end
    conductance=S+sparse(m(:),m(:),sink(:),nx*ny,nx*ny);
    delta=conductance\heat(:);
    assert(max(abs(conductance*delta-heat(:)))<1e-8);
    error_W=abs(sum(sink(:).*delta)-sum(heat(:)));
    assert(error_W<1e-6 && min(delta)>0);
    temperature=plate+reshape(delta,ny,nx);
    local=zeros(1,10);
    for j=1:10
        radius2=(X-xy(j,1)).^2+(Y-xy(j,2)).^2;
        [~,at]=min(radius2(:));
        local(j)=temperature(at);
    end
    report=[max(temperature(:)),max(local(1:3)),local(10)];
end
