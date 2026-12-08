%% =====================================================================
%  DESIGN AND PERFORMANCE ANALYSIS OF A THREE-PHASE DISTRIBUTION TRANSFORMER
%  100 kVA, 11000/400 V, 50 Hz, Dyn11, core type, oil immersed (ONAN)
%  Electromechanical Energy Conversion - Design Experiment
%  Method: A.K. Sawhney, "A Course in Electrical Machine Design"
%  Outputs: results in Command Window + 7 figures (saved as PNG files)
%  ======================================================================
clc; clear; close all;

%% 0) OUTPUT FOLDER FOR FIGURES
% Figures are saved in a 'figures' folder next to this .m file.
% If that folder cannot be created (e.g. C:\Windows\System32), the user's temp folder is used.
outdir = fileparts(mfilename('fullpath'));
if isempty(outdir), outdir = pwd; end
outdir = fullfile(outdir, 'figures');
[okdir, ~] = mkdir(outdir);
if ~okdir
    outdir = fullfile(tempdir, 'transformer_figures');
    mkdir(outdir);
end

%% 1) RATINGS
Q   = 100;          % rating [kVA]
f   = 50;           % frequency [Hz]
VHV = 11000;        % HV line voltage [V]  (delta)
VLV = 400;          % LV line voltage [V]  (star)

%% 2) DESIGN DATA / ASSUMPTIONS
K     = 0.45;       % EMF-per-turn constant (3-phase core type)
Bm0   = 1.3;        % initial limb flux density [T]
delta = 2.5;        % current density [A/mm^2]
kc    = 0.6;        % Ai = kc*d^2  (3-stepped core)
ks    = 0.9;        % stacking factor
rw    = 3;          % Hw/Ww ratio
ky    = 1.2;        % Ay/Ai ratio
rho   = 0.021;      % copper resistivity at 75 C [ohm*mm^2/m]
gam   = 7650;       % core steel density [kg/m^3]
kstr  = 1.07;       % stray loss factor for copper loss
kjo   = 1.10;       % joint/building factor for core loss
kjm   = 1.5;        % joint factor for magnetizing VA

%% 3) PHASE VOLTAGES AND CURRENTS
Vp = VHV;                   % HV phase voltage (delta)
Vs = VLV/sqrt(3);           % LV phase voltage (star)
Ip = Q*1e3/(3*Vp);          % HV phase current
Is = Q*1e3/(3*Vs);          % LV phase current

%% 4) CORE DESIGN
Et0 = K*sqrt(Q);                    % EMF per turn [V]
Ai0 = Et0/(4.44*f*Bm0);             % net core area [m^2]
d0  = sqrt(Ai0/kc);                 % circumscribing circle dia [m]
d   = ceil(d0*1000)/1000;           % rounded up to mm -> 0.162 m
Ai  = kc*d^2;                       % net area with chosen d
Agi = Ai/ks;                        % gross area
a   = 0.90*d;  b = 0.70*d;  c = 0.42*d;   % core step widths

%% 5) WINDOW
Kw  = 10/(30 + VHV/1000);                               % window space factor
Aw0 = Q/(3.33*f*Bm0*Kw*delta*1e6*Ai0*1e-3);             % window area [m^2]
Ww  = ceil(sqrt(Aw0/rw)*100)/100;                       % rounded up to cm -> 0.13 m
Hw  = rw*Ww;                                            % 0.39 m
Aw  = Ww*Hw;
D   = Ww + d;                                           % limb centre distance

%% 6) YOKE AND FRAME
Ay  = ky*Ai;
Agy = Ay/ks;
Dy  = a;                                % yoke depth = widest core step
Hy  = round(Agy/Dy*1000)/1000;          % yoke height [m]
W   = 2*D + a;                          % overall width
H   = Hw + 2*Hy;                        % overall height

%% 7) LV WINDING (star)
Ts  = ceil(Vs/Et0);                     % LV turns per phase
Et  = Vs/Ts;                            % corrected EMF per turn
Bm  = Et/(4.44*f*Ai);                   % corrected limb flux density
By  = Bm/ky;                            % yoke flux density
as_req = Is/delta;                      % required LV conductor area [mm^2]
ws = 12; ts = 5;                        % chosen strip 12 x 5 mm
as  = ws*ts;  deltas = Is/as;
ins = 0.5;                              % paper covering [mm]
nlayL = 2;                              % helical, 2 layers
LcL = (Ts/nlayL + 1)*(ws + ins);        % axial length [mm]
bs  = nlayL*(ts + ins) + 1.0;           % radial depth incl. 1 mm pressboard [mm]
DiL = d*1000 + 2*4;                     % 4 mm core-LV clearance
DoL = DiL + 2*bs;
LmtL = pi*(DiL + DoL)/2;                % mean turn [mm]

%% 8) HV WINDING (delta)
Tp   = round(Ts*Vp/Vs);                 % HV turns per phase (rated tap)
taps = [1.05 1.025 1 0.975 0.95];
Ttap = round(Tp*taps);                  % turns at each tap
ap_req = Ip/delta;
dw   = 1.25;                            % chosen round wire dia [mm]
ap   = pi/4*dw^2;   deltap = Ip/ap;
dins = 1.45;                            % DPC insulated dia [mm]
ncoil = 9;                              % number of crossover coils
Tcoil = ceil(max(Ttap)/ncoil);          % turns per coil
tpl   = 21;                             % turns per layer
nlay  = ceil(Tcoil/tpl);                % layers per coil
pins  = 0.15;                           % interlayer paper [mm]
Vcoil = Tcoil*Et;
Vlay  = 2*tpl*Et;
coilAx = tpl*dins;
bp  = ceil((nlay*dins + (nlay-1)*pins)*2)/2;   % radial depth, rounded to 0.5 mm
spc = 7.5;                              % spacer between coils [mm]
LcH = ncoil*coilAx + (ncoil-1)*spc;
gapLH = 12;                             % LV-HV gap [mm]
DiH = DoL + 2*gapLH;
DoH = DiH + 2*bp;
LmtH = pi*(DiH + DoH)/2;
clrHH = D*1000 - DoH;                   % clearance between adjacent HV coils
Tw  = ncoil*Tcoil;                     % HV turns actually wound (incl. tappings) = 2601
Kw_act = 2*(Tw*ap + Ts*as)/(Aw*1e6);    % actual window space factor (all copper in window)

%% 9) RESISTANCE AND COPPER LOSS
rp  = rho*Tp*(LmtH/1000)/ap;
rs  = rho*Ts*(LmtL/1000)/as;
Pc0 = 3*(Ip^2*rp + Is^2*rs);
Pc  = kstr*Pc0;
er  = Pc/(Q*1e3);

%% 10) LEAKAGE REACTANCE AND IMPEDANCE
mu0 = 4*pi*1e-7;
Lmt = pi*(DiL + DoH)/2/1000;            % mean turn of both windings [m]
Lc  = (LcL + LcH)/2/1000;               % mean axial length [m]
Xp  = 2*pi*f*mu0*Tp^2*(Lmt/Lc)*(gapLH/1000 + (bp + bs)/3/1000);
ex  = Ip*Xp/Vp;
ez  = sqrt(er^2 + ex^2);

%% 11) CORE LOSS AND NO-LOAD CURRENT
Gl = 3*Hw*Ai*gam;                       % limb weight [kg]
Gy = 2*W*Ay*gam;                        % yoke weight [kg]
pl = 0.53*Bm^2;                         % specific loss limb [W/kg] (CRGO curve fit)
py = 0.53*By^2;                         % specific loss yoke [W/kg]
Pi0 = Gl*pl + Gy*py;
Pi  = kjo*Pi0;
Qm  = kjm*(Gl*1.0 + Gy*0.6);            % magnetizing VA (1.0 and 0.6 VA/kg)
S0  = sqrt(Pi^2 + Qm^2);
I0  = S0/(3*Vp);

%% 12) EFFICIENCY AND REGULATION
eta1   = Q*1e3/(Q*1e3 + Pi + Pc);
eta08  = 0.8*Q*1e3/(0.8*Q*1e3 + Pi + Pc);
x      = sqrt(Pi/Pc);
etamax   = x*Q*1e3/(x*Q*1e3 + 2*Pi);          % maximum efficiency at pf = 1
etamax08 = x*0.8*Q*1e3/(x*0.8*Q*1e3 + 2*Pi);  % maximum efficiency at pf = 0.8
reg    = er*0.8 + ex*0.6;

%% 13) TANK AND COOLING TUBES
Lt = 2*D*1000 + DoH + 2*60;             % [mm]
Wt = DoH + 2*60;
Ht = H*1000 + 500;
St = 2*(Lt + Wt)*Ht/1e6;                % plain tank area [m^2]
Ploss = Pi + Pc;
theta0 = Ploss/(12.5*St);
thmax = 35;                             % allowed mean oil rise [C]
At = (Ploss/thmax - 12.5*St)/(8.8*1.35);
if At <= 0                              % plain tank is enough -> no tubes needed
    At = 0;
end
dt = 0.05; lt = 1.0;                    % tube dia and length [m]
nt = ceil(At/(pi*dt*lt));
theta = Ploss/(12.5*St + 8.8*1.35*nt*pi*dt*lt);

%% 14) PRINT RESULTS
fprintf('\n===== THREE-PHASE TRANSFORMER DESIGN RESULTS =====\n');
fprintf('Rating: %g kVA, %g/%g V, %g Hz, Dyn11\n', Q, VHV, VLV, f);
fprintf('Ip = %.3f A,  Is = %.2f A\n', Ip, Is);

fprintf('\n--- CORE ---\n');
fprintf('Et (initial)          = %.3f V\n', Et0);
fprintf('Ai (initial)          = %.5f m^2\n', Ai0);
fprintf('d (calc / chosen)     = %.4f / %.3f m\n', d0, d);
fprintf('Ai (net) / Agi        = %.2f / %.2f cm^2\n', Ai*1e4, Agi*1e4);
fprintf('Steps a, b, c         = %.1f, %.1f, %.1f mm\n', a*1e3, b*1e3, c*1e3);

fprintf('\n--- WINDOW, YOKE, FRAME ---\n');
fprintf('Kw                    = %.3f\n', Kw);
fprintf('Aw (calc)             = %.4f m^2\n', Aw0);
fprintf('Ww x Hw               = %.0f x %.0f mm  (Aw = %.4f m^2)\n', Ww*1e3, Hw*1e3, Aw);
fprintf('D                     = %.0f mm\n', D*1e3);
fprintf('Ay / Hy               = %.2f cm^2 / %.0f mm\n', Ay*1e4, Hy*1e3);
fprintf('Frame W x H           = %.0f x %.0f mm\n', W*1e3, H*1e3);

fprintf('\n--- LV WINDING (star) ---\n');
fprintf('Ts                    = %d turns\n', Ts);
fprintf('Et / Bm / By          = %.4f V / %.3f T / %.3f T\n', Et, Bm, By);
fprintf('as req / chosen       = %.1f / %d mm^2 (%dx%d mm), delta = %.2f A/mm^2\n', as_req, as, ws, ts, deltas);
fprintf('Lc / bs               = %.1f / %.1f mm\n', LcL, bs);
fprintf('Di / Do / Lmt         = %.0f / %.0f / %.1f mm\n', DiL, DoL, LmtL);

fprintf('\n--- HV WINDING (delta) ---\n');
fprintf('Tp (rated tap)        = %d turns\n', Tp);
fprintf('Tap turns (+5..-5%%)   = %s\n', num2str(Ttap));
fprintf('ap req / chosen       = %.3f / %.3f mm^2 (d = %.2f mm), delta = %.2f A/mm^2\n', ap_req, ap, dw, deltap);
fprintf('Coils                 = %d x %d turns, %d turns/layer, %d layers\n', ncoil, Tcoil, tpl, nlay);
fprintf('V per coil / layer    = %.0f / %.0f V\n', Vcoil, Vlay);
fprintf('Lc / bp               = %.1f / %.1f mm\n', LcH, bp);
fprintf('Di / Do / Lmt         = %.0f / %.0f / %.1f mm\n', DiH, DoH, LmtH);
fprintf('HV-HV clearance       = %.0f mm\n', clrHH);
fprintf('Kw (actual, %d turns) = %.3f\n', Tw, Kw_act);

fprintf('\n--- RESISTANCE, LOSSES, IMPEDANCE ---\n');
fprintf('rp / rs               = %.3f / %.5f ohm\n', rp, rs);
fprintf('Pc (no stray / total) = %.0f / %.0f W\n', Pc0, Pc);
fprintf('Xp                    = %.2f ohm\n', Xp);
fprintf('er / ex / ez          = %.2f / %.2f / %.2f %%\n', er*100, ex*100, ez*100);

fprintf('\n--- CORE LOSS, NO LOAD ---\n');
fprintf('Limb / yoke weight    = %.1f / %.1f kg\n', Gl, Gy);
fprintf('p limb / p yoke       = %.3f / %.3f W/kg\n', pl, py);
fprintf('Pi                    = %.0f W\n', Pi);
fprintf('Qm / S0               = %.0f VAr / %.0f VA\n', Qm, S0);
fprintf('I0                    = %.4f A (%.2f %% of Ip)\n', I0, I0/Ip*100);

fprintf('\n--- PERFORMANCE ---\n');
fprintf('Efficiency FL pf=1    = %.2f %%\n', eta1*100);
fprintf('Efficiency FL pf=0.8  = %.2f %%\n', eta08*100);
fprintf('Max efficiency pf=1   = %.2f %% at %.1f %% load\n', etamax*100, x*100);
fprintf('Max efficiency pf=0.8 = %.2f %% at %.1f %% load\n', etamax08*100, x*100);
fprintf('Regulation (0.8 lag)  = %.2f %%\n', reg*100);

fprintf('\n--- TANK ---\n');
fprintf('Tank L x W x H        = %.0f x %.0f x %.0f mm\n', Lt, Wt, Ht);
fprintf('St                    = %.2f m^2\n', St);
fprintf('Temp rise plain tank  = %.1f C\n', theta0);
fprintf('Tube area required    = %.2f m^2\n', At);
fprintf('Number of tubes       = %d  -> temp rise = %.1f C\n', nt, theta);

%% 14b) AUTOMATIC DESIGN CHECKS
ratioErr = abs(Tp/Ts - Vp/Vs)/(Vp/Vs)*100;     % voltage ratio error [%]
endclr   = 20;                                  % min. winding-to-yoke clearance [mm]
chkName = {'LV current density [A/mm^2]', 'HV current density [A/mm^2]', ...
           'Limb flux density [T]', 'Window space factor (actual)', ...
           'LV axial length + clearances [mm]', 'HV axial length + clearances [mm]', ...
           'HV-HV clearance [mm]', 'Voltage ratio error [%]', 'Impedance [%]', ...
           'Efficiency FL pf=1 [%]', 'Regulation FL pf=0.8 lag [%]', 'Oil temperature rise [C]'};
chkVal  = [deltas, deltap, Bm, Kw_act, LcL + 2*endclr, LcH + 2*endclr, clrHH, ...
           ratioErr, ez*100, eta1*100, reg*100, theta];
chkLim  = {'2.0 - 3.0', '2.0 - 3.0', '1.1 - 1.5', sprintf('%.3f +/- 5%%', Kw), ...
           sprintf('<= %.0f', Hw*1000), sprintf('<= %.0f', Hw*1000), '>= 20', '<= 0.5', ...
           '3 - 6', '>= 97', '<= 5', sprintf('<= %.0f', thmax)};
chkOK   = [deltas >= 2 && deltas <= 3, deltap >= 2 && deltap <= 3, ...
           Bm >= 1.1 && Bm <= 1.5, abs(Kw_act - Kw)/Kw <= 0.05, ...
           LcL + 2*endclr <= Hw*1000, LcH + 2*endclr <= Hw*1000, clrHH >= 20, ...
           ratioErr <= 0.5, ez*100 >= 3 && ez*100 <= 6, eta1*100 >= 97, ...
           reg*100 <= 5, theta <= thmax + 0.05];

fprintf('\n--- AUTOMATIC DESIGN CHECKS ---\n');
fprintf('%-36s %10s   %-16s %s\n', 'Check', 'Value', 'Limit', 'Result');
for n = 1:numel(chkName)
    if chkOK(n), res = 'OK'; else, res = 'NOT OK'; end
    fprintf('%-36s %10.3f   %-16s %s\n', chkName{n}, chkVal(n), chkLim{n}, res);
end
if all(chkOK)
    fprintf('All %d checks passed.\n', numel(chkOK));
else
    warning('%d of %d design checks failed. See the table above.', sum(~chkOK), numel(chkOK));
end

%% 15) FIGURE 1: CORE AND WINDINGS (front view, mm)
figure('Name','Core and windings','Color','w'); hold on; axis equal; axis off;
aa = a*1e3; DD = D*1e3; HHw = Hw*1e3; HHy = Hy*1e3; WW = W*1e3; HH = H*1e3;
coreC = [0.79 0.81 0.84];
rectangle('Position',[0 0 WW HHy],'FaceColor',coreC);           % bottom yoke
rectangle('Position',[0 HH-HHy WW HHy],'FaceColor',coreC);      % top yoke
xs = [0 DD 2*DD];
for k = 1:3
    rectangle('Position',[xs(k) HHy aa HHw],'FaceColor',coreC); % limbs
    cx = xs(k) + aa/2;
    for sd = [-1 1]
        % LV winding
        r0 = DiL/2; r1 = DoL/2; z0 = HHy + (HHw - LcL)/2;
        if sd > 0, xl = cx + r0; else, xl = cx - r1; end
        rectangle('Position',[xl z0 r1-r0 LcL],'FaceColor',[0.91 0.64 0.24]);
        % HV winding
        r0 = DiH/2; r1 = DoH/2; z0 = HHy + (HHw - LcH)/2;
        if sd > 0, xl = cx + r0; else, xl = cx - r1; end
        rectangle('Position',[xl z0 r1-r0 LcH],'FaceColor',[0.31 0.50 0.75]);
    end
end
title(sprintf('Core frame %.0f x %.0f mm, window %.0f x %.0f mm', WW, HH, Ww*1e3, HHw));
text(WW/2, -40, sprintf('W = %.0f mm', WW), 'HorizontalAlignment','center');
text(WW+120, HH/2, sprintf('H = %.0f mm', HH), 'Rotation',90, 'HorizontalAlignment','center');
text(0, HH+40, 'Grey: CRGO core   Orange: LV (Y)   Blue: HV (D)');
xlim([-150 WW+150]); ylim([-80 HH+80]);
save_figure(gcf, outdir, 'fig1_core_windings');

%% 16) EQUIVALENT CIRCUIT PARAMETERS (per phase)
kr  = Vp/Vs;                        % phase voltage ratio HV/LV
Req = Pc/(3*Ip^2);                  % equivalent resistance referred to HV [ohm]
Xeq = Xp;                           % equivalent leakage reactance referred to HV [ohm]
Zeq = sqrt(Req^2 + Xeq^2);
Rc  = Vp^2/(Pi/3);                  % core-loss resistance (HV side) [ohm]
Xm  = Vp^2/(Qm/3);                  % magnetizing reactance (HV side) [ohm]
R2  = Req/kr^2;  X2 = Xeq/kr^2;     % referred to LV side [ohm]

fprintf('\n--- EQUIVALENT CIRCUIT (per phase) ---\n');
fprintf('Turns/voltage ratio   = %.3f\n', kr);
fprintf('Referred to HV: Req = %.2f ohm, Xeq = %.2f ohm, Zeq = %.2f ohm\n', Req, Xeq, Zeq);
fprintf('                Rc  = %.3f Mohm, Xm = %.3f Mohm\n', Rc/1e6, Xm/1e6);
fprintf('Referred to LV: Req = %.4f ohm, Xeq = %.4f ohm\n', R2, X2);
fprintf('                Rc  = %.1f ohm, Xm = %.1f ohm\n', Rc/kr^2, Xm/kr^2);

%% 17) PREDICTED OPEN-CIRCUIT AND SHORT-CIRCUIT TEST RESULTS
% OC test: rated voltage on LV side, HV open
V_oc  = VLV;
P_oc  = Pi;
I_oc  = S0/(sqrt(3)*VLV);           % LV line current
pf_oc = Pi/S0;
% SC test: LV shorted, rated current on HV side
I_sc  = sqrt(3)*Ip;                 % HV line current
V_sc  = Ip*Zeq;                     % HV line voltage (delta: line = phase)
P_sc  = Pc;
pf_sc = Req/Zeq;

fprintf('\n--- PREDICTED TEST RESULTS ---\n');
fprintf('OC test (LV side): V = %.0f V, I0 = %.3f A, P0 = %.0f W, pf = %.3f\n', V_oc, I_oc, P_oc, pf_oc);
fprintf('SC test (HV side): Vsc = %.0f V (%.2f %%), Isc = %.2f A, Psc = %.0f W, pf = %.3f\n', ...
        V_sc, V_sc/VHV*100, I_sc, P_sc, pf_sc);

%% 18) FIGURE 2: LOSSES AND EFFICIENCY VS LOAD (pf = 0.8)
xl   = 0:0.01:1.25;                 % per-unit load
Pcu  = xl.^2*Pc;                    % copper loss [W]
Pfe  = Pi*ones(size(xl));           % core loss [W]
eta  = 100*xl*Q*1e3*0.8./(xl*Q*1e3*0.8 + Pfe + Pcu);
[etapk, ipk] = max(eta);

figure('Name','Losses and efficiency','Color','w');
subplot(2,1,1);
plot(xl*100, Pfe, 'LineWidth',1.5); hold on;
plot(xl*100, Pcu, 'LineWidth',1.5);
plot(xl*100, Pfe+Pcu, 'k--', 'LineWidth',1.2);
plot(x*100, Pi, 'ko', 'MarkerFaceColor','y');
grid on; xlabel('Load [%]'); ylabel('Loss [W]');
legend('Core loss P_i','Copper loss P_{cu}','Total loss','P_{cu} = P_i','Location','northwest');
title('Transformer losses versus load');
subplot(2,1,2);
plot(xl*100, eta, 'LineWidth',1.5); hold on;
plot(xl(ipk)*100, etapk, 'ro', 'MarkerFaceColor','r');
text(xl(ipk)*100+3, etapk-0.4, sprintf('\\eta_{max} = %.2f %% at %.0f %% load', etapk, xl(ipk)*100));
grid on; xlabel('Load [%]'); ylabel('Efficiency [%]'); ylim([94 99.5]);
title('Efficiency versus load (pf = 0.8)');
save_figure(gcf, outdir, 'fig2_losses_efficiency');

%% 19) FIGURE 3: EFFICIENCY VS LOAD FOR DIFFERENT POWER FACTORS
pfs = [1 0.8 0.6];
figure('Name','Efficiency vs pf','Color','w'); hold on;
for n = 1:numel(pfs)
    etan = 100*xl*Q*1e3*pfs(n)./(xl*Q*1e3*pfs(n) + Pi + xl.^2*Pc);
    plot(xl*100, etan, 'LineWidth',1.5);
end
grid on; xlabel('Load [%]'); ylabel('Efficiency [%]'); ylim([94 99.5]);
legend('pf = 1.0','pf = 0.8','pf = 0.6','Location','southeast');
title('Efficiency versus load for different power factors');
save_figure(gcf, outdir, 'fig3_efficiency_pf');

%% 20) FIGURE 4: VOLTAGE REGULATION (exact phasor calculation)
pfv  = linspace(0.5,1,51);
phi  = acos(pfv);
% full load, lagging and leading
Ilag  = Is*(cos(phi) - 1j*sin(phi));
Ilead = Is*(cos(phi) + 1j*sin(phi));
reglag  = (abs(Vs + Ilag*(R2 + 1j*X2))  - Vs)/Vs*100;
reglead = (abs(Vs + Ilead*(R2 + 1j*X2)) - Vs)/Vs*100;
% regulation versus load at pf = 0.8 lagging
I08   = Is*xl*(0.8 - 1j*0.6);
reg08 = (abs(Vs + I08*(R2 + 1j*X2)) - Vs)/Vs*100;
regFL = (abs(Vs + Is*(0.8 - 1j*0.6)*(R2 + 1j*X2)) - Vs)/Vs*100;

figure('Name','Voltage regulation','Color','w');
subplot(2,1,1);
plot(pfv, reglag, 'LineWidth',1.5); hold on;
plot(pfv, reglead, 'LineWidth',1.5);
plot([0.5 1], [0 0], 'k:');
grid on; xlabel('Power factor'); ylabel('Regulation [%]');
legend('Lagging','Leading','Location','west');
title('Full-load voltage regulation versus power factor');
subplot(2,1,2);
plot(xl*100, reg08, 'LineWidth',1.5);
grid on; xlabel('Load [%]'); ylabel('Regulation [%]');
title('Voltage regulation versus load (pf = 0.8 lagging)');
save_figure(gcf, outdir, 'fig4_regulation');

fprintf('\n--- EXACT REGULATION ---\n');
fprintf('Full load, pf 0.8 lag  = %.2f %%\n', regFL);
fprintf('Full load, pf 1.0      = %.2f %%\n', reglag(end));
fprintf('Full load, pf 0.8 lead = %.2f %%\n', reglead(abs(pfv - 0.8) < 1e-9));

%% 21) FIGURE 5: PHASOR DIAGRAM (full load, pf = 0.8 lagging, referred to LV)
V2  = Vs;                               % reference phasor
I2  = Is*(0.8 - 1j*0.6);
VR  = I2*R2;  VX = 1j*I2*X2;
V1  = V2 + VR + VX;
mg  = 5;                                % drops magnified for visibility
P1  = V2;  P2 = V2 + mg*VR;  P3 = P2 + mg*VX;
kI  = 0.8*Vs/Is;                        % scale factor for drawing the current arrow [V/A]
I2d = I2*kI;                            % current arrow (drawing only)

figure('Name','Phasor diagram','Color','w'); hold on; axis equal; grid on;
quiver(0,0,real(V2),imag(V2),0,'b','LineWidth',1.8,'MaxHeadSize',0.08);
quiver(real(P1),imag(P1),real(mg*VR),imag(mg*VR),0,'Color',[0.85 0.33 0.10],'LineWidth',1.8,'MaxHeadSize',0.6);
quiver(real(P2),imag(P2),real(mg*VX),imag(mg*VX),0,'Color',[0.47 0.67 0.19],'LineWidth',1.8,'MaxHeadSize',0.4);
quiver(0,0,real(P3),imag(P3),0,'k','LineWidth',1.8,'MaxHeadSize',0.08);
quiver(0,0,real(I2d),imag(I2d),0,'r','LineWidth',1.8,'MaxHeadSize',0.1);
text(real(V2)/2, -8, 'V_2', 'Color','b');
text(real(P3)/2-20, imag(P3)/2+10, 'V_1''', 'Color','k');
text(real(P1)+3, imag(mg*VR)/2-6, 'I_2R_{eq}', 'Color',[0.85 0.33 0.10]);
text(real(P2)+6, imag(P2)+imag(mg*VX)/2, 'jI_2X_{eq}', 'Color',[0.47 0.67 0.19]);
text(real(I2d)/2+10, imag(I2d)/2, 'I_2', 'Color','r');
xlabel('Real [V]'); ylabel('Imaginary [V]');
title(sprintf('Phasor diagram (LV side), |V_1''| = %.1f V, \\delta = %.2f\\circ  (drops x%d)', ...
      abs(V1), angle(V1)*180/pi, mg));
save_figure(gcf, outdir, 'fig5_phasor');

%% 22) FIGURE 6: ALL-DAY EFFICIENCY
% [start hour, end hour, load (pu), power factor]
prof = [ 0  6 0.3 0.90;
         6  8 0.6 0.85;
         8 12 0.9 0.80;
        12 13 0.6 0.80;
        13 18 1.0 0.80;
        18 22 0.8 0.85;
        22 24 0.4 0.90];
hrs  = prof(:,2) - prof(:,1);
Eout = sum(prof(:,3).*prof(:,4).*hrs)*Q;      % output energy [kWh]
Ecu  = sum(prof(:,3).^2.*hrs)*Pc/1000;        % copper loss energy [kWh]
Efe  = 24*Pi/1000;                            % core loss energy [kWh]
etaAD = Eout/(Eout + Ecu + Efe)*100;
loadh = zeros(1,24);
for r = 1:size(prof,1)
    loadh(prof(r,1)+1:prof(r,2)) = prof(r,3);
end

figure('Name','All-day efficiency','Color','w');
subplot(2,1,1);
stairs(0:24, [loadh loadh(end)]*Q, 'LineWidth',1.5);
grid on; xlim([0 24]); ylim([0 110]); xlabel('Hour'); ylabel('Load [kVA]');
title('Daily load profile');
subplot(2,1,2);
bar(0.5:1:23.5, [Pi*ones(24,1), (loadh.^2)'*Pc], 'stacked');
grid on; xlim([0 24]); xlabel('Hour'); ylabel('Loss [W]');
legend('Core loss','Copper loss','Location','northwest');
title(sprintf('Hourly losses, all-day efficiency = %.2f %%', etaAD));
save_figure(gcf, outdir, 'fig6_all_day');

fprintf('\n--- ALL-DAY EFFICIENCY ---\n');
fprintf('Output energy         = %.0f kWh\n', Eout);
fprintf('Copper / core loss    = %.2f / %.2f kWh\n', Ecu, Efe);
fprintf('All-day efficiency    = %.2f %%\n', etaAD);

%% 23) FIGURE 7: EFFECT OF FLUX DENSITY ON THE DESIGN (Et and window kept constant)
Bv = 1.1:0.02:1.5;
nB = numel(Bv);
dv = zeros(1,nB); Gv = dv; Piv = dv; Pcv = dv;
for n = 1:nB
    Aiv = Et/(4.44*f*Bv(n));
    dv(n) = sqrt(Aiv/kc);
    Wv  = 2*(Ww + dv(n)) + 0.9*dv(n);
    Glv = 3*Hw*Aiv*gam;
    Gyv = 2*Wv*ky*Aiv*gam;
    Gv(n)  = Glv + Gyv;
    Piv(n) = kjo*(Glv*0.53*Bv(n)^2 + Gyv*0.53*(Bv(n)/ky)^2);
    DiLv = dv(n)*1000 + 8;  DoLv = DiLv + 2*bs;
    DiHv = DoLv + 2*gapLH;  DoHv = DiHv + 2*bp;
    LmtLv = pi*(DiLv + DoLv)/2;  LmtHv = pi*(DiHv + DoHv)/2;
    Pcv(n) = kstr*3*(Ip^2*rho*Tp*(LmtHv/1000)/ap + Is^2*rho*Ts*(LmtLv/1000)/as);
end

figure('Name','Effect of flux density','Color','w');
subplot(2,1,1);
plot(Bv, Gv, 'LineWidth',1.5); hold on;
plot(Bm, Gl+Gy, 'ro', 'MarkerFaceColor','r');
grid on; xlabel('B_m [T]'); ylabel('Core weight [kg]');
legend('Core weight','Chosen design','Location','northeast');
title('Effect of limb flux density on core weight');
subplot(2,1,2);
plot(Bv, Piv, 'LineWidth',1.5); hold on;
plot(Bv, Pcv, 'LineWidth',1.5);
plot(Bv, Piv + Pcv, 'k--', 'LineWidth',1.2);
grid on; xlabel('B_m [T]'); ylabel('Loss [W]');
legend('Core loss','Copper loss','Total loss','Location','east');
title('Effect of limb flux density on losses');
save_figure(gcf, outdir, 'fig7_flux_density');

fprintf('\n--- FLUX DENSITY STUDY ---\n');
fprintf('Bm = %.2f T: core = %.0f kg, Pi = %.0f W, Pc = %.0f W\n', [Bv([1 end]); Gv([1 end]); Piv([1 end]); Pcv([1 end])]);
fprintf('\nAll 7 figures saved as PNG files in:\n%s\n', outdir);

%% LOCAL FUNCTION: save a figure without stopping the script if it fails
function save_figure(h, folder, name)
    try
        saveas(h, fullfile(folder, [name '.png']));
    catch err
        warning('Figure "%s" could not be saved: %s', name, err.message);
    end
end
