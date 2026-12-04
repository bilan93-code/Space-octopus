    pour GND = { name = motor_return, layers = [In1.Cu], outline = [[68.2000,0.0000],[68.1065,3.5693],[67.8264,7.1288],[67.3603,10.6688],[66.7097,14.1796],[65.8761,17.6515],[64.8621,21.0750],[63.6702,24.4407],[62.3038,27.7394],[60.7666,30.9622],[59.0629,34.1000],[57.1973,37.1444],[55.1750,40.0870],[53.0014,42.9197],[50.6825,45.6347],[48.2247,48.2247],[45.6347,50.6825],[42.9197,53.0014],[40.0870,55.1750],[37.1444,57.1973],[34.1000,59.0629],[30.9622,60.7666],[27.7394,62.3038],[24.4407,63.6702],[21.0750,64.8621],[17.6515,65.8761],[14.1796,66.7097],[10.6688,67.3603],[7.1288,67.8264],[3.5693,68.1065],[0.0000,68.2000],[-3.5693,68.1065],[-7.1288,67.8264],[-10.6688,67.3603],[-14.1796,66.7097],[-17.6515,65.8761],[-21.0750,64.8621],[-24.4407,63.6702],[-27.7394,62.3038],[-30.9622,60.7666],[-34.1000,59.0629],[-37.1444,57.1973],[-40.0870,55.1750],[-42.9197,53.0014],[-45.6347,50.6825],[-48.2247,48.2247],[-50.6825,45.6347],[-53.0014,42.9197],[-55.1750,40.0870],[-57.1973,37.1444],[-59.0629,34.1000],[-60.7666,30.9622],[-62.3038,27.7394],[-63.6702,24.4407],[-64.8621,21.0750],[-65.8761,17.6515],[-66.7097,14.1796],[-67.3603,10.6688],[-67.8264,7.1288],[-68.1065,3.5693],[-68.2000,0.0000],[-68.1065,-3.5693],[-67.8264,-7.1288],[-67.3603,-10.6688],[-66.7097,-14.1796],[-65.8761,-17.6515],[-64.8621,-21.0750],[-63.6702,-24.4407],[-62.3038,-27.7394],[-60.7666,-30.9622],[-59.0629,-34.1000],[-57.1973,-37.1444],[-55.1750,-40.0870],[-53.0014,-42.9197],[-50.6825,-45.6347],[-48.2247,-48.2247],[-45.6347,-50.6825],[-42.9197,-53.0014],[-40.0870,-55.1750],[-37.1444,-57.1973],[-34.1000,-59.0629],[-30.9622,-60.7666],[-27.7394,-62.3038],[-24.4407,-63.6702],[-21.0750,-64.8621],[-17.6515,-65.8761],[-14.1796,-66.7097],[-10.6688,-67.3603],[-7.1288,-67.8264],[-3.5693,-68.1065],[-0.0000,-68.2000],[3.5693,-68.1065],[7.1288,-67.8264],[10.6688,-67.3603],[14.1796,-66.7097],[17.6515,-65.8761],[21.0750,-64.8621],[24.4407,-63.6702],[27.7394,-62.3038],[30.9622,-60.7666],[34.1000,-59.0629],[37.1444,-57.1973],[40.0870,-55.1750],[42.9197,-53.0014],[45.6347,-50.6825],[48.2247,-48.2247],[50.6825,-45.6347],[53.0014,-42.9197],[55.1750,-40.0870],[57.1973,-37.1444],[59.0629,-34.1000],[60.7666,-30.9622],[62.3038,-27.7394],[63.6702,-24.4407],[64.8621,-21.0750],[65.8761,-17.6515],[66.7097,-14.1796],[67.3603,-10.6688],[67.8264,-7.1288],[68.1065,-3.5693]], priority = 1, connect = solid }
    pour VBUS = { name = bus_distribution, layers = [In2.Cu], outline = [[-56.0000,-2.0000],[-53.0000,31.0000],[-36.0000,47.0000],[34.0000,47.0000],[52.0000,35.0000],[55.0000,10.0000],[27.0000,-16.0000],[-16.0000,-16.0000],[-44.0000,-10.0000]], priority = 2, connect = solid }
    pour VBUS = { name = terminal_1, layers = [F.Cu, B.Cu], outline = [[-54.0000,10.0000],[-44.0000,10.0000],[-44.0000,20.0000],[-54.0000,20.0000]], priority = 4, connect = solid }
    pour GND = { name = terminal_2, layers = [F.Cu, B.Cu], outline = [[-53.0000,-12.0000],[-43.0000,-12.0000],[-43.0000,-2.0000],[-53.0000,-2.0000]], priority = 4, connect = solid }
    pour PH_U = { name = terminal_3, layers = [F.Cu, B.Cu], outline = [[-42.0000,35.0000],[-32.0000,35.0000],[-32.0000,45.0000],[-42.0000,45.0000]], priority = 4, connect = solid }
    pour PH_V = { name = terminal_4, layers = [F.Cu, B.Cu], outline = [[-5.0000,46.0000],[5.0000,46.0000],[5.0000,56.0000],[-5.0000,56.0000]], priority = 4, connect = solid }
    pour PH_W = { name = terminal_5, layers = [F.Cu, B.Cu], outline = [[32.0000,35.0000],[42.0000,35.0000],[42.0000,45.0000],[32.0000,45.0000]], priority = 4, connect = solid }
    track VBUS = { layer = F.Cu, width = 1.550, from = [-24.000, 20.000], to = [-24.000, 18.000] }
    track VBUS = { layer = F.Cu, width = 1.950, from = [-24.000, 18.000], to = [-24.000, 12.500] }
    track VBUS = { layer = F.Cu, width = 1.800, from = [-24.000, 12.500], to = [-24.000, 11.425] }
    via VBUS = { at = [-24.750, 12.075], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-24.000, 12.075], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-23.250, 12.075], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-24.750, 12.775], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-24.000, 12.775], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-23.250, 12.775], size = 0.650, drill = 0.300 }
    track GND = { layer = F.Cu, width = 1.800, from = [-24.000, 8.575], to = [-24.000, 6.975] }
    via GND = { at = [-24.750, 6.975], size = 0.650, drill = 0.300 }
    via GND = { at = [-24.000, 6.975], size = 0.650, drill = 0.300 }
    via GND = { at = [-23.250, 6.975], size = 0.650, drill = 0.300 }
    via GND = { at = [-24.750, 7.675], size = 0.650, drill = 0.300 }
    via GND = { at = [-24.000, 7.675], size = 0.650, drill = 0.300 }
    via GND = { at = [-23.250, 7.675], size = 0.650, drill = 0.300 }
    track LS_U = { layer = F.Cu, width = 1.550, from = [-9.460, 20.000], to = [-9.460, 18.200] }
    track LS_U = { layer = F.Cu, width = 2.900, from = [-9.460, 18.200], to = [-9.460, 16.155] }
    track GND = { layer = F.Cu, width = 2.900, from = [-9.460, 10.445], to = [-11.260, 9.645] }
    track GND = { layer = F.Cu, width = 2.900, from = [-11.260, 9.645], to = [-11.860, 9.295] }
    via GND = { at = [-12.730, 8.595], size = 0.680, drill = 0.350 }
    via GND = { at = [-11.950, 8.595], size = 0.680, drill = 0.350 }
    via GND = { at = [-11.170, 8.595], size = 0.680, drill = 0.350 }
    via GND = { at = [-10.390, 8.595], size = 0.680, drill = 0.350 }
    via GND = { at = [-12.730, 9.395], size = 0.680, drill = 0.350 }
    via GND = { at = [-11.950, 9.395], size = 0.680, drill = 0.350 }
    via GND = { at = [-11.170, 9.395], size = 0.680, drill = 0.350 }
    via GND = { at = [-10.390, 9.395], size = 0.680, drill = 0.350 }
    track PH_U = { layer = F.Cu, width = 1.600, from = [-21.460, 20.000], to = [-21.460, 22.770] }
    track PH_U = { layer = F.Cu, width = 2.400, from = [-21.460, 22.770], to = [-12.000, 22.770] }
    track PH_U = { layer = F.Cu, width = 1.600, from = [-12.000, 22.770], to = [-12.000, 20.000] }
    track PH_U = { layer = In3.Cu, width = 1.600, from = [-21.460, 20.000], to = [-21.460, 22.770] }
    track PH_U = { layer = In3.Cu, width = 2.400, from = [-21.460, 22.770], to = [-12.000, 22.770] }
    track PH_U = { layer = In3.Cu, width = 1.600, from = [-12.000, 22.770], to = [-12.000, 20.000] }
    track VBUS = { layer = F.Cu, width = 1.550, from = [12.000, 20.000], to = [12.000, 18.000] }
    track VBUS = { layer = F.Cu, width = 1.800, from = [12.000, 12.500], to = [12.000, 11.425] }
    via VBUS = { at = [11.250, 12.075], size = 0.650, drill = 0.300 }
    via VBUS = { at = [12.000, 12.075], size = 0.650, drill = 0.300 }
    via VBUS = { at = [12.750, 12.075], size = 0.650, drill = 0.300 }
    via VBUS = { at = [11.250, 12.775], size = 0.650, drill = 0.300 }
    via VBUS = { at = [12.000, 12.775], size = 0.650, drill = 0.300 }
    via VBUS = { at = [12.750, 12.775], size = 0.650, drill = 0.300 }
    track GND = { layer = F.Cu, width = 1.800, from = [12.000, 8.575], to = [12.000, 6.975] }
    via GND = { at = [11.250, 6.975], size = 0.650, drill = 0.300 }
    via GND = { at = [12.000, 6.975], size = 0.650, drill = 0.300 }
    via GND = { at = [12.750, 6.975], size = 0.650, drill = 0.300 }
    via GND = { at = [11.250, 7.675], size = 0.650, drill = 0.300 }
    via GND = { at = [12.000, 7.675], size = 0.650, drill = 0.300 }
    via GND = { at = [12.750, 7.675], size = 0.650, drill = 0.300 }
    track LS_V = { layer = F.Cu, width = 1.550, from = [26.540, 20.000], to = [26.540, 18.200] }
    track LS_V = { layer = F.Cu, width = 2.900, from = [26.540, 18.200], to = [26.540, 13.855] }
    track GND = { layer = F.Cu, width = 3.000, from = [26.540, 8.145], to = [26.540, 5.945] }
    via GND = { at = [25.370, 6.145], size = 0.680, drill = 0.350 }
    via GND = { at = [26.150, 6.145], size = 0.680, drill = 0.350 }
    via GND = { at = [26.930, 6.145], size = 0.680, drill = 0.350 }
    via GND = { at = [27.710, 6.145], size = 0.680, drill = 0.350 }
    via GND = { at = [25.370, 6.945], size = 0.680, drill = 0.350 }
    via GND = { at = [26.150, 6.945], size = 0.680, drill = 0.350 }
    via GND = { at = [26.930, 6.945], size = 0.680, drill = 0.350 }
    via GND = { at = [27.710, 6.945], size = 0.680, drill = 0.350 }
    track PH_V = { layer = F.Cu, width = 1.600, from = [14.540, 20.000], to = [14.540, 22.770] }
    track PH_V = { layer = F.Cu, width = 2.400, from = [14.540, 22.770], to = [24.000, 22.770] }
    track PH_V = { layer = F.Cu, width = 1.600, from = [24.000, 22.770], to = [24.000, 20.000] }
    track PH_V = { layer = In3.Cu, width = 1.600, from = [14.540, 20.000], to = [14.540, 22.770] }
    track PH_V = { layer = In3.Cu, width = 2.400, from = [14.540, 22.770], to = [24.000, 22.770] }
    track PH_V = { layer = In3.Cu, width = 1.600, from = [24.000, 22.770], to = [24.000, 20.000] }
    track VBUS = { layer = F.Cu, width = 1.550, from = [-6.000, -1.000], to = [-6.000, -3.000] }
    track VBUS = { layer = F.Cu, width = 1.950, from = [-6.000, -3.000], to = [-6.000, -8.500] }
    track VBUS = { layer = F.Cu, width = 1.800, from = [-6.000, -8.500], to = [-6.000, -9.575] }
    via VBUS = { at = [-6.750, -8.925], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-6.000, -8.925], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-5.250, -8.925], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-6.750, -8.225], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-6.000, -8.225], size = 0.650, drill = 0.300 }
    via VBUS = { at = [-5.250, -8.225], size = 0.650, drill = 0.300 }
    track GND = { layer = F.Cu, width = 1.800, from = [-6.000, -12.425], to = [-6.000, -14.025] }
    via GND = { at = [-6.750, -14.025], size = 0.650, drill = 0.300 }
    via GND = { at = [-6.000, -14.025], size = 0.650, drill = 0.300 }
    via GND = { at = [-5.250, -14.025], size = 0.650, drill = 0.300 }
    via GND = { at = [-6.750, -13.325], size = 0.650, drill = 0.300 }
    via GND = { at = [-6.000, -13.325], size = 0.650, drill = 0.300 }
    via GND = { at = [-5.250, -13.325], size = 0.650, drill = 0.300 }
    track LS_W = { layer = F.Cu, width = 1.550, from = [8.540, -1.000], to = [8.540, -2.800] }
    track LS_W = { layer = F.Cu, width = 2.900, from = [8.540, -2.800], to = [8.540, -7.145] }
    track GND = { layer = F.Cu, width = 3.000, from = [8.540, -12.855], to = [8.540, -15.055] }
    via GND = { at = [7.370, -14.855], size = 0.680, drill = 0.350 }
    via GND = { at = [8.150, -14.855], size = 0.680, drill = 0.350 }
    via GND = { at = [8.930, -14.855], size = 0.680, drill = 0.350 }
    via GND = { at = [9.710, -14.855], size = 0.680, drill = 0.350 }
    via GND = { at = [7.370, -14.055], size = 0.680, drill = 0.350 }
    via GND = { at = [8.150, -14.055], size = 0.680, drill = 0.350 }
    via GND = { at = [8.930, -14.055], size = 0.680, drill = 0.350 }
    via GND = { at = [9.710, -14.055], size = 0.680, drill = 0.350 }
    track PH_W = { layer = F.Cu, width = 1.600, from = [-3.460, -1.000], to = [-3.460, 1.770] }
    track PH_W = { layer = F.Cu, width = 2.400, from = [-3.460, 1.770], to = [6.000, 1.770] }
    track PH_W = { layer = F.Cu, width = 1.600, from = [6.000, 1.770], to = [6.000, -1.000] }
    track PH_W = { layer = In3.Cu, width = 1.600, from = [-3.460, -1.000], to = [-3.460, 1.770] }
    track PH_W = { layer = In3.Cu, width = 2.400, from = [-3.460, 1.770], to = [6.000, 1.770] }
    track PH_W = { layer = In3.Cu, width = 1.600, from = [6.000, 1.770], to = [6.000, -1.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [-49.000, 15.000], to = [-49.000, 25.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [-49.000, 25.000], to = [-43.000, 31.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [-43.000, 31.000], to = [-31.750, 31.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [-31.750, 31.000], to = [-22.750, 40.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [-22.750, 40.000], to = [-18.750, 36.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [-18.750, 36.000], to = [10.250, 36.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [10.250, 36.000], to = [14.250, 40.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [14.250, 40.000], to = [20.300, 33.950] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [20.300, 33.950], to = [26.000, 33.950] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [26.000, 33.950], to = [29.000, 31.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [29.000, 31.000], to = [32.250, 31.000] }
    track VBUS = { layer = B.Cu, width = 4.000, from = [32.250, 31.000], to = [41.250, 22.000] }
    track VBUS = { layer = F.Cu, width = 2.200, from = [-37.000, 19.450], to = [-41.500, 19.450] }
    track VBUS = { layer = F.Cu, width = 2.200, from = [-41.500, 19.450], to = [-45.950, 15.000] }
    track GND = { layer = F.Cu, width = 2.200, from = [-37.000, 14.550], to = [-39.000, 14.550] }
    via GND = { at = [-40.200, 14.125], size = 0.680, drill = 0.350 }
    via GND = { at = [-39.400, 14.125], size = 0.680, drill = 0.350 }
    via GND = { at = [-38.600, 14.125], size = 0.680, drill = 0.350 }
    via GND = { at = [-40.200, 14.975], size = 0.680, drill = 0.350 }
    via GND = { at = [-39.400, 14.975], size = 0.680, drill = 0.350 }
    via GND = { at = [-38.600, 14.975], size = 0.680, drill = 0.350 }
    track VBUS = { layer = B.Cu, width = 1.550, from = [-24.000, 20.000], to = [-24.000, 16.900] }
    track VBUS = { layer = B.Cu, width = 1.550, from = [12.000, 20.000], to = [12.000, 16.900] }
    track VBUS = { layer = B.Cu, width = 1.550, from = [-6.000, -1.000], to = [-6.000, -4.100] }
    track PH_W = { layer = B.Cu, width = 1.550, from = [6.000, -1.000], to = [6.000, -4.100] }
    track PH_U = { layer = F.Cu, width = 3.2, from = [-18.5, 22.77], to = [-19, 29.5] }
    track PH_U = { layer = F.Cu, width = 3.2, from = [-19, 29.5], to = [-21, 32] }
    track PH_U = { layer = F.Cu, width = 3.2, from = [-21, 32], to = [-37, 40] }
    track PH_V = { layer = F.Cu, width = 3.2, from = [17.5, 22.77], to = [17, 32] }
    track PH_V = { layer = F.Cu, width = 3.2, from = [17, 32], to = [11, 38] }
    track PH_V = { layer = F.Cu, width = 3.2, from = [11, 38], to = [0, 51] }
    track PH_U = { layer = In3.Cu, width = 3.2, from = [-18.5, 22.77], to = [-19, 29.5] }
    track PH_U = { layer = In3.Cu, width = 3.2, from = [-19, 29.5], to = [-21, 32] }
    track PH_U = { layer = In3.Cu, width = 3.2, from = [-21, 32], to = [-37, 40] }
    track PH_V = { layer = In3.Cu, width = 3.2, from = [17.5, 22.77], to = [17, 32] }
    track PH_V = { layer = In3.Cu, width = 3.2, from = [17, 32], to = [11, 38] }
    track PH_V = { layer = In3.Cu, width = 3.2, from = [11, 38], to = [0, 51] }
    track PH_W = { layer = In3.Cu, width = 3.2, from = [-0.5, 1.77], to = [1, -3.5] }
    track PH_W = { layer = In3.Cu, width = 3.2, from = [1, -3.5], to = [2.5, -4.5] }
    track PH_W = { layer = In3.Cu, width = 3.2, from = [2.5, -4.5], to = [10, -4] }
    track PH_W = { layer = In3.Cu, width = 3.2, from = [10, -4], to = [11.5, -2] }
    track PH_W = { layer = In3.Cu, width = 3.2, from = [11.5, -2], to = [12, 1] }
    track PH_W = { layer = In3.Cu, width = 3.2, from = [12, 1], to = [29.5, 18.5] }
    track PH_W = { layer = In3.Cu, width = 3.2, from = [29.5, 18.5], to = [37, 40] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [6, -4.1], to = [9.5, -4] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [9.5, -4], to = [11, -2.5] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [11, -2.5], to = [12.5, 0] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [38.5, 18.5], to = [42.5, 18.5] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [42.5, 18.5], to = [44.5, 20] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [44.5, 20], to = [45, 24] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [45, 24], to = [37, 40] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [-24, 16.9], to = [-38, 17] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [-38, 17], to = [-41, 17.5] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [-41, 17.5], to = [-49, 15] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [12, 16.9], to = [15, 16.5] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [15, 16.5], to = [17.5, 18.5] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [17.5, 18.5], to = [17, 37.5] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [17, 37.5], to = [14.25, 40] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [-6, -4.1], to = [-9.5, -4.5] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [-9.5, -4.5], to = [-11, -3.5] }
    track VBUS = { layer = B.Cu, width = 3.2, from = [-11, -3.5], to = [-24, 16.9] }
    track PUMP_LO = { layer = F.Cu, width = 0.150, from = [2.90000, 10.75000], to = [3.45000, 10.75000] }
    via PUMP_LO = { at = [3.45000, 10.75000], size = 0.550, drill = 0.250 }
    track PUMP_HI = { layer = F.Cu, width = 0.150, from = [2.90000, 11.25000], to = [4.08000, 11.25000] }
    via PUMP_HI = { at = [4.08000, 11.25000], size = 0.550, drill = 0.250 }
    track AUX12 = { layer = F.Cu, width = 0.150, from = [2.90000, 11.75000], to = [3.45000, 11.75000] }
    via AUX12 = { at = [3.45000, 11.75000], size = 0.550, drill = 0.250 }
    track VBUS = { layer = F.Cu, width = 0.150, from = [2.90000, 12.25000], to = [4.08000, 12.25000] }
    via VBUS = { at = [4.08000, 12.25000], size = 0.550, drill = 0.250 }
    track VCP = { layer = F.Cu, width = 0.150, from = [2.90000, 12.75000], to = [3.45000, 12.75000] }
    via VCP = { at = [3.45000, 12.75000], size = 0.550, drill = 0.250 }
    track DRV_UH = { layer = F.Cu, width = 0.150, from = [2.90000, 13.25000], to = [4.08000, 13.25000] }
    via DRV_UH = { at = [4.08000, 13.25000], size = 0.550, drill = 0.250 }
    track PH_U = { layer = F.Cu, width = 0.150, from = [2.90000, 13.75000], to = [3.45000, 13.75000] }
    via PH_U = { at = [3.45000, 13.75000], size = 0.550, drill = 0.250 }
    track DRV_UL = { layer = F.Cu, width = 0.150, from = [2.90000, 14.25000], to = [4.08000, 14.25000] }
    via DRV_UL = { at = [4.08000, 14.25000], size = 0.550, drill = 0.250 }
    track KS_U_P = { layer = F.Cu, width = 0.150, from = [2.90000, 14.75000], to = [3.45000, 14.75000] }
    via KS_U_P = { at = [3.45000, 14.75000], size = 0.550, drill = 0.250 }
    track KS_V_N = { layer = F.Cu, width = 0.150, from = [2.25000, 15.90000], to = [2.25000, 16.45000] }
    via KS_V_N = { at = [2.25000, 16.45000], size = 0.550, drill = 0.250 }
    track KS_V_P = { layer = F.Cu, width = 0.150, from = [1.75000, 15.90000], to = [1.75000, 17.08000] }
    via KS_V_P = { at = [1.75000, 17.08000], size = 0.550, drill = 0.250 }
    track DRV_VL = { layer = F.Cu, width = 0.150, from = [1.25000, 15.90000], to = [1.25000, 16.45000] }
    via DRV_VL = { at = [1.25000, 16.45000], size = 0.550, drill = 0.250 }
    track PH_V = { layer = F.Cu, width = 0.150, from = [0.75000, 15.90000], to = [0.75000, 17.08000] }
    via PH_V = { at = [0.75000, 17.08000], size = 0.550, drill = 0.250 }
    track DRV_VH = { layer = F.Cu, width = 0.150, from = [0.25000, 15.90000], to = [0.25000, 16.45000] }
    via DRV_VH = { at = [0.25000, 16.45000], size = 0.550, drill = 0.250 }
    track DRV_WH = { layer = F.Cu, width = 0.150, from = [-0.25000, 15.90000], to = [-0.25000, 17.08000] }
    via DRV_WH = { at = [-0.25000, 17.08000], size = 0.550, drill = 0.250 }
    track PH_W = { layer = F.Cu, width = 0.150, from = [-0.75000, 15.90000], to = [-0.75000, 16.45000] }
    via PH_W = { at = [-0.75000, 16.45000], size = 0.550, drill = 0.250 }
    track DRV_WL = { layer = F.Cu, width = 0.150, from = [-1.25000, 15.90000], to = [-1.25000, 17.08000] }
    via DRV_WL = { at = [-1.25000, 17.08000], size = 0.550, drill = 0.250 }
    track KS_W_P = { layer = F.Cu, width = 0.150, from = [-1.75000, 15.90000], to = [-1.75000, 16.45000] }
    via KS_W_P = { at = [-1.75000, 16.45000], size = 0.550, drill = 0.250 }
    track KS_W_N = { layer = F.Cu, width = 0.150, from = [-2.25000, 15.90000], to = [-2.25000, 17.08000] }
    via KS_W_N = { at = [-2.25000, 17.08000], size = 0.550, drill = 0.250 }
    track SENSE_W = { layer = F.Cu, width = 0.150, from = [-2.90000, 15.25000], to = [-3.45000, 15.25000] }
    via SENSE_W = { at = [-3.45000, 15.25000], size = 0.550, drill = 0.250 }
    track SENSE_V = { layer = F.Cu, width = 0.150, from = [-2.90000, 14.75000], to = [-4.08000, 14.75000] }
    via SENSE_V = { at = [-4.08000, 14.75000], size = 0.550, drill = 0.250 }
    track SENSE_U = { layer = F.Cu, width = 0.150, from = [-2.90000, 14.25000], to = [-3.45000, 14.25000] }
    via SENSE_U = { at = [-3.45000, 14.25000], size = 0.550, drill = 0.250 }
    track V3V3 = { layer = F.Cu, width = 0.150, from = [-2.90000, 13.75000], to = [-4.08000, 13.75000] }
    via V3V3 = { at = [-4.08000, 13.75000], size = 0.550, drill = 0.250 }
    track GND = { layer = F.Cu, width = 0.150, from = [-2.90000, 13.25000], to = [-3.45000, 13.25000] }
    via GND = { at = [-3.45000, 13.25000], size = 0.550, drill = 0.250 }
    track nFAULT = { layer = F.Cu, width = 0.150, from = [-2.90000, 12.75000], to = [-4.08000, 12.75000] }
    via nFAULT = { at = [-4.08000, 12.75000], size = 0.550, drill = 0.250 }
    track SPI_MISO = { layer = F.Cu, width = 0.150, from = [-2.90000, 12.25000], to = [-3.45000, 12.25000] }
    via SPI_MISO = { at = [-3.45000, 12.25000], size = 0.550, drill = 0.250 }
    track SPI_MOSI = { layer = F.Cu, width = 0.150, from = [-2.90000, 11.75000], to = [-4.08000, 11.75000] }
    via SPI_MOSI = { at = [-4.08000, 11.75000], size = 0.550, drill = 0.250 }
    track SPI_CLK = { layer = F.Cu, width = 0.150, from = [-2.90000, 11.25000], to = [-3.45000, 11.25000] }
    via SPI_CLK = { at = [-3.45000, 11.25000], size = 0.550, drill = 0.250 }
    track DRV_nCS = { layer = F.Cu, width = 0.150, from = [-2.90000, 10.75000], to = [-4.08000, 10.75000] }
    via DRV_nCS = { at = [-4.08000, 10.75000], size = 0.550, drill = 0.250 }
    track DRV_ENABLE = { layer = F.Cu, width = 0.150, from = [-2.25000, 10.10000], to = [-2.25000, 9.55000] }
    via DRV_ENABLE = { at = [-2.25000, 9.55000], size = 0.550, drill = 0.250 }
    track PWM_UH = { layer = F.Cu, width = 0.150, from = [-1.75000, 10.10000], to = [-1.75000, 8.92000] }
    via PWM_UH = { at = [-1.75000, 8.92000], size = 0.550, drill = 0.250 }
    track PWM_UL = { layer = F.Cu, width = 0.150, from = [-1.25000, 10.10000], to = [-1.25000, 9.55000] }
    via PWM_UL = { at = [-1.25000, 9.55000], size = 0.550, drill = 0.250 }
    track PWM_VH = { layer = F.Cu, width = 0.150, from = [-0.75000, 10.10000], to = [-0.75000, 8.92000] }
    via PWM_VH = { at = [-0.75000, 8.92000], size = 0.550, drill = 0.250 }
    track PWM_VL = { layer = F.Cu, width = 0.150, from = [-0.25000, 10.10000], to = [-0.25000, 9.55000] }
    via PWM_VL = { at = [-0.25000, 9.55000], size = 0.550, drill = 0.250 }
    track PWM_WH = { layer = F.Cu, width = 0.150, from = [0.25000, 10.10000], to = [0.25000, 8.92000] }
    via PWM_WH = { at = [0.25000, 8.92000], size = 0.550, drill = 0.250 }
    track PWM_WL = { layer = F.Cu, width = 0.150, from = [0.75000, 10.10000], to = [0.75000, 9.55000] }
    via PWM_WL = { at = [0.75000, 9.55000], size = 0.550, drill = 0.250 }
    track DVDD = { layer = F.Cu, width = 0.150, from = [1.25000, 10.10000], to = [1.25000, 8.92000] }
    via DVDD = { at = [1.25000, 8.92000], size = 0.550, drill = 0.250 }
    track GND = { layer = F.Cu, width = 0.150, from = [1.75000, 10.10000], to = [1.75000, 9.55000] }
    via GND = { at = [1.75000, 9.55000], size = 0.550, drill = 0.250 }
    track VGLS = { layer = F.Cu, width = 0.150, from = [2.25000, 10.10000], to = [2.25000, 8.92000] }
    via VGLS = { at = [2.25000, 8.92000], size = 0.550, drill = 0.250 }
    via GND = { at = [-1.35000, 12.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [-1.35000, 13.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [-1.35000, 14.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [-0.45000, 12.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [-0.45000, 13.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [-0.45000, 14.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [0.45000, 12.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [0.45000, 13.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [0.45000, 14.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [1.35000, 12.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [1.35000, 13.00000], size = 0.550, drill = 0.250 }
    via GND = { at = [1.35000, 14.00000], size = 0.550, drill = 0.250 }
    track G_UH = { layer = F.Cu, width = 0.450, from = [-26.54000, 16.32500], to = [-26.54000, 20.00000] }
    track G_UH = { layer = B.Cu, width = 0.360, from = [-26.54000, 20.00000], to = [-26.54000, 21.38500] }
    track G_UH = { layer = B.Cu, width = 0.360, from = [-26.54000, 21.38500], to = [-24.82500, 23.10000] }
    track PH_U = { layer = B.Cu, width = 0.300, from = [-21.46000, 20.00000], to = [-21.46000, 21.38500] }
    track PH_U = { layer = B.Cu, width = 0.300, from = [-21.46000, 21.38500], to = [-23.17500, 23.10000] }
    track G_UL = { layer = F.Cu, width = 0.450, from = [-14.54000, 16.32500], to = [-14.54000, 20.00000] }
    track G_UL = { layer = B.Cu, width = 0.360, from = [-14.54000, 20.00000], to = [-14.54000, 21.38500] }
    track G_UL = { layer = B.Cu, width = 0.360, from = [-14.54000, 21.38500], to = [-12.82500, 23.10000] }
    track LS_U = { layer = B.Cu, width = 0.300, from = [-9.46000, 20.00000], to = [-9.46000, 21.38500] }
    track LS_U = { layer = B.Cu, width = 0.300, from = [-9.46000, 21.38500], to = [-11.17500, 23.10000] }
    track G_VH = { layer = F.Cu, width = 0.450, from = [9.46000, 16.32500], to = [9.46000, 20.00000] }
    track G_VH = { layer = B.Cu, width = 0.360, from = [9.46000, 20.00000], to = [9.46000, 21.38500] }
    track G_VH = { layer = B.Cu, width = 0.360, from = [9.46000, 21.38500], to = [11.17500, 23.10000] }
    track PH_V = { layer = B.Cu, width = 0.300, from = [14.54000, 20.00000], to = [14.54000, 21.38500] }
    track PH_V = { layer = B.Cu, width = 0.300, from = [14.54000, 21.38500], to = [12.82500, 23.10000] }
    track G_VL = { layer = F.Cu, width = 0.450, from = [21.46000, 16.32500], to = [21.46000, 20.00000] }
    track G_VL = { layer = B.Cu, width = 0.360, from = [21.46000, 20.00000], to = [21.46000, 21.38500] }
    track G_VL = { layer = B.Cu, width = 0.360, from = [21.46000, 21.38500], to = [23.17500, 23.10000] }
    track LS_V = { layer = B.Cu, width = 0.300, from = [26.54000, 20.00000], to = [26.54000, 21.38500] }
    track LS_V = { layer = B.Cu, width = 0.300, from = [26.54000, 21.38500], to = [24.82500, 23.10000] }
    track G_WH = { layer = F.Cu, width = 0.450, from = [-8.54000, -4.67500], to = [-8.54000, -1.00000] }
    track G_WH = { layer = B.Cu, width = 0.360, from = [-8.54000, -1.00000], to = [-8.54000, 0.38500] }
    track G_WH = { layer = B.Cu, width = 0.360, from = [-8.54000, 0.38500], to = [-6.82500, 2.10000] }
    track PH_W = { layer = B.Cu, width = 0.300, from = [-3.46000, -1.00000], to = [-3.46000, 0.38500] }
    track PH_W = { layer = B.Cu, width = 0.300, from = [-3.46000, 0.38500], to = [-5.17500, 2.10000] }
    track G_WL = { layer = F.Cu, width = 0.450, from = [3.46000, -4.67500], to = [3.46000, -1.00000] }
    track G_WL = { layer = B.Cu, width = 0.360, from = [3.46000, -1.00000], to = [3.46000, 0.38500] }
    track G_WL = { layer = B.Cu, width = 0.360, from = [3.46000, 0.38500], to = [5.17500, 2.10000] }
    track LS_W = { layer = B.Cu, width = 0.300, from = [8.54000, -1.00000], to = [8.54000, 0.38500] }
    track LS_W = { layer = B.Cu, width = 0.300, from = [8.54000, 0.38500], to = [6.82500, 2.10000] }
    pour GND_BRAKE = { name = brake_return, layers = [In4.Cu], outline = [[-66.13622, -13.50000], [-65.71958, -15.40085], [-65.24832, -17.28890], [-64.72283, -19.16259], [-64.14355, -21.02034], [-63.51096, -22.86063], [-62.82558, -24.68191], [-62.08798, -26.48268], [-61.29878, -28.26144], [-60.45864, -30.01672], [-59.56824, -31.74704], [-58.62834, -33.45098], [-57.63971, -35.12712], [-56.60317, -36.77406], [-55.51959, -38.39043], [-54.38986, -39.97490], [-53.21493, -41.52615], [-51.99577, -43.04288], [-50.73340, -44.52384], [-49.42886, -45.96779], [-48.08324, -47.37354], [-46.69765, -48.73992], [-45.27325, -50.06578], [-43.81123, -51.35004], [-42.31279, -52.59161], [-40.77919, -53.78948], [-39.21169, -54.94264], [-37.61160, -56.05013], [-35.98026, -57.11104], [-34.31901, -58.12449], [-32.62923, -59.08962], [-30.91234, -60.00565], [-29.16975, -60.87180], [-27.40292, -61.68736], [-25.61331, -62.45165], [-23.80242, -63.16403], [-21.97175, -63.82392], [-20.12281, -64.43076], [-18.25715, -64.98405], [-16.37631, -65.48333], [-14.48186, -65.92819], [-12.57538, -66.31825], [-10.65845, -66.65319], [-8.73265, -66.93273], [-6.79960, -67.15665], [-4.86090, -67.32475], [-2.91816, -67.43689], [-0.97299, -67.49299], [0.97299, -67.49299], [2.91816, -67.43689], [4.86090, -67.32475], [6.79960, -67.15665], [8.73265, -66.93273], [10.65845, -66.65319], [12.57538, -66.31825], [14.48186, -65.92819], [16.37631, -65.48333], [18.25715, -64.98405], [20.12281, -64.43076], [21.97175, -63.82392], [23.80242, -63.16403], [25.61331, -62.45165], [27.40292, -61.68736], [29.16975, -60.87180], [30.91234, -60.00565], [32.62923, -59.08962], [34.31901, -58.12449], [35.98026, -57.11104], [37.61160, -56.05013], [39.21169, -54.94264], [40.77919, -53.78948], [42.31279, -52.59161], [43.81123, -51.35004], [45.27325, -50.06578], [46.69765, -48.73992], [48.08324, -47.37354], [49.42886, -45.96779], [50.73340, -44.52384], [51.99577, -43.04288], [53.21493, -41.52615], [54.38986, -39.97490], [55.51959, -38.39043], [56.60317, -36.77406], [57.63971, -35.12712], [58.62834, -33.45098], [59.56824, -31.74704], [60.45864, -30.01672], [61.29878, -28.26144], [62.08798, -26.48268], [62.82558, -24.68191], [63.51096, -22.86063], [64.14355, -21.02034], [64.72283, -19.16259], [65.24832, -17.28890], [65.71958, -15.40085], [66.13622, -13.50000]], priority = 1, connect = solid }
    track BR_FUSED24 = { layer = B.Cu, width = 1.800, from = [-39.00000, -21.00000], to = [-37.00000, -17.00000] }
    track BR_FUSED24 = { layer = B.Cu, width = 1.800, from = [-37.00000, -17.00000], to = [-28.00000, -17.00000] }
    track BR_FUSED24 = { layer = B.Cu, width = 1.800, from = [-28.00000, -17.00000], to = [-26.00000, -19.00000] }
    track BR_SUP24 = { layer = F.Cu, width = 1.800, from = [-22.04000, -19.00000], to = [-19.04000, -16.00000] }
    track BR_SUP24 = { layer = F.Cu, width = 1.800, from = [-19.04000, -16.00000], to = [-15.85000, -16.00000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [-22.04000, -19.00000], to = [-19.00000, -14.00000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [-19.00000, -14.00000], to = [-6.25000, -15.50000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [-6.25000, -15.50000], to = [4.50000, -14.75000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [4.50000, -14.75000], to = [7.00000, -12.50000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [7.00000, -12.50000], to = [10.25000, -12.50000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [10.25000, -12.50000], to = [10.75000, -13.00000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [10.75000, -13.00000], to = [30.00000, -14.00000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [30.00000, -14.00000], to = [32.96000, -17.00000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [32.96000, -17.00000], to = [36.00000, -20.00000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [36.00000, -20.00000], to = [36.00000, -31.00000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [36.00000, -31.00000], to = [33.54000, -33.50000] }
    track BR_SUP24 = { layer = B.Cu, width = 1.800, from = [33.54000, -33.50000], to = [33.54000, -36.00000] }
    track BR_COIL_P = { layer = F.Cu, width = 1.800, from = [-10.15000, -16.00000], to = [-1.00000, -16.00000] }
    track BR_COIL_P = { layer = F.Cu, width = 1.800, from = [-1.00000, -16.00000], to = [2.00000, -16.00000] }
    track BR_COIL_P = { layer = F.Cu, width = 1.800, from = [2.00000, -16.00000], to = [2.00000, -19.00000] }
    track BR_SW = { layer = B.Cu, width = 1.800, from = [5.96000, -19.00000], to = [7.00000, -18.00000] }
    track BR_SW = { layer = B.Cu, width = 1.800, from = [7.00000, -18.00000], to = [12.50000, -18.00000] }
    track BR_SW = { layer = B.Cu, width = 1.800, from = [12.50000, -18.00000], to = [15.00000, -18.00000] }
    track BR_SW = { layer = B.Cu, width = 1.800, from = [15.00000, -18.00000], to = [15.00000, -21.00000] }
    track BR_SW = { layer = B.Cu, width = 1.800, from = [15.00000, -21.00000], to = [15.00000, -24.00000] }
    track BR_SW = { layer = B.Cu, width = 1.800, from = [15.00000, -24.00000], to = [18.00000, -26.00000] }
    track BR_SW = { layer = B.Cu, width = 1.800, from = [18.00000, -26.00000], to = [24.38000, -26.00000] }
    track BR_SW = { layer = B.Cu, width = 1.800, from = [24.38000, -26.00000], to = [26.38000, -28.00000] }
    track BR_DUMP = { layer = In3.Cu, width = 1.800, from = [29.00000, -17.00000], to = [29.00000, -20.00000] }
    track BR_DUMP = { layer = In3.Cu, width = 1.800, from = [29.00000, -20.00000], to = [35.00000, -26.00000] }
    track BR_DUMP = { layer = In3.Cu, width = 1.800, from = [35.00000, -26.00000], to = [39.62000, -26.00000] }
    track BR_DUMP = { layer = In3.Cu, width = 1.800, from = [39.62000, -26.00000], to = [41.62000, -28.00000] }
    track BR_DUMP = { layer = In3.Cu, width = 1.800, from = [41.62000, -28.00000], to = [38.00000, -30.50000] }
    track BR_DUMP = { layer = In3.Cu, width = 1.800, from = [38.00000, -30.50000], to = [32.00000, -30.50000] }
    track BR_DUMP = { layer = In3.Cu, width = 1.800, from = [32.00000, -30.50000], to = [31.00000, -32.00000] }
    track BR_DUMP = { layer = In3.Cu, width = 1.800, from = [31.00000, -32.00000], to = [31.00000, -36.00000] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-14.05, -23], to = [-13.15, -22.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-14.05, -28], to = [-13.15, -27.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-26.05, -26], to = [-25.15, -25.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-21.05, -27], to = [-20.15, -26.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-18.05, -39], to = [-17.15, -38.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-13.05, -38], to = [-12.15, -37.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [13.95, -40], to = [14.85, -39.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-0.05, -27], to = [0.85, -26.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [22.95, -40], to = [23.85, -39.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-34.05, -48], to = [-33.15, -47.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-39.05, -32], to = [-38.15, -31.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [30.45, -43], to = [31.6, -43] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [4.95, -26], to = [5.85, -25.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-23.05, -57], to = [-22.15, -56.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-13.05, -20], to = [-12.15, -19.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-20, -43.95], to = [-20.7, -43.2] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-3.05, -35], to = [-2.15, -34.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-41.05, -27], to = [-40.15, -26.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-43.05, -35], to = [-42.15, -34.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-40.05, -44], to = [-39.15, -43.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-17.05, -47], to = [-16.15, -46.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-8.05, -38], to = [-7.15, -37.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-39.05, -48], to = [-38.15, -47.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [11.95, -29], to = [12.85, -28.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [13.95, -43], to = [14.85, -42.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [24.95, -23], to = [25.85, -22.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-13.05, -44], to = [-12.15, -43.05] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-5.35, -25.635], to = [-4.95, -24.835] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-5.35, -24.365], to = [-4.45, -25.215] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-10.65, -25.635], to = [-11.9, -25.085] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-15.25, -32], to = [-16.2, -32] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-33.25, -27], to = [-34.2, -27] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-36.25, -32], to = [-37.2, -32] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-20, -35.95], to = [-20.7, -35.2] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-4.25, -31], to = [-5.2, -31] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [38.875, -39.27], to = [38.075, -38.42] }
    track GND_BRAKE = { layer = F.Cu, width = 0.25, from = [-37.25, -44.95], to = [-37.25, -45.7] }
    track BR_V3V3 = { layer = In3.Cu, width = 0.23, from = [-23.19, -31.38], to = [-23.19, -33.92] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [22.81, -33.27], to = [21.05, -35.03] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [21.05, -35.03], to = [21.05, -40] }
    track BR_ARM_BTN = { layer = F.Cu, width = 0.23, from = [-37.25, -44], to = [-38.46, -44] }
    track BR_ARM_BTN = { layer = F.Cu, width = 0.23, from = [-38.46, -44], to = [-38.46, -40] }
    track BR_SUP24 = { layer = F.Cu, width = 0.23, from = [-15.85, -16], to = [-15.85, -19.1] }
    track BR_SUP24 = { layer = F.Cu, width = 0.23, from = [-15.85, -19.1], to = [-14.95, -20] }
    track BR_REQUEST = { layer = F.Cu, width = 0.23, from = [-18.95, -47], to = [-18.95, -43.1] }
    track BR_REQUEST = { layer = F.Cu, width = 0.23, from = [-18.95, -43.1], to = [-20, -42.05] }
    track BR_PULL = { layer = F.Cu, width = 0.23, from = [-9.95, -38], to = [-9.95, -35] }
    track BR_E = { layer = F.Cu, width = 0.23, from = [-10.95, -57], to = [-10.95, -54.35] }
    track BR_E = { layer = F.Cu, width = 0.23, from = [-10.95, -54.35], to = [-12.3, -53] }
    track BR_R = { layer = F.Cu, width = 0.23, from = [-0.95, -53], to = [-0.95, -47.1] }
    track BR_R = { layer = F.Cu, width = 0.23, from = [-0.95, -47.1], to = [-3.05, -45] }
    track BR_ARMED = { layer = In3.Cu, width = 0.23, from = [1.19, -33.38], to = [-7.22, -41.79] }
    track BR_ARMED = { layer = In3.Cu, width = 0.23, from = [-7.22, -41.79], to = [-7.22, -53] }
    track BR_STOP_SRC = { layer = F.Cu, width = 0.23, from = [-45.05, -38], to = [-41, -38] }
    track BR_STOP_SRC = { layer = F.Cu, width = 0.23, from = [-41, -38], to = [-39, -36] }
    track BR_CLR_N = { layer = In3.Cu, width = 0.23, from = [-30.81, -31.38], to = [-31.84, -31.38] }
    track BR_CLR_N = { layer = In3.Cu, width = 0.23, from = [-31.84, -31.38], to = [-36.46, -36] }
    track BR_Q1_GATE = { layer = F.Cu, width = 0.23, from = [23.05, -23], to = [14.46, -23] }
    track BR_Q1_GATE = { layer = F.Cu, width = 0.23, from = [14.46, -23], to = [12.46, -21] }
    track BR_Q2_GATE = { layer = F.Cu, width = 0.23, from = [33.05, -23], to = [33.05, -31.41] }
    track BR_Q2_GATE = { layer = F.Cu, width = 0.23, from = [33.05, -31.41], to = [28.46, -36] }
    track BR_NREQ = { layer = F.Cu, width = 0.23, from = [-14.95, -41], to = [-16, -41] }
    track BR_NREQ = { layer = F.Cu, width = 0.23, from = [-16, -41], to = [-18, -43] }
    track BR_REF = { layer = F.Cu, width = 0.23, from = [-12.75, -32], to = [-9.95, -32] }
    track BR_THR = { layer = F.Cu, width = 0.23, from = [-8.05, -35], to = [-8.05, -32] }
    track BR_CHOP = { layer = F.Cu, width = 0.23, from = [-4.25, -30.05], to = [-3.2, -29] }
    track BR_CHOP = { layer = F.Cu, width = 0.23, from = [-3.2, -29], to = [3.05, -29] }
    track BR_UV24 = { layer = F.Cu, width = 0.23, from = [-33.25, -27.95], to = [-35.1, -27.95] }
    track BR_UV24 = { layer = F.Cu, width = 0.23, from = [-35.1, -27.95], to = [-36.05, -27] }
    track BR_UV12 = { layer = F.Cu, width = 0.23, from = [-44.95, -35], to = [-44.95, -30.9] }
    track BR_UV12 = { layer = F.Cu, width = 0.23, from = [-44.95, -30.9], to = [-44.05, -30] }
    track BR_RUN = { layer = F.Cu, width = 0.23, from = [15.19, -30.73], to = [11.78, -30.73] }
    track BR_RUN = { layer = F.Cu, width = 0.23, from = [11.78, -30.73], to = [10.05, -29] }
    track BR_PERMIT = { layer = In3.Cu, width = 0.23, from = [1.19, -41], to = [1.19, -38.46] }
    track BR_PVDR = { layer = F.Cu, width = 0.23, from = [22.81, -35.81], to = [28.05, -30.57] }
    track BR_PVDR = { layer = F.Cu, width = 0.23, from = [28.05, -30.57], to = [28.05, -23] }
    track BR_CS = { layer = F.Cu, width = 0.23, from = [-10.65, -23.095], to = [-10.65, -21.7] }
    track BR_CS = { layer = F.Cu, width = 0.23, from = [-10.65, -21.7], to = [-8.95, -20] }
    track BR_TRIP = { layer = F.Cu, width = 0.23, from = [-15.25, -32.95], to = [-18.05, -32.95] }
    track BR_TRIP = { layer = F.Cu, width = 0.23, from = [-18.05, -32.95], to = [-18.05, -31] }
    track BR_REF24 = { layer = F.Cu, width = 0.23, from = [-30.75, -27], to = [-30.75, -27.95] }
    track BR_REF12 = { layer = F.Cu, width = 0.23, from = [-33.75, -32], to = [-33.75, -32.95] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-30.75, -26.05], to = [-28, -26.05] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-28, -26.05], to = [-27.95, -26] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [27.55, -43], to = [24.05, -43] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [24.05, -43], to = [21.05, -40] }
    track BR_ARM_BTN = { layer = F.Cu, width = 0.23, from = [-38.46, -44], to = [-38.46, -45.51] }
    track BR_ARM_BTN = { layer = F.Cu, width = 0.23, from = [-38.46, -45.51], to = [-40.95, -48] }
    track BR_SUP24 = { layer = F.Cu, width = 0.23, from = [34.95, -23], to = [34.95, -18.99] }
    track BR_SUP24 = { layer = F.Cu, width = 0.23, from = [34.95, -18.99], to = [32.96, -17] }
    track BR_REQUEST = { layer = F.Cu, width = 0.23, from = [-18.95, -47], to = [-18.95, -52.03] }
    track BR_REQUEST = { layer = F.Cu, width = 0.23, from = [-18.95, -52.03], to = [-19.92, -53] }
    track BR_R = { layer = F.Cu, width = 0.23, from = [-0.95, -47.1], to = [-9.76, -47.1] }
    track BR_R = { layer = F.Cu, width = 0.23, from = [-9.76, -47.1], to = [-9.76, -53] }
    track BR_Q1_GATE = { layer = F.Cu, width = 0.23, from = [-2.05, -20], to = [-1.05, -21] }
    track BR_Q1_GATE = { layer = F.Cu, width = 0.23, from = [-1.05, -21], to = [12.46, -21] }
    track BR_Q2_GATE = { layer = F.Cu, width = 0.23, from = [33.05, -31.41], to = [45.125, -31.41] }
    track BR_Q2_GATE = { layer = F.Cu, width = 0.23, from = [45.125, -31.41], to = [45.125, -36.73] }
    track BR_THR = { layer = F.Cu, width = 0.23, from = [-4.95, -35], to = [-8.05, -35] }
    track BR_CHOP = { layer = F.Cu, width = 0.23, from = [1.19, -43.54], to = [3.05, -41.68] }
    track BR_CHOP = { layer = F.Cu, width = 0.23, from = [3.05, -41.68], to = [3.05, -29] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-13.05, -41], to = [-13.05, -39.9] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-13.05, -39.9], to = [-14.95, -38] }
    track BR_AUX12 = { layer = In4.Cu, width = 0.23, from = [22.81, -33.27], to = [38.73, -33.27] }
    track BR_AUX12 = { layer = In4.Cu, width = 0.23, from = [38.73, -33.27], to = [39, -33] }
    track BR_SUP24 = { layer = F.Cu, width = 0.23, from = [45.125, -39.27], to = [41.855, -36] }
    track BR_SUP24 = { layer = F.Cu, width = 0.23, from = [41.855, -36], to = [33.54, -36] }
    track BR_REQUEST = { layer = In4.Cu, width = 0.23, from = [1.19, -35.92], to = [-2.84, -35.92] }
    track BR_REQUEST = { layer = In4.Cu, width = 0.23, from = [-2.84, -35.92], to = [-19.92, -53] }
    track BR_THR = { layer = F.Cu, width = 0.23, from = [-4.25, -31.95], to = [-4.25, -34.3] }
    track BR_THR = { layer = F.Cu, width = 0.23, from = [-4.25, -34.3], to = [-4.95, -35] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-25, -53], to = [-25, -56.95] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-25, -56.95], to = [-24.95, -57] }
    track BR_SUP24 = { layer = F.Cu, width = 0.23, from = [-19.04, -16], to = [-26.95, -16] }
    track BR_SUP24 = { layer = F.Cu, width = 0.23, from = [-26.95, -16], to = [-37.95, -27] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-23.19, -41.54], to = [-22.49, -41.54] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-22.49, -41.54], to = [-19.95, -39] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-18, -35], to = [-17.95, -35] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-17.95, -35], to = [-14.95, -38] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-23.19, -31.38], to = [-23.19, -27.24] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-23.19, -27.24], to = [-22.95, -27] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-12.75, -31.05], to = [-12.9, -31.05] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-12.9, -31.05], to = [-15.95, -28] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-18, -35], to = [-18, -37.05] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-18, -37.05], to = [-19.95, -39] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-23.19, -27.24], to = [-26.71, -27.24] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-26.71, -27.24], to = [-27.95, -26] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-15.95, -28], to = [-15.95, -23] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-9.95, -45], to = [-9.95, -44.1] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-9.95, -44.1], to = [-13.05, -41] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-34.75, -43.05], to = [-35.95, -44.25] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-35.95, -44.25], to = [-35.95, -48] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-10.65, -24.365], to = [-14.585, -24.365] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-14.585, -24.365], to = [-15.95, -23] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-34.75, -43.05], to = [-34.75, -42.94] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-34.75, -42.94], to = [-30.81, -39] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-1.95, -27], to = [-1.95, -28] }
    track BR_V3V3 = { layer = B.Cu, width = 0.23, from = [-1.95, -28], to = [-1.95, -30] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-1.95, -30], to = [-1.75, -30.05] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-9.95, -45], to = [-9.95, -44] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-9.95, -44], to = [-9.45, -43.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-9.45, -43.5], to = [-6.45, -43.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-6.45, -43.5], to = [-4.95, -45] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-18, -35], to = [-18, -36] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-18, -36], to = [-19, -37] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-19, -37], to = [-21, -37] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-21, -37], to = [-21.5, -36.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-21.5, -36.5], to = [-21.5, -36] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-21.5, -36], to = [-23, -34.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-23, -34.5], to = [-23.19, -33.92] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-15.25, -31.05], to = [-15.75, -31.05] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-15.75, -31.05], to = [-17.25, -29.55] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-17.25, -29.55], to = [-20.75, -29.55] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-20.75, -29.55], to = [-21.25, -30.05] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-21.25, -30.05], to = [-21.25, -33.05] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-21.25, -33.05], to = [-20.25, -34.05] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-20.25, -34.05], to = [-20, -34.05] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-30.75, -26.05], to = [-29.75, -26.05] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-29.75, -26.05], to = [-29.25, -26.55] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-29.25, -26.55], to = [-29.25, -28.55] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-29.25, -28.55], to = [-30.25, -29.55] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-30.25, -29.55], to = [-31.75, -29.55] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-31.75, -29.55], to = [-33.25, -31.05] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-33.25, -31.05], to = [-33.75, -31.05] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-41, -40], to = [-41.5, -39.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-41.5, -39.5], to = [-46, -39.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-46, -39.5], to = [-47, -38.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-47, -38.5], to = [-46.95, -38] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-17.95, -35], to = [-16.95, -36] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-16.95, -36], to = [-16.45, -36] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-16.45, -36], to = [-13.95, -33.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-13.95, -33.5], to = [-13.95, -31.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-13.95, -31.5], to = [-13.45, -31] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-13.45, -31], to = [-12.95, -31] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-12.95, -31], to = [-12.9, -31.05] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-41, -40], to = [-39.5, -38.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-39.5, -38.5], to = [-37.5, -38.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-37.5, -38.5], to = [-36, -40] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-36, -40], to = [-36, -44.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-36, -44.5], to = [-35.95, -44.25] }
    track BR_UV24 = { layer = F.Cu, width = 0.23, from = [-36.05, -27], to = [-36.05, -27.5] }
    track BR_UV24 = { layer = F.Cu, width = 0.23, from = [-36.05, -27.5], to = [-37.05, -28.5] }
    track BR_UV24 = { layer = F.Cu, width = 0.23, from = [-37.05, -28.5], to = [-42.05, -28.5] }
    track BR_UV24 = { layer = F.Cu, width = 0.23, from = [-42.05, -28.5], to = [-43.05, -27.5] }
    track BR_UV24 = { layer = F.Cu, width = 0.23, from = [-43.05, -27.5], to = [-42.95, -27] }
    track BR_REF = { layer = F.Cu, width = 0.23, from = [-19.95, -31], to = [-19.45, -31] }
    track BR_REF = { layer = B.Cu, width = 0.23, from = [-19.45, -31], to = [-13.95, -31] }
    track BR_REF = { layer = B.Cu, width = 0.23, from = [-13.95, -31], to = [-12.95, -32] }
    track BR_REF = { layer = F.Cu, width = 0.23, from = [-12.95, -32], to = [-12.75, -32] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [12.05, -40], to = [11.55, -39.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [11.55, -39.5], to = [11.55, -36.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [11.55, -36.5], to = [9.05, -34] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [9.05, -34], to = [8.81, -33.38] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [12.05, -43], to = [12.05, -43.5] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [12.05, -43.5], to = [13.05, -44.5] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [13.05, -44.5], to = [14.55, -44.5] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [14.55, -44.5], to = [16.05, -43] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [16.05, -43], to = [16.05, -37] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [16.05, -37], to = [15.55, -36.5] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [15.55, -36.5], to = [15.19, -35.81] }
    track BR_RSW = { layer = F.Cu, width = 0.23, from = [-5.92, -49], to = [-2.42, -52.5] }
    track BR_RSW = { layer = F.Cu, width = 0.23, from = [-2.42, -52.5], to = [-2.42, -54] }
    track BR_RSW = { layer = F.Cu, width = 0.23, from = [-2.42, -54], to = [-1.92, -54.5] }
    track BR_RSW = { layer = F.Cu, width = 0.23, from = [-1.92, -54.5], to = [0.08, -54.5] }
    track BR_RSW = { layer = F.Cu, width = 0.23, from = [0.08, -54.5], to = [1.08, -53.5] }
    track BR_RSW = { layer = F.Cu, width = 0.23, from = [1.08, -53.5], to = [0.95, -53] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-30.81, -39], to = [-30.31, -39.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-30.31, -39.5], to = [-25.31, -39.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-25.31, -39.5], to = [-23.81, -41] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-23.81, -41], to = [-23.19, -41.54] }
    track BR_ESW = { layer = B.Cu, width = 0.23, from = [-11, -49], to = [-8.5, -51.5] }
    track BR_ESW = { layer = B.Cu, width = 0.23, from = [-8.5, -51.5], to = [-4, -51.5] }
    track BR_ESW = { layer = B.Cu, width = 0.23, from = [-4, -51.5], to = [-3, -52.5] }
    track BR_ESW = { layer = B.Cu, width = 0.23, from = [-3, -52.5], to = [-3, -53.5] }
    track BR_ESW = { layer = B.Cu, width = 0.23, from = [-3, -53.5], to = [-3.5, -54] }
    track BR_ESW = { layer = F.Cu, width = 0.23, from = [-3.5, -54], to = [-6.5, -57] }
    track BR_ESW = { layer = F.Cu, width = 0.23, from = [-6.5, -57], to = [-9.05, -57] }
    track BR_UV12 = { layer = F.Cu, width = 0.23, from = [-44.05, -30], to = [-35.55, -30] }
    track BR_UV12 = { layer = F.Cu, width = 0.23, from = [-35.55, -30], to = [-35.05, -30.5] }
    track BR_UV12 = { layer = F.Cu, width = 0.23, from = [-35.05, -30.5], to = [-35.05, -32.5] }
    track BR_UV12 = { layer = F.Cu, width = 0.23, from = [-35.05, -32.5], to = [-35.55, -33] }
    track BR_UV12 = { layer = F.Cu, width = 0.23, from = [-35.55, -33], to = [-36.05, -33] }
    track BR_UV12 = { layer = F.Cu, width = 0.23, from = [-36.05, -33], to = [-36.25, -32.95] }
    track BR_ARM_BTN = { layer = F.Cu, width = 0.23, from = [-40.95, -32], to = [-40.95, -36.5] }
    track BR_ARM_BTN = { layer = B.Cu, width = 0.23, from = [-40.95, -36.5], to = [-40.95, -37.5] }
    track BR_ARM_BTN = { layer = B.Cu, width = 0.23, from = [-40.95, -37.5], to = [-38.95, -39.5] }
    track BR_ARM_BTN = { layer = B.Cu, width = 0.23, from = [-38.95, -39.5], to = [-38.46, -40] }
    track BR_E = { layer = B.Cu, width = 0.23, from = [-12.3, -53], to = [-12.8, -52.5] }
    track BR_E = { layer = B.Cu, width = 0.23, from = [-12.8, -52.5], to = [-12.8, -48] }
    track BR_E = { layer = B.Cu, width = 0.23, from = [-12.8, -48], to = [-10.3, -45.5] }
    track BR_E = { layer = B.Cu, width = 0.23, from = [-10.3, -45.5], to = [-8.8, -45.5] }
    track BR_E = { layer = F.Cu, width = 0.23, from = [-8.8, -45.5], to = [-8.3, -45] }
    track BR_E = { layer = F.Cu, width = 0.23, from = [-8.3, -45], to = [-8.05, -45] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-1.95, -27], to = [-1.95, -28] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-1.95, -28], to = [-6.45, -28] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-6.45, -28], to = [-9.95, -24.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-9.95, -24.5], to = [-10.65, -24.365] }
    track BR_CLK = { layer = B.Cu, width = 0.23, from = [-30.81, -36.46], to = [-32.31, -37.96] }
    track BR_CLK = { layer = B.Cu, width = 0.23, from = [-32.31, -37.96], to = [-32.31, -42.46] }
    track BR_CLK = { layer = F.Cu, width = 0.23, from = [-32.31, -42.46], to = [-34.81, -44.96] }
    track BR_CLK = { layer = F.Cu, width = 0.23, from = [-34.81, -44.96], to = [-34.75, -44.95] }
    track BR_THR = { layer = F.Cu, width = 0.23, from = [4.95, -29], to = [4.45, -29.5] }
    track BR_THR = { layer = B.Cu, width = 0.23, from = [4.45, -29.5], to = [2.95, -31] }
    track BR_THR = { layer = B.Cu, width = 0.23, from = [2.95, -31], to = [1.95, -31] }
    track BR_THR = { layer = F.Cu, width = 0.23, from = [1.95, -31], to = [-2.55, -31] }
    track BR_THR = { layer = F.Cu, width = 0.23, from = [-2.55, -31], to = [-3.55, -32] }
    track BR_THR = { layer = F.Cu, width = 0.23, from = [-3.55, -32], to = [-4.05, -32] }
    track BR_THR = { layer = F.Cu, width = 0.23, from = [-4.05, -32], to = [-4.25, -31.95] }
    track BR_CLR_N = { layer = B.Cu, width = 0.23, from = [-36.46, -36], to = [-36.96, -36.5] }
    track BR_CLR_N = { layer = B.Cu, width = 0.23, from = [-36.96, -36.5], to = [-36.96, -41] }
    track BR_CLR_N = { layer = B.Cu, width = 0.23, from = [-36.96, -41], to = [-37.46, -41.5] }
    track BR_CLR_N = { layer = B.Cu, width = 0.23, from = [-37.46, -41.5], to = [-39.96, -41.5] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-39.96, -41.5], to = [-41.96, -43.5] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-41.96, -43.5], to = [-41.95, -44] }
    track BR_CS = { layer = B.Cu, width = 0.23, from = [-10.65, -23.095], to = [-10.65, -31.095] }
    track BR_CS = { layer = B.Cu, width = 0.23, from = [-10.65, -31.095], to = [-12.65, -33.095] }
    track BR_CS = { layer = F.Cu, width = 0.23, from = [-12.65, -33.095], to = [-12.75, -32.95] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [12.05, -43], to = [11.55, -43.5] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [11.55, -43.5], to = [11.55, -48] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [11.55, -48], to = [9.05, -50.5] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [9.05, -50.5], to = [8.55, -50.5] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [8.55, -50.5], to = [3.05, -45] }
    track BR_PERMIT = { layer = F.Cu, width = 0.23, from = [3.05, -45], to = [3.05, -43] }
    track BR_PERMIT = { layer = B.Cu, width = 0.23, from = [3.05, -43], to = [1.55, -41.5] }
    track BR_PERMIT = { layer = B.Cu, width = 0.23, from = [1.55, -41.5], to = [1.19, -41] }
    track BR_CS = { layer = B.Cu, width = 0.23, from = [-12.75, -32.95], to = [-3.25, -32.95] }
    track BR_CS = { layer = F.Cu, width = 0.23, from = [-3.25, -32.95], to = [-2.25, -31.95] }
    track BR_CS = { layer = F.Cu, width = 0.23, from = [-2.25, -31.95], to = [-1.75, -31.95] }
    track BR_TRIP = { layer = F.Cu, width = 0.23, from = [-14.95, -44], to = [-15.45, -43.5] }
    track BR_TRIP = { layer = F.Cu, width = 0.23, from = [-15.45, -43.5], to = [-15.45, -42.5] }
    track BR_TRIP = { layer = B.Cu, width = 0.23, from = [-15.45, -42.5], to = [-15.45, -33.5] }
    track BR_TRIP = { layer = F.Cu, width = 0.23, from = [-15.45, -33.5], to = [-15.45, -33] }
    track BR_TRIP = { layer = F.Cu, width = 0.23, from = [-15.45, -33], to = [-15.25, -32.95] }
    track BR_V3V3 = { layer = B.Cu, width = 0.23, from = [8.81, -33.38], to = [8.31, -32.88] }
    track BR_V3V3 = { layer = B.Cu, width = 0.23, from = [8.31, -32.88], to = [8.31, -31.88] }
    track BR_V3V3 = { layer = B.Cu, width = 0.23, from = [8.31, -31.88], to = [4.81, -28.38] }
    track BR_V3V3 = { layer = B.Cu, width = 0.23, from = [4.81, -28.38], to = [-0.69, -28.38] }
    track BR_V3V3 = { layer = B.Cu, width = 0.23, from = [-0.69, -28.38], to = [-2.19, -29.88] }
    track BR_V3V3 = { layer = B.Cu, width = 0.23, from = [-2.19, -29.88], to = [-1.75, -30.05] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-20, -34.05], to = [-20.5, -34.05] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-20.5, -34.05], to = [-21.5, -33.05] }
    track BR_CLR_N = { layer = F.Cu, width = 0.23, from = [-21.5, -33.05], to = [-21.5, -31.05] }
    track BR_CLR_N = { layer = B.Cu, width = 0.23, from = [-21.5, -31.05], to = [-23, -29.55] }
    track BR_CLR_N = { layer = B.Cu, width = 0.23, from = [-23, -29.55], to = [-28.5, -29.55] }
    track BR_CLR_N = { layer = B.Cu, width = 0.23, from = [-28.5, -29.55], to = [-30, -31.05] }
    track BR_CLR_N = { layer = B.Cu, width = 0.23, from = [-30, -31.05], to = [-30.81, -31.38] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-25, -53], to = [-25, -43.5] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-25, -43.5], to = [-23.5, -42] }
    track BR_V3V3 = { layer = F.Cu, width = 0.23, from = [-23.5, -42], to = [-23.19, -41.54] }
    track BR_ADC = { layer = F.Cu, width = 0.23, from = [3.05, -26], to = [-0.95, -22] }
    track BR_ADC = { layer = F.Cu, width = 0.23, from = [-0.95, -22], to = [-2.95, -22] }
    track BR_ADC = { layer = B.Cu, width = 0.23, from = [-2.95, -22], to = [-4.45, -20.5] }
    track BR_ADC = { layer = B.Cu, width = 0.23, from = [-4.45, -20.5], to = [-6.45, -20.5] }
    track BR_ADC = { layer = F.Cu, width = 0.23, from = [-6.45, -20.5], to = [-6.95, -20] }
    track BR_ADC = { layer = F.Cu, width = 0.23, from = [-6.95, -20], to = [-7.05, -20] }
    track BR_NREQ = { layer = F.Cu, width = 0.23, from = [-18, -43], to = [-18, -43.5] }
    track BR_NREQ = { layer = B.Cu, width = 0.23, from = [-18, -43.5], to = [-23, -48.5] }
    track BR_NREQ = { layer = B.Cu, width = 0.23, from = [-23, -48.5], to = [-23.5, -48.5] }
    track BR_NREQ = { layer = B.Cu, width = 0.23, from = [-23.5, -48.5], to = [-29, -43] }
    track BR_NREQ = { layer = B.Cu, width = 0.23, from = [-29, -43], to = [-29, -36] }
    track BR_NREQ = { layer = B.Cu, width = 0.23, from = [-29, -36], to = [-30.5, -34.5] }
    track BR_NREQ = { layer = B.Cu, width = 0.23, from = [-30.5, -34.5], to = [-30.81, -33.92] }
    track BR_PVLED = { layer = F.Cu, width = 0.23, from = [29.95, -23], to = [29.45, -23.5] }
    track BR_PVLED = { layer = F.Cu, width = 0.23, from = [29.45, -23.5], to = [29.45, -31.5] }
    track BR_PVLED = { layer = F.Cu, width = 0.23, from = [29.45, -31.5], to = [26.45, -34.5] }
    track BR_PVLED = { layer = F.Cu, width = 0.23, from = [26.45, -34.5], to = [26.45, -37.5] }
    track BR_PVLED = { layer = F.Cu, width = 0.23, from = [26.45, -37.5], to = [26.95, -38] }
    track BR_PVLED = { layer = F.Cu, width = 0.23, from = [26.95, -38], to = [36.95, -38] }
    track BR_PVLED = { layer = F.Cu, width = 0.23, from = [36.95, -38], to = [37.95, -37] }
    track BR_PVLED = { layer = F.Cu, width = 0.23, from = [37.95, -37], to = [38.45, -37] }
    track BR_PVLED = { layer = F.Cu, width = 0.23, from = [38.45, -37], to = [38.875, -36.73] }
    track BR_PULL = { layer = B.Cu, width = 0.23, from = [-17.38, -53], to = [-16.88, -52.5] }
    track BR_PULL = { layer = B.Cu, width = 0.23, from = [-16.88, -52.5], to = [-16.88, -49.5] }
    track BR_PULL = { layer = B.Cu, width = 0.23, from = [-16.88, -49.5], to = [-10.38, -43] }
    track BR_PULL = { layer = B.Cu, width = 0.23, from = [-10.38, -43], to = [-10.38, -42.5] }
    track BR_PULL = { layer = F.Cu, width = 0.23, from = [-10.38, -42.5], to = [-10.38, -38.5] }
    track BR_PULL = { layer = F.Cu, width = 0.23, from = [-10.38, -38.5], to = [-9.95, -38] }
    track BR_RUN = { layer = B.Cu, width = 0.23, from = [1.19, -46.08], to = [1.69, -46.08] }
    track BR_RUN = { layer = B.Cu, width = 0.23, from = [1.69, -46.08], to = [4.19, -43.58] }
    track BR_RUN = { layer = F.Cu, width = 0.23, from = [4.19, -43.58], to = [4.19, -35.58] }
    track BR_RUN = { layer = F.Cu, width = 0.23, from = [4.19, -35.58], to = [9.19, -30.58] }
    track BR_RUN = { layer = F.Cu, width = 0.23, from = [9.19, -30.58], to = [11.69, -30.58] }
    track BR_RUN = { layer = F.Cu, width = 0.23, from = [11.69, -30.58], to = [11.78, -30.73] }
    track BR_ARMED = { layer = In3.Cu, width = 0.23, from = [-30.81, -41.54], to = [-23.81, -48.54] }
    track BR_ARMED = { layer = In3.Cu, width = 0.23, from = [-23.81, -48.54], to = [-13.81, -48.54] }
    track BR_ARMED = { layer = In3.Cu, width = 0.23, from = [-13.81, -48.54], to = [-7.31, -42.04] }
    track BR_ARMED = { layer = In3.Cu, width = 0.23, from = [-7.31, -42.04], to = [-7.22, -41.79] }
    track BR_GATE_DR = { layer = F.Cu, width = 0.23, from = [-3.95, -20], to = [-3.45, -20] }
    track BR_GATE_DR = { layer = B.Cu, width = 0.23, from = [-3.45, -20], to = [-1.45, -22] }
    track BR_GATE_DR = { layer = B.Cu, width = 0.23, from = [-1.45, -22], to = [0.55, -22] }
    track BR_GATE_DR = { layer = F.Cu, width = 0.23, from = [0.55, -22], to = [2.55, -24] }
    track BR_GATE_DR = { layer = F.Cu, width = 0.23, from = [2.55, -24], to = [16.05, -24] }
    track BR_GATE_DR = { layer = F.Cu, width = 0.23, from = [16.05, -24], to = [22.55, -30.5] }
    track BR_GATE_DR = { layer = F.Cu, width = 0.23, from = [22.55, -30.5], to = [22.81, -30.73] }
    track BR_ADC = { layer = F.Cu, width = 0.23, from = [3.05, -26], to = [2.05, -25] }
    track BR_ADC = { layer = F.Cu, width = 0.23, from = [2.05, -25], to = [-0.45, -25] }
    track BR_ADC = { layer = B.Cu, width = 0.23, from = [-0.45, -25], to = [-2.95, -27.5] }
    track BR_ADC = { layer = B.Cu, width = 0.23, from = [-2.95, -27.5], to = [-2.95, -31.5] }
    track BR_ADC = { layer = B.Cu, width = 0.23, from = [-2.95, -31.5], to = [-0.95, -33.5] }
    track BR_ADC = { layer = B.Cu, width = 0.23, from = [-0.95, -33.5], to = [-0.95, -35] }
    track BR_ADC = { layer = B.Cu, width = 0.23, from = [-0.95, -35], to = [-14.45, -48.5] }
    track BR_ADC = { layer = B.Cu, width = 0.23, from = [-14.45, -48.5], to = [-14.45, -52.5] }
    track BR_ADC = { layer = B.Cu, width = 0.23, from = [-14.45, -52.5], to = [-14.84, -53] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [-45.95, -30], to = [-48.45, -32.5] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [-48.45, -32.5], to = [-48.45, -44] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [-48.45, -44], to = [-32.95, -59.5] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [-32.95, -59.5], to = [1.55, -59.5] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [1.55, -59.5], to = [21.05, -40] }
    track BR_AUX12 = { layer = F.Cu, width = 0.23, from = [21.05, -40], to = [21.05, -35.03] }
    track BR_CLR_N = { layer = In3.Cu, width = 0.2, from = [-36.25, -31.05], to = [-31.84, -31.38] }
    track BR_CLR_N = { layer = In3.Cu, width = 0.2, from = [-33.25, -26.05], to = [-31.84, -31.38] }
    track BR_COIL_P = { layer = In3.Cu, width = 0.2, from = [-10.15, -17.4], to = [-5.35, -26.905] }
    track BR_SUP24 = { layer = F.Cu, width = 0.16, from = [-10.65, -26.905], to = [-11.250522, -26.656256] }
    track BR_SUP24 = { layer = In3.Cu, width = 0.2, from = [-15.85, -17.4], to = [-11.250522, -21.999478] }
    track BR_SUP24 = { layer = In3.Cu, width = 0.2, from = [-11.250522, -21.999478], to = [-11.250522, -26.656256] }
    via GND_BRAKE = { at = [-13.15, -22.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-13.15, -27.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-25.15, -25.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-20.15, -26.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-17.15, -38.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-12.15, -37.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [14.85, -39.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [0.85, -26.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [23.85, -39.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-33.15, -47.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-38.15, -31.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [31.6, -43], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [5.85, -25.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-22.15, -56.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-12.15, -19.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-20.7, -43.2], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-2.15, -34.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-40.15, -26.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-42.15, -34.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-39.15, -43.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-16.15, -46.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-7.15, -37.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-38.15, -47.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [12.85, -28.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [14.85, -42.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [25.85, -22.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-12.15, -43.05], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-4.95, -24.835], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-4.45, -25.215], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-11.9, -25.085], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-16.2, -32], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-34.2, -27], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-37.2, -32], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-20.7, -35.2], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-5.2, -31], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [38.075, -38.42], size = 0.7, drill = 0.3 }
    via GND_BRAKE = { at = [-37.25, -45.7], size = 0.7, drill = 0.3 }
    via BR_V3V3 = { at = [-1.95, -28], size = 0.55, drill = 0.25 }
    via BR_V3V3 = { at = [-1.95, -30], size = 0.55, drill = 0.25 }
    via BR_REF = { at = [-19.45, -31], size = 0.55, drill = 0.25 }
    via BR_REF = { at = [-12.95, -32], size = 0.55, drill = 0.25 }
    via BR_ESW = { at = [-3.5, -54], size = 0.55, drill = 0.25 }
    via BR_ARM_BTN = { at = [-40.95, -36.5], size = 0.55, drill = 0.25 }
    via BR_E = { at = [-8.8, -45.5], size = 0.55, drill = 0.25 }
    via BR_CLK = { at = [-32.31, -42.46], size = 0.55, drill = 0.25 }
    via BR_THR = { at = [4.45, -29.5], size = 0.55, drill = 0.25 }
    via BR_THR = { at = [1.95, -31], size = 0.55, drill = 0.25 }
    via BR_CLR_N = { at = [-39.96, -41.5], size = 0.55, drill = 0.25 }
    via BR_CS = { at = [-10.65, -23.095], size = 0.55, drill = 0.25 }
    via BR_CS = { at = [-12.65, -33.095], size = 0.55, drill = 0.25 }
    via BR_PERMIT = { at = [3.05, -43], size = 0.55, drill = 0.25 }
    via BR_CS = { at = [-3.25, -32.95], size = 0.55, drill = 0.25 }
    via BR_TRIP = { at = [-15.45, -42.5], size = 0.55, drill = 0.25 }
    via BR_TRIP = { at = [-15.45, -33.5], size = 0.55, drill = 0.25 }
    via BR_CLR_N = { at = [-21.5, -31.05], size = 0.55, drill = 0.25 }
    via BR_ADC = { at = [-2.95, -22], size = 0.55, drill = 0.25 }
    via BR_ADC = { at = [-6.45, -20.5], size = 0.55, drill = 0.25 }
    via BR_NREQ = { at = [-18, -43.5], size = 0.55, drill = 0.25 }
    via BR_PULL = { at = [-10.38, -42.5], size = 0.55, drill = 0.25 }
    via BR_RUN = { at = [4.19, -43.58], size = 0.55, drill = 0.25 }
    via BR_GATE_DR = { at = [-3.45, -20], size = 0.55, drill = 0.25 }
    via BR_GATE_DR = { at = [0.55, -22], size = 0.55, drill = 0.25 }
    via BR_ADC = { at = [-0.45, -25], size = 0.55, drill = 0.25 }
    via BR_CLR_N = { at = [-36.25, -31.05], size = 0.55, drill = 0.25 }
    via BR_CLR_N = { at = [-33.25, -26.05], size = 0.55, drill = 0.25 }
    via BR_COIL_P = { at = [-10.15, -17.4], size = 0.55, drill = 0.25 }
    via BR_COIL_P = { at = [-5.35, -26.905], size = 0.55, drill = 0.25 }
    via BR_SUP24 = { at = [-15.85, -17.4], size = 0.55, drill = 0.25 }
    via BR_SUP24 = { at = [-11.250522, -26.656256], size = 0.55, drill = 0.25 }
    track LS_U = { layer = F.Cu, width = 0.210, from = [-10.9400, 15.6650], to = [-12.4600, 16.1550] }
    track GND = { layer = F.Cu, width = 0.210, from = [-10.9400, 10.9350], to = [-12.4600, 11.9450] }
    track LS_V = { layer = F.Cu, width = 0.210, from = [25.0600, 13.3650], to = [23.5400, 12.8550] }
    track GND = { layer = F.Cu, width = 0.210, from = [25.0600, 8.6350], to = [23.5400, 8.8950] }
    track LS_W = { layer = F.Cu, width = 0.210, from = [10.0200, -7.6350], to = [11.5400, -8.3950] }
    track GND = { layer = F.Cu, width = 0.210, from = [10.0200, -12.3650], to = [11.5400, -12.3550] }
    track KS_U_P = { layer = F.Cu, width = 0.200, from = [-12.4600, 14.6550], to = [-12.9300, 15.1250] }
    via KS_U_P = { at = [-12.9300, 15.1250], size = 0.55, drill = 0.25 }
    track KS_W_P = { layer = F.Cu, width = 0.200, from = [13.0400, -8.3950], to = [13.5100, -8.8650] }
    via KS_W_P = { at = [13.5100, -8.8650], size = 0.55, drill = 0.25 }
    track KS_W_N = { layer = F.Cu, width = 0.200, from = [11.5400, -10.8550], to = [11.5400, -10.3850] }
    track GND = { layer = F.Cu, width = 0.25, from = [-6, 13.825], to = [-7.15, 13.275] }
    track GND = { layer = F.Cu, width = 0.25, from = [0, 19.825], to = [0.85, 20.775] }
    track GND = { layer = F.Cu, width = 0.25, from = [-4, 19.825], to = [-4.85, 20.775] }
    track GND = { layer = F.Cu, width = 0.25, from = [21.425, 10], to = [22.525, 10] }
    track GND = { layer = F.Cu, width = 0.25, from = [-20.175, 5], to = [-19.225, 4.15] }
    track GND = { layer = F.Cu, width = 0.25, from = [30, 4.825], to = [30.85, 5.775] }
    track GND = { layer = F.Cu, width = 0.25, from = [34.825, 2], to = [35.725, 2.95] }
    track GND = { layer = F.Cu, width = 0.25, from = [27.825, -8], to = [28.775, -8.85] }
    track GND = { layer = F.Cu, width = 0.25, from = [3.825, -9], to = [4.725, -8.05] }
    track GND = { layer = F.Cu, width = 0.25, from = [27.825, -11], to = [28.725, -10.05] }
    track GND = { layer = F.Cu, width = 0.25, from = [31, 9.825], to = [31.85, 10.775] }
    track GND = { layer = F.Cu, width = 0.25, from = [31, 14.825], to = [30.15, 15.775] }
    track GND = { layer = F.Cu, width = 0.25, from = [-0.175, -6], to = [-0.375, -4.8] }
    track GND = { layer = F.Cu, width = 0.25, from = [-13.175, 4], to = [-11.825, 3.85] }
    track GND = { layer = F.Cu, width = 0.25, from = [-13.175, 7], to = [-12.275, 7.95] }
    track GND = { layer = F.Cu, width = 0.25, from = [-16.175, -7], to = [-15.275, -6.05] }
    track GND = { layer = F.Cu, width = 0.25, from = [-25.175, 5], to = [-24.275, 5.95] }
    track GND = { layer = F.Cu, width = 0.25, from = [-34.175, 11], to = [-33.225, 11.85] }
    track GND = { layer = F.Cu, width = 0.25, from = [33.825, 18], to = [33.275, 19.15] }
    track GND = { layer = F.Cu, width = 0.25, from = [33.825, 22], to = [34.725, 22.95] }
    track GND = { layer = F.Cu, width = 0.25, from = [20.825, 4.65], to = [21.975, 4.4] }
    track GND = { layer = F.Cu, width = 0.25, from = [21.975, 4.4], to = [22.175, 4.2] }
    track GND = { layer = F.Cu, width = 0.25, from = [22.825, -10.65], to = [24.125, -10.65] }
    track GND = { layer = F.Cu, width = 0.25, from = [22.825, -9.35], to = [24.125, -9.35] }
    track GND = { layer = F.Cu, width = 0.25, from = [21.425, 10], to = [19.725, 11.75] }
    track GND = { layer = F.Cu, width = 0.25, from = [-0.175, -6], to = [0.775, -6.85] }
    track VBUS = { layer = F.Cu, width = 0.35, from = [4, 18.175], to = [4, 16.975] }
    track VBUS = { layer = B.Cu, width = 0.35, from = [4, 16.975], to = [4.9, 17.875] }
    track VBUS = { layer = B.Cu, width = 0.35, from = [4.9, 17.875], to = [7, 17.875] }
    track VBUS = { layer = B.Cu, width = 0.35, from = [7, 17.875], to = [7.6, 17.275] }
    track VBUS = { layer = B.Cu, width = 0.35, from = [7.6, 17.275], to = [7.6, 14.275] }
    track VBUS = { layer = B.Cu, width = 0.35, from = [7.6, 14.275], to = [5.5, 12.175] }
    track VBUS = { layer = B.Cu, width = 0.35, from = [5.5, 12.175], to = [4.3, 12.175] }
    track VBUS = { layer = B.Cu, width = 0.35, from = [4.3, 12.175], to = [4.08, 12.25] }
    track VBUS = { layer = F.Cu, width = 0.35, from = [-32.825, 14], to = [-32.525, 13.4] }
    track VBUS = { layer = F.Cu, width = 0.35, from = [-32.525, 13.4], to = [-31.625, 12.5] }
    track VBUS = { layer = F.Cu, width = 0.35, from = [-31.625, 12.5], to = [-25.325, 12.5] }
    track VBUS = { layer = F.Cu, width = 0.35, from = [-25.325, 12.5], to = [-25.025, 12.8] }
    track VBUS = { layer = F.Cu, width = 0.35, from = [-25.025, 12.8], to = [-24.75, 12.775] }
    track PH_V = { layer = In3.Cu, width = 0.35, from = [14.54, 20], to = [13.94, 21.2] }
    track PH_V = { layer = In3.Cu, width = 0.35, from = [13.94, 21.2], to = [11.24, 23.9] }
    track PH_V = { layer = In3.Cu, width = 0.35, from = [11.24, 23.9], to = [6.14, 23.9] }
    track PH_V = { layer = In3.Cu, width = 0.35, from = [6.14, 23.9], to = [4.94, 25.1] }
    track PH_V = { layer = In3.Cu, width = 0.35, from = [4.94, 25.1], to = [4.64, 25.1] }
    track PH_V = { layer = In3.Cu, width = 0.35, from = [4.64, 25.1], to = [1.94, 22.4] }
    track PH_V = { layer = In3.Cu, width = 0.35, from = [1.94, 22.4], to = [1.94, 18.5] }
    track PH_V = { layer = In3.Cu, width = 0.35, from = [1.94, 18.5], to = [0.74, 17.3] }
    track PH_V = { layer = In3.Cu, width = 0.35, from = [0.74, 17.3], to = [0.75, 17.08] }
    track PH_W = { layer = B.Cu, width = 0.35, from = [-0.75, 16.45], to = [-0.75, 16.15] }
    track PH_W = { layer = B.Cu, width = 0.35, from = [-0.75, 16.15], to = [-0.15, 15.55] }
    track PH_W = { layer = B.Cu, width = 0.35, from = [-0.15, 15.55], to = [3.15, 15.55] }
    track PH_W = { layer = B.Cu, width = 0.35, from = [3.15, 15.55], to = [3.75, 16.15] }
    track PH_W = { layer = B.Cu, width = 0.35, from = [3.75, 16.15], to = [4.65, 16.15] }
    track PH_W = { layer = B.Cu, width = 0.35, from = [4.65, 16.15], to = [5.55, 15.25] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [5.55, 15.25], to = [6.15, 15.85] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [6.15, 15.85], to = [7.05, 15.85] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [7.05, 15.85], to = [10.35, 12.55] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [10.35, 12.55], to = [10.35, 11.35] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [10.35, 11.35], to = [13.65, 8.05] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [13.65, 8.05], to = [13.65, 6.55] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [13.65, 6.55], to = [7.95, 0.85] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [7.95, 0.85], to = [-1.35, 0.85] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [-1.35, 0.85], to = [-2.55, -0.35] }
    track PH_W = { layer = In3.Cu, width = 0.35, from = [-2.55, -0.35], to = [-3.46, -1] }
    via KS_W_N = { at = [11.5400, -10.3850], size = 0.55, drill = 0.25 }
    via GND = { at = [-7.15, 13.275], size = 0.7, drill = 0.3 }
    via GND = { at = [0.85, 20.775], size = 0.7, drill = 0.3 }
    via GND = { at = [-4.85, 20.775], size = 0.7, drill = 0.3 }
    via GND = { at = [-19.225, 4.15], size = 0.7, drill = 0.3 }
    via GND = { at = [30.85, 5.775], size = 0.7, drill = 0.3 }
    via GND = { at = [35.725, 2.95], size = 0.7, drill = 0.3 }
    via GND = { at = [28.775, -8.85], size = 0.7, drill = 0.3 }
    via GND = { at = [4.725, -8.05], size = 0.7, drill = 0.3 }
    via GND = { at = [28.725, -10.05], size = 0.7, drill = 0.3 }
    via GND = { at = [31.85, 10.775], size = 0.7, drill = 0.3 }
    via GND = { at = [30.15, 15.775], size = 0.7, drill = 0.3 }
    via GND = { at = [-11.825, 3.85], size = 0.7, drill = 0.3 }
    via GND = { at = [-12.275, 7.95], size = 0.7, drill = 0.3 }
    via GND = { at = [-15.275, -6.05], size = 0.7, drill = 0.3 }
    via GND = { at = [-24.275, 5.95], size = 0.7, drill = 0.3 }
    via GND = { at = [-33.225, 11.85], size = 0.7, drill = 0.3 }
    via GND = { at = [33.275, 19.15], size = 0.7, drill = 0.3 }
    via GND = { at = [34.725, 22.95], size = 0.7, drill = 0.3 }
    via GND = { at = [22.175, 4.2], size = 0.7, drill = 0.3 }
    via GND = { at = [24.125, -10.65], size = 0.7, drill = 0.3 }
    via GND = { at = [24.125, -9.35], size = 0.7, drill = 0.3 }
    via GND = { at = [19.725, 11.75], size = 0.7, drill = 0.3 }
    via GND = { at = [0.775, -6.85], size = 0.7, drill = 0.3 }
    via VBUS = { at = [4, 16.975], size = 0.55, drill = 0.25 }
    via PH_W = { at = [5.55, 15.25], size = 0.55, drill = 0.25 }
    track KS_V_P = { layer = F.Cu, width = 0.2, from = [22.04, 12.855], to = [21.39, 13.555] }
    track KS_V_N = { layer = F.Cu, width = 0.2, from = [23.54, 10.395], to = [24.74, 10.845] }
    via KS_V_P = { at = [21.39, 13.555], size = 0.55, drill = 0.25 }
    via KS_V_N = { at = [24.74, 10.845], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [31.175, -8], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [35.225, -8], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [12.42, -4.43], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [16.92, -9.38], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [36.3, -8.1], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [11.275, 14.1], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [33.875, -6.2], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [47.375, 0.1], size = 0.55, drill = 0.25 }
    via AUX12 = { at = [45.625, 0.4], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [-6.262742, 20.437742], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [18.744256, -9.037855], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [22.325, -10], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [10.625, 14.1], size = 0.55, drill = 0.25 }
    via AUX12 = { at = [16, 8.075], size = 0.7, drill = 0.3 }
    via PUMP_HI = { at = [6, 13.825], size = 0.55, drill = 0.25 }
    via PUMP_LO = { at = [5.387707, 10.696793], size = 0.55, drill = 0.25 }
    via VCP = { at = [2.845151, 20.303354], size = 0.55, drill = 0.25 }
    via DVDD = { at = [9.6, 8.875], size = 0.55, drill = 0.25 }
    via VGLS = { at = [-6.9, 10.975], size = 0.55, drill = 0.25 }
    via VGLS = { at = [-7.8, 3.175], size = 0.55, drill = 0.25 }
    via VGLS = { at = [-3.6, 3.475], size = 0.55, drill = 0.25 }
    via DRV_UH = { at = [5.56, 18.875], size = 0.55, drill = 0.25 }
    via DRV_UH = { at = [6.76, 14.975], size = 0.55, drill = 0.25 }
    via DRV_UH = { at = [-25.64, 14.675], size = 0.55, drill = 0.25 }
    via DRV_UL = { at = [-15.080455, 15.036121], size = 0.55, drill = 0.25 }
    via DRV_UL = { at = [4.73, 14.25], size = 0.55, drill = 0.25 }
    via DRV_UL = { at = [4.73, 24.036121], size = 0.55, drill = 0.25 }
    via DRV_VH = { at = [9.651342, 15.13694], size = 0.55, drill = 0.25 }
    via DRV_WH = { at = [-3.44, 17.075], size = 0.55, drill = 0.25 }
    via DRV_WL = { at = [-4.74, -2.33218], size = 0.55, drill = 0.25 }
    via SPI_CLK = { at = [18.821447, -15.353553], size = 0.55, drill = 0.25 }
    via SPI_CLK = { at = [26.441646, -5.424849], size = 0.55, drill = 0.25 }
    via SPI_CLK = { at = [4.022912, -10.256137], size = 0.55, drill = 0.25 }
    via SPI_MISO = { at = [28.305151, -3.791646], size = 0.55, drill = 0.25 }
    via SPI_MISO = { at = [35.471447, 8.353553], size = 0.55, drill = 0.25 }
    via SPI_MISO = { at = [14.800452, 10.096074], size = 0.55, drill = 0.25 }
    via SPI_MISO = { at = [36.240735, 8.277785], size = 0.55, drill = 0.25 }
    via SPI_MOSI = { at = [13.14, -10.69], size = 0.55, drill = 0.25 }
    via SPI_MOSI = { at = [12.680381, -11.149619], size = 0.55, drill = 0.25 }
    via DRV_nCS = { at = [-3.73147, 10.19443], size = 0.55, drill = 0.25 }
    via DRV_nCS = { at = [32, -5.52], size = 0.55, drill = 0.25 }
    via DRV_nCS = { at = [14.62991, -15.980785], size = 0.55, drill = 0.25 }
    via DRV_nCS = { at = [14.471447, -15.353553], size = 0.55, drill = 0.25 }
    via DRV_nCS = { at = [-4.378207, 10.137707], size = 0.55, drill = 0.25 }
    via SENSE_U = { at = [6.749413, 16.790061], size = 0.55, drill = 0.25 }
    via SENSE_V = { at = [21.325, 2.05], size = 0.55, drill = 0.25 }
    via SENSE_V = { at = [-15.825, -3], size = 0.55, drill = 0.25 }
    via SENSE_V = { at = [-5.494214, 16.164214], size = 0.55, drill = 0.25 }
    via SENSE_V = { at = [19.249018, 2.493863], size = 0.55, drill = 0.25 }
    via SENSE_V = { at = [21.820929, 1.475], size = 0.55, drill = 0.25 }
    via SENSE_W = { at = [14.723037, -9.512274], size = 0.55, drill = 0.25 }
    via SENSE_W = { at = [14.036487, -11.325711], size = 0.55, drill = 0.25 }
    via SENSE_W = { at = [-15.825, 10], size = 0.55, drill = 0.25 }
    via SENSE_W = { at = [-2.81249, 15.376809], size = 0.55, drill = 0.25 }
    via SENSE_W = { at = [-3.026809, 15.88751], size = 0.55, drill = 0.25 }
    via SENSE_W = { at = [12.175, -10], size = 0.55, drill = 0.25 }
    via PWM_VL = { at = [3.3, 9.15], size = 0.55, drill = 0.25 }
    via PWM_VL = { at = [17.41, 0.755064], size = 0.55, drill = 0.25 }
    via PWM_VL = { at = [9.7, 0.755064], size = 0.55, drill = 0.25 }
    via nFAULT = { at = [23.997317, -0.80612], size = 0.55, drill = 0.25 }
    via nFAULT = { at = [22.36306, -7.858658], size = 0.55, drill = 0.25 }
    via nFAULT = { at = [-4.680522, 12.998744], size = 0.55, drill = 0.25 }
    via nFAULT = { at = [14.666342, 7.11194], size = 0.55, drill = 0.25 }
    via nFAULT = { at = [10.11306, -9.608658], size = 0.55, drill = 0.25 }
    via nFAULT = { at = [15.366342, 7.56194], size = 0.55, drill = 0.25 }
    via DRV_ENABLE = { at = [-17.825, -7], size = 0.55, drill = 0.25 }
    via DRV_ENABLE = { at = [-2.376809, 10.18751], size = 0.55, drill = 0.25 }
    via DRV_ENABLE = { at = [39.35, -10.12], size = 0.55, drill = 0.25 }
    via DRV_ENABLE = { at = [12.63, -6.92], size = 0.55, drill = 0.25 }
    via ADC_BUS = { at = [45.178354, -3.115151], size = 0.55, drill = 0.25 }
    via ADC_BUS = { at = [23.178553, -12.303553], size = 0.55, drill = 0.25 }
    via ADC_BUS = { at = [-21.825, 5], size = 0.55, drill = 0.25 }
    via ADC_BUS = { at = [22.325, -11.95], size = 0.55, drill = 0.25 }
    via ADC_TPCB = { at = [48.394849, -3.791646], size = 0.55, drill = 0.25 }
    via ADC_TPCB = { at = [34.825, 5], size = 0.55, drill = 0.25 }
    via ADC_TMOTOR = { at = [33.175, 2], size = 0.55, drill = 0.25 }
    via ADC_TMOTOR = { at = [32.825, -11], size = 0.55, drill = 0.25 }
    via OC_HI = { at = [20.825, 2.7], size = 0.55, drill = 0.25 }
    via OC_HI = { at = [17.175, -10.65], size = 0.55, drill = 0.25 }
    via OC_HI = { at = [22.025, -11.3], size = 0.55, drill = 0.25 }
    via OC_HI = { at = [31, 8.175], size = 0.55, drill = 0.25 }
    via OC_HI = { at = [18.175, -10.65], size = 0.55, drill = 0.25 }
    via OC_HI = { at = [3.825, 23], size = 0.55, drill = 0.25 }
    via OC_LO = { at = [15.605744, -10.987855], size = 0.55, drill = 0.25 }
    via OC_LO = { at = [20.325, 3.35], size = 0.55, drill = 0.25 }
    via OC_LO = { at = [15.255744, -0.487855], size = 0.55, drill = 0.25 }
    via OC_LO = { at = [35.825, 13.175], size = 0.55, drill = 0.25 }
    via ADC_U = { at = [-1.825, -6], size = 0.55, drill = 0.25 }
    via ADC_U = { at = [-7.425, -7.299038], size = 0.55, drill = 0.25 }
    via ADC_V = { at = [37.87, -9.52], size = 0.55, drill = 0.25 }
    via ADC_V = { at = [35.07, -10.22], size = 0.55, drill = 0.25 }
    via ADC_V = { at = [25.97, -12.32], size = 0.55, drill = 0.25 }
    via ADC_V = { at = [-9.38, -12.67], size = 0.55, drill = 0.25 }
    via ADC_W = { at = [43.314849, -3.791646], size = 0.55, drill = 0.25 }
    via ADC_W = { at = [-14.528553, 7.296447], size = 0.55, drill = 0.25 }
    via ENC_nCS = { at = [30.845151, -1.251646], size = 0.55, drill = 0.25 }
    via ENC_nCS = { at = [32.471447, -8.353553], size = 0.55, drill = 0.25 }
    via ENC_nCS = { at = [50.828354, -16.845151], size = 0.55, drill = 0.25 }
    via ENC_nCS = { at = [32.442317, -8.92388], size = 0.55, drill = 0.25 }
    via ENC_MOSI = { at = [24.346646, -19.154849], size = 0.55, drill = 0.25 }
    via ENC_MISO = { at = [47.331646, -19.154849], size = 0.55, drill = 0.25 }
    via ENC_MISO = { at = [33.821447, 7.646447], size = 0.55, drill = 0.25 }
    via MOTOR_T = { at = [37.633658, -8.46194], size = 0.55, drill = 0.25 }
    via MOTOR_T = { at = [31.175, -11], size = 0.55, drill = 0.25 }
    via MOTOR_T = { at = [42.208354, -20.845151], size = 0.55, drill = 0.25 }
    via MOTOR_T = { at = [38.74888, -7.617317], size = 0.55, drill = 0.25 }
    via DIVMID = { at = [-29.825, 10], size = 0.55, drill = 0.25 }
    via BLEEDMID = { at = [-31.175, 14], size = 0.55, drill = 0.25 }
    via BLEEDMID = { at = [-35.825, 11], size = 0.55, drill = 0.25 }
    via PWM_UH = { at = [16.281646, -5.424849], size = 0.55, drill = 0.25 }
    via PWM_VH = { at = [20.454849, -3.791646], size = 0.55, drill = 0.25 }
    via PWM_WH = { at = [20.072233, -6.037767], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [1.51782, 23.4], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [11.673037, 5.487726], size = 0.55, drill = 0.25 }
    via SPI_CLK = { at = [1.522912, -10.256137], size = 0.55, drill = 0.25 }
    via SPI_CLK = { at = [-2.55, -2.4], size = 0.55, drill = 0.25 }
    via SPI_MOSI = { at = [13.815929, -2.945], size = 0.55, drill = 0.25 }
    via PWM_UL = { at = [10.41282, 4.27], size = 0.55, drill = 0.25 }
    via PWM_UL = { at = [16.2, -0.71718], size = 0.55, drill = 0.25 }
    via DIVMID = { at = [-20.175, 15], size = 0.55, drill = 0.25 }
    via SENSE_U = { at = [-11.421447, 2.403553], size = 0.55, drill = 0.25 }
    via SENSE_U = { at = [7.05, 19.5], size = 0.55, drill = 0.25 }
    via SENSE_W = { at = [-15.825, 9.2], size = 0.55, drill = 0.25 }
    via SENSE_W = { at = [-11.275, 0.85], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [20.825, -10], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [13.525, -14.65], size = 0.55, drill = 0.25 }
    via SPI_MOSI = { at = [-10.25, 4.05], size = 0.55, drill = 0.25 }
    via SPI_MOSI = { at = [-11.3, -9.95], size = 0.55, drill = 0.25 }
    via SENSE_U = { at = [18.499018, 2.143863], size = 0.55, drill = 0.25 }
    via SENSE_U = { at = [14.299018, 7.743863], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [-7.062742, 15.932742], size = 0.55, drill = 0.25 }
    via DRV_VL = { at = [19.61, 14.075], size = 0.55, drill = 0.25 }
    via KS_V_N = { at = [9.45, 12.25], size = 0.55, drill = 0.25 }
    via KS_W_P = { at = [2.45, 3.85], size = 0.55, drill = 0.25 }
    via KS_W_P = { at = [8.45, 2.65], size = 0.55, drill = 0.25 }
    via KS_W_P = { at = [16.85, -0.35], size = 0.55, drill = 0.25 }
    via PWM_WL = { at = [7.35, 0.19], size = 0.55, drill = 0.25 }
    via PWM_WL = { at = [19.83, -0.53], size = 0.55, drill = 0.25 }
    track PH_U = { layer = B.Cu, width = 0.16, from = [3.45, 13.75], to = [1.4, 14.6] }
    track PH_U = { layer = B.Cu, width = 0.16, from = [1.4, 14.6], to = [-2.2, 15.8] }
    track PH_U = { layer = B.Cu, width = 0.16, from = [-2.2, 15.8], to = [-2.8, 16.4] }
    track PH_U = { layer = B.Cu, width = 0.16, from = [-2.8, 16.4], to = [-20.2, 18.8] }
    track PH_U = { layer = B.Cu, width = 0.16, from = [-20.2, 18.8], to = [-21.46, 20] }
    track V3V3 = { layer = F.Cu, width = 0.24, from = [26.175, -11], to = [26.175, -8] }
    track AUX12 = { layer = F.Cu, width = 0.24, from = [18.575, 10], to = [16.825, 10] }
    track AUX12 = { layer = F.Cu, width = 0.24, from = [16.825, 10], to = [16, 9.175] }
    track V3V3 = { layer = F.Cu, width = 0.24, from = [2.175, -12], to = [2.175, -9] }
    track AUX12 = { layer = F.Cu, width = 0.24, from = [23.575, 4], to = [23.575, 5] }
    track AUX12 = { layer = F.Cu, width = 0.24, from = [23.575, 5], to = [18.575, 10] }
    track V3V3 = { layer = F.Cu, width = 0.24, from = [22.825, -10], to = [25.175, -10] }
    track V3V3 = { layer = F.Cu, width = 0.24, from = [25.175, -10], to = [26.175, -11] }
    track V3V3 = { layer = F.Cu, width = 0.24, from = [2.175, 23], to = [0.825, 23] }
    track V3V3 = { layer = F.Cu, width = 0.24, from = [0.825, 23], to = [-4, 18.175] }
    track V3V3 = { layer = F.Cu, width = 0.24, from = [5.175, -15], to = [2.175, -12] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [26.175, -8], to = [26.175, -11.6] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [26.175, -11.6], to = [27.075, -12.5] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [27.075, -12.5], to = [28.425, -12.5] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [28.425, -12.5], to = [29.775, -11.15] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [29.775, -11.15], to = [29.775, -9.8] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [29.775, -9.8], to = [31.125, -8.45] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [31.125, -8.45], to = [31.175, -8] }
    track V3V3 = { layer = In3.Cu, width = 0.28, from = [31.175, -8], to = [32.075, -7.1] }
    track V3V3 = { layer = In3.Cu, width = 0.28, from = [32.075, -7.1], to = [34.325, -7.1] }
    track V3V3 = { layer = In3.Cu, width = 0.28, from = [34.325, -7.1], to = [35.225, -8] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [35.225, -8], to = [36.175, -8] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [13.175, -15], to = [10.925, -17.25] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [10.925, -17.25], to = [7.325, -17.25] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [7.325, -17.25], to = [5.075, -15] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [5.075, -15], to = [5.175, -15] }
    track V3V3 = { layer = In2.Cu, width = 0.28, from = [14.22, -1.73], to = [13.77, -2.18] }
    track V3V3 = { layer = In2.Cu, width = 0.28, from = [13.77, -2.18], to = [13.32, -2.18] }
    track V3V3 = { layer = In2.Cu, width = 0.28, from = [13.32, -2.18], to = [12.42, -3.08] }
    track V3V3 = { layer = In2.Cu, width = 0.28, from = [12.42, -3.08], to = [12.42, -4.43] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [12.42, -4.43], to = [11.07, -5.78] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [11.07, -5.78], to = [11.07, -7.58] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [11.52, -8.03], to = [15.57, -8.03] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [15.57, -8.03], to = [16.92, -9.38] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [16.92, -9.38], to = [17.175, -9.35] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [37.65, -18], to = [36.3, -16.65] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [36.3, -16.65], to = [36.3, -8.1] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [36.3, -8.1], to = [36.175, -8] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [12.175, 15], to = [11.275, 14.1] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [11.275, 14.1], to = [9.025, 14.1] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [2.275, 23.55], to = [2.175, 23] }
    track V3V3 = { layer = In3.Cu, width = 0.28, from = [31.175, -8], to = [32.975, -6.2] }
    track V3V3 = { layer = In3.Cu, width = 0.28, from = [32.975, -6.2], to = [33.875, -6.2] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [33.875, -6.2], to = [50.075, -6.2] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [50.075, -6.2], to = [51.425, -4.85] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [51.425, -4.85], to = [51.425, -1.25] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [51.425, -1.25], to = [50.075, 0.1] }
    track V3V3 = { layer = B.Cu, width = 0.28, from = [50.075, 0.1], to = [47.375, 0.1] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [47.375, 0.1], to = [41.075, 6.4] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [41.075, 6.4], to = [33.875, 6.4] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [33.875, 6.4], to = [32.975, 5.5] }
    track V3V3 = { layer = F.Cu, width = 0.28, from = [32.975, 5.5], to = [33.175, 5] }
    track AUX12 = { layer = F.Cu, width = 0.28, from = [23.575, 4], to = [24.025, 3.1] }
    track AUX12 = { layer = F.Cu, width = 0.28, from = [24.025, 3.1], to = [25.375, 1.75] }
    track AUX12 = { layer = F.Cu, width = 0.28, from = [25.375, 1.75], to = [29.425, 1.75] }
    track AUX12 = { layer = F.Cu, width = 0.28, from = [29.425, 1.75], to = [30.775, 0.4] }
    track AUX12 = { layer = F.Cu, width = 0.28, from = [30.775, 0.4], to = [45.625, 0.4] }
    track AUX12 = { layer = B.Cu, width = 0.28, from = [45.625, 0.4], to = [46.525, 1.3] }
    track AUX12 = { layer = B.Cu, width = 0.28, from = [46.525, 1.3], to = [50.125, 1.3] }
    track AUX12 = { layer = B.Cu, width = 0.28, from = [50.125, 1.3], to = [52.375, -0.95] }
    track AUX12 = { layer = B.Cu, width = 0.28, from = [52.375, -0.95], to = [52.375, -5] }
    track AUX12 = { layer = B.Cu, width = 0.28, from = [52.375, -5], to = [50.125, -7.25] }
    track AUX12 = { layer = B.Cu, width = 0.28, from = [50.125, -7.25], to = [45.625, -7.25] }
    track AUX12 = { layer = B.Cu, width = 0.28, from = [45.625, -7.25], to = [44.275, -8.6] }
    track AUX12 = { layer = B.Cu, width = 0.28, from = [44.275, -8.6], to = [43.73, -9] }
    track V3V3 = { layer = F.Cu, width = 0.16, from = [-4, 18.175], to = [-6.262742, 20.437742] }
    track V3V3 = { layer = B.Cu, width = 0.2, from = [-6.262742, 15.932742], to = [-4.08, 13.75] }
    track V3V3 = { layer = F.Cu, width = 0.16, from = [17.175, -9.35], to = [18.744256, -9.037855] }
    track V3V3 = { layer = F.Cu, width = 0.16, from = [22.825, -10], to = [22.325, -10] }
    track V3V3 = { layer = In3.Cu, width = 0.2, from = [18.744256, -9.037855], to = [22.325, -10] }
    track V3V3 = { layer = F.Cu, width = 0.16, from = [15.175, 4.65], to = [12.723037, 5.137726] }
    track V3V3 = { layer = In2.Cu, width = 0.2, from = [14.22, -1.73], to = [12.723037, -0.233037] }
    track V3V3 = { layer = In2.Cu, width = 0.2, from = [12.723037, -0.233037], to = [12.723037, 5.137726] }
    track V3V3 = { layer = F.Cu, width = 0.16, from = [15.175, 4.65], to = [12.036487, 5.274289] }
    track V3V3 = { layer = F.Cu, width = 0.16, from = [11.275, 14.1], to = [10.625, 14.1] }
    track AUX12 = { layer = F.Cu, width = 0.25, from = [16, 9.175], to = [16, 8.075] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [3.45, 11.75], to = [2.825, 10.875] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [2.825, 10.875], to = [2.95, 10.5] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [2.95, 10.5], to = [3.325, 10.125] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [3.325, 10.125], to = [7.45, 10.125] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [7.45, 10.125], to = [10.7, 6.75] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [10.7, 6.75], to = [10.95, 6.375] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [10.95, 6.375], to = [13.075, 5.625] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [13.075, 5.625], to = [13.45, 4.875] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [13.45, 4.875], to = [13.575, 4] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [13.575, 4], to = [13.95, 3.75] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [13.95, 3.75], to = [14.7, 4.375] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [14.7, 4.375], to = [15.575, 5.25] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [15.575, 5.25], to = [16, 8.075] }
    track PUMP_HI = { layer = In3.Cu, width = 0.22, from = [6, 13.825], to = [4.08, 11.25] }
    track PUMP_LO = { layer = F.Cu, width = 0.16, from = [6, 12.175], to = [5.387707, 10.696793] }
    track PUMP_LO = { layer = In3.Cu, width = 0.22, from = [5.387707, 10.696793], to = [3.503207, 10.696793] }
    track PUMP_LO = { layer = In3.Cu, width = 0.22, from = [3.503207, 10.696793], to = [3.45, 10.75] }
    track VCP = { layer = F.Cu, width = 0.16, from = [4, 19.825], to = [2.845151, 20.303354] }
    track VCP = { layer = In3.Cu, width = 0.22, from = [2.845151, 20.303354], to = [2.845151, 13.354849] }
    track VCP = { layer = In3.Cu, width = 0.22, from = [2.845151, 13.354849], to = [3.45, 12.75] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [0, 18.175], to = [0.6, 18.475] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [0.6, 18.475], to = [1.2, 19.075] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [1.2, 19.075], to = [1.2, 19.375] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [1.2, 19.375], to = [1.8, 19.975] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [1.8, 19.975], to = [1.8, 20.575] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [1.8, 20.575], to = [2.4, 21.175] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [2.4, 21.175], to = [4.5, 21.175] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [4.5, 21.175], to = [8.1, 17.575] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [8.1, 17.575], to = [8.1, 10.375] }
    track DVDD = { layer = F.Cu, width = 0.22, from = [8.1, 10.375], to = [9.6, 8.875] }
    track DVDD = { layer = In4.Cu, width = 0.22, from = [9.6, 8.875], to = [9.6, 4.975] }
    track DVDD = { layer = In4.Cu, width = 0.22, from = [9.6, 4.975], to = [7.5, 2.875] }
    track DVDD = { layer = In4.Cu, width = 0.22, from = [7.5, 2.875], to = [4.5, 2.875] }
    track DVDD = { layer = In4.Cu, width = 0.22, from = [4.5, 2.875], to = [1.2, 6.175] }
    track DVDD = { layer = In4.Cu, width = 0.22, from = [1.2, 6.175], to = [1.2, 8.875] }
    track DVDD = { layer = In4.Cu, width = 0.22, from = [1.2, 8.875], to = [1.25, 8.92] }
    track VGLS = { layer = F.Cu, width = 0.22, from = [-6, 12.175], to = [-6.3, 11.575] }
    track VGLS = { layer = F.Cu, width = 0.22, from = [-6.3, 11.575], to = [-6.9, 10.975] }
    track VGLS = { layer = In3.Cu, width = 0.22, from = [-6.9, 10.975], to = [-9.6, 8.275] }
    track VGLS = { layer = In3.Cu, width = 0.22, from = [-9.6, 8.275], to = [-9.6, 4.975] }
    track VGLS = { layer = In3.Cu, width = 0.22, from = [-9.6, 4.975], to = [-7.8, 3.175] }
    track VGLS = { layer = In4.Cu, width = 0.22, from = [-7.8, 3.175], to = [-7.5, 2.875] }
    track VGLS = { layer = In4.Cu, width = 0.22, from = [-7.5, 2.875], to = [-4.2, 2.875] }
    track VGLS = { layer = In4.Cu, width = 0.22, from = [-4.2, 2.875], to = [-3.6, 3.475] }
    track VGLS = { layer = F.Cu, width = 0.22, from = [-3.6, 3.475], to = [-3, 3.475] }
    track VGLS = { layer = F.Cu, width = 0.22, from = [-3, 3.475], to = [2.4, 8.875] }
    track VGLS = { layer = F.Cu, width = 0.22, from = [2.4, 8.875], to = [2.25, 8.92] }
    track DRV_UH = { layer = F.Cu, width = 0.22, from = [-26.54, 14.675], to = [-25.94, 14.975] }
    track DRV_UH = { layer = F.Cu, width = 0.22, from = [-25.94, 14.975], to = [-25.64, 15.275] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [-25.64, 15.275], to = [-23.24, 15.275] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [-23.24, 15.275], to = [-16.64, 21.875] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [-16.64, 21.875], to = [2.56, 21.875] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [2.56, 21.875], to = [5.56, 18.875] }
    track DRV_UH = { layer = F.Cu, width = 0.22, from = [5.56, 18.875], to = [5.56, 16.175] }
    track DRV_UH = { layer = F.Cu, width = 0.22, from = [5.56, 16.175], to = [6.76, 14.975] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [6.76, 14.975], to = [6.76, 13.475] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [6.76, 13.475], to = [6.16, 12.875] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [6.16, 12.875], to = [4.66, 12.875] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [4.66, 12.875], to = [4.36, 13.175] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [4.36, 13.175], to = [4.06, 13.175] }
    track DRV_UH = { layer = In4.Cu, width = 0.22, from = [4.06, 13.175], to = [4.08, 13.25] }
    track DRV_UH = { layer = In4.Cu, width = 0.19, from = [-25.64, 15.275], to = [-25.64, 14.675] }
    track DRV_UH = { layer = F.Cu, width = 0.19, from = [-26.54, 14.675], to = [-25.64, 14.675] }
    track DRV_UL = { layer = F.Cu, width = 0.16, from = [-14.54, 14.675], to = [-15.080455, 15.036121] }
    track DRV_UL = { layer = F.Cu, width = 0.16, from = [4.08, 14.25], to = [4.73, 14.25] }
    track DRV_UL = { layer = In2.Cu, width = 0.22, from = [-15.080455, 15.036121], to = [4.73, 24.036121] }
    track DRV_UL = { layer = In3.Cu, width = 0.22, from = [4.73, 24.036121], to = [4.73, 14.25] }
    track DRV_VH = { layer = F.Cu, width = 0.16, from = [9.46, 14.675], to = [9.651342, 15.13694] }
    track DRV_VH = { layer = In4.Cu, width = 0.22, from = [9.651342, 15.13694], to = [9.651342, 15.79347] }
    track DRV_VH = { layer = In4.Cu, width = 0.22, from = [9.651342, 15.79347], to = [0.25, 15.79347] }
    track DRV_VH = { layer = In4.Cu, width = 0.22, from = [0.25, 15.79347], to = [0.25, 16.45] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-8.54, -6.325], to = [-9.14, -6.025] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-9.14, -6.025], to = [-10.34, -4.825] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-10.34, -4.825], to = [-10.34, 3.275] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-10.34, 3.275], to = [-12.74, 5.675] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-12.74, 5.675], to = [-15.44, 5.675] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-15.44, 5.675], to = [-16.94, 7.175] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-16.94, 7.175], to = [-16.94, 10.775] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-16.94, 10.775], to = [-14.24, 13.475] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-14.24, 13.475], to = [-8.54, 13.475] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-8.54, 13.475], to = [-6.44, 15.575] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-6.44, 15.575], to = [-6.44, 16.475] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-6.44, 16.475], to = [-5.84, 17.075] }
    track DRV_WH = { layer = F.Cu, width = 0.22, from = [-5.84, 17.075], to = [-3.44, 17.075] }
    track DRV_WH = { layer = B.Cu, width = 0.22, from = [-3.44, 17.075], to = [-2.54, 17.975] }
    track DRV_WH = { layer = B.Cu, width = 0.22, from = [-2.54, 17.975], to = [-1.04, 17.975] }
    track DRV_WH = { layer = B.Cu, width = 0.22, from = [-1.04, 17.975], to = [-0.14, 17.075] }
    track DRV_WH = { layer = B.Cu, width = 0.22, from = [-0.14, 17.075], to = [-0.25, 17.08] }
    track DRV_WL = { layer = F.Cu, width = 0.22, from = [3.46, -6.325], to = [2.86, -6.025] }
    track DRV_WL = { layer = F.Cu, width = 0.22, from = [2.86, -6.025], to = [-0.14, -3.025] }
    track DRV_WL = { layer = F.Cu, width = 0.22, from = [-0.14, -3.025], to = [-4.34, -3.025] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-4.34, -3.025], to = [-9.44, -3.025] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-9.44, -3.025], to = [-12.44, -0.025] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-12.44, -0.025], to = [-12.44, 4.175] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-12.44, 4.175], to = [-14.54, 6.275] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-14.54, 6.275], to = [-14.84, 6.275] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-14.84, 6.275], to = [-16.64, 8.075] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-16.64, 8.075], to = [-16.64, 10.475] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-16.64, 10.475], to = [-9.14, 17.975] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-9.14, 17.975], to = [-1.94, 17.975] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-1.94, 17.975], to = [-1.34, 17.375] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-1.34, 17.375], to = [-1.34, 17.075] }
    track DRV_WL = { layer = In3.Cu, width = 0.22, from = [-1.34, 17.075], to = [-1.25, 17.08] }
    track DRV_WL = { layer = F.Cu, width = 0.19, from = [-4.34, -3.025], to = [-4.74, -2.33218] }
    track DRV_WL = { layer = In3.Cu, width = 0.19, from = [-4.74, -2.33218], to = [-4.34, -3.025] }
    track SPI_CLK = { layer = F.Cu, width = 0.16, from = [19.175, -15], to = [18.821447, -15.353553] }
    track SPI_CLK = { layer = In3.Cu, width = 0.23, from = [26.92, -4.27], to = [26.92, -15.353553] }
    track SPI_CLK = { layer = In3.Cu, width = 0.23, from = [26.92, -15.353553], to = [18.821447, -15.353553] }
    track SPI_CLK = { layer = F.Cu, width = 0.16, from = [26.92, -4.27], to = [26.441646, -5.424849] }
    track SPI_CLK = { layer = In2.Cu, width = 0.23, from = [26.441646, -5.424849], to = [4.022912, -10.256137] }
    track SPI_MISO = { layer = F.Cu, width = 0.16, from = [29.46, -4.27], to = [28.305151, -3.791646] }
    track SPI_MISO = { layer = F.Cu, width = 0.16, from = [35.825, 8], to = [35.471447, 8.353553] }
    track SPI_MISO = { layer = In4.Cu, width = 0.23, from = [28.305151, -3.791646], to = [28.305151, 1.187257] }
    track SPI_MISO = { layer = In4.Cu, width = 0.23, from = [28.305151, 1.187257], to = [35.471447, 8.353553] }
    track SPI_MISO = { layer = F.Cu, width = 0.16, from = [13.825, 15], to = [14.800452, 10.096074] }
    track SPI_MISO = { layer = In4.Cu, width = 0.23, from = [14.800452, 10.096074], to = [-1.296074, 10.096074] }
    track SPI_MISO = { layer = In4.Cu, width = 0.23, from = [-1.296074, 10.096074], to = [-3.45, 12.25] }
    track SPI_MISO = { layer = F.Cu, width = 0.16, from = [35.825, 8], to = [36.240735, 8.277785] }
    track SPI_MISO = { layer = In4.Cu, width = 0.23, from = [13.825, 15], to = [36.240735, 8.277785] }
    track SPI_MISO = { layer = In4.Cu, width = 0.25, from = [13.825, 15], to = [13.825, 11.071526] }
    track SPI_MISO = { layer = In4.Cu, width = 0.25, from = [13.825, 11.071526], to = [14.800452, 10.096074] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [29.46, -1.73], to = [28.82, -1.41] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [28.82, -1.41], to = [27.22, 0.19] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [27.22, 0.19], to = [15.06, 0.19] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [15.06, 0.19], to = [14.74, -0.13] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [14.74, -0.13], to = [13.78, -0.13] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [13.78, -0.13], to = [12.82, -1.09] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [12.82, -1.09], to = [12.82, -2.37] }
    track SPI_MOSI = { layer = In3.Cu, width = 0.2, from = [12.82, -9.41], to = [13.14, -9.73] }
    track SPI_MOSI = { layer = In3.Cu, width = 0.2, from = [13.14, -9.73], to = [13.14, -10.69] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [13.14, -10.69], to = [13.14, -11.65] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [13.14, -11.65], to = [15.06, -13.57] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [15.06, -13.57], to = [15.7, -13.57] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [15.7, -13.57], to = [19.86, -17.73] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [19.86, -17.73], to = [22.74, -17.73] }
    track SPI_MOSI = { layer = F.Cu, width = 0.2, from = [22.74, -17.73], to = [23.175, -18] }
    track SPI_MOSI = { layer = F.Cu, width = 0.16, from = [13.14, -10.69], to = [12.680381, -11.149619] }
    track SPI_MOSI = { layer = B.Cu, width = 0.23, from = [-4.08, 11.75], to = [-11.69981, 11.75] }
    track SPI_MOSI = { layer = B.Cu, width = 0.23, from = [-11.69981, -11.149619], to = [12.680381, -11.149619] }
    track DRV_nCS = { layer = F.Cu, width = 0.16, from = [-2.9, 10.75], to = [-3.73147, 10.19443] }
    track DRV_nCS = { layer = In3.Cu, width = 0.23, from = [-3.73147, 10.19443], to = [-4.08, 10.75] }
    track DRV_nCS = { layer = F.Cu, width = 0.16, from = [32, -4.27], to = [32, -5.52] }
    track DRV_nCS = { layer = F.Cu, width = 0.16, from = [14.825, -15], to = [14.62991, -15.980785] }
    track DRV_nCS = { layer = In3.Cu, width = 0.23, from = [32, -5.52], to = [27.314955, -5.52] }
    track DRV_nCS = { layer = In3.Cu, width = 0.23, from = [27.314955, -5.52], to = [27.314955, -15.980785] }
    track DRV_nCS = { layer = In3.Cu, width = 0.23, from = [27.314955, -15.980785], to = [14.62991, -15.980785] }
    track DRV_nCS = { layer = F.Cu, width = 0.16, from = [14.825, -15], to = [14.471447, -15.353553] }
    track DRV_nCS = { layer = F.Cu, width = 0.16, from = [-2.9, 10.75], to = [-4.378207, 10.137707] }
    track DRV_nCS = { layer = In4.Cu, width = 0.23, from = [-10.95338, 10.137707], to = [-4.378207, 10.137707] }
    track SENSE_U = { layer = F.Cu, width = 0.24, from = [-13.775, 2.05], to = [-15.825, 0] }
    track SENSE_U = { layer = F.Cu, width = 0.16, from = [15.175, 4], to = [13.949018, 4.243863] }
    track SENSE_U = { layer = F.Cu, width = 0.16, from = [15.175, 2.05], to = [14.696646, 0.895151] }
    track SENSE_U = { layer = F.Cu, width = 0.16, from = [-13.775, 2.05], to = [-13.421447, 2.403553] }
    track SENSE_U = { layer = In2.Cu, width = 0.23, from = [-3.45, 14.25], to = [6.749413, 16.790061] }
    track SENSE_U = { layer = F.Cu, width = 0.25, from = [13.949018, 4.243863], to = [13.949018, 2.05] }
    track SENSE_U = { layer = F.Cu, width = 0.25, from = [13.949018, 2.05], to = [15.175, 2.05] }
    track SENSE_U = { layer = In2.Cu, width = 0.25, from = [13.949018, 4.243863], to = [13.949018, 16.790061] }
    track SENSE_U = { layer = In2.Cu, width = 0.25, from = [13.949018, 16.790061], to = [6.749413, 16.790061] }
    track SENSE_V = { layer = F.Cu, width = 0.16, from = [20.825, 2.05], to = [21.325, 2.05] }
    track SENSE_V = { layer = F.Cu, width = 0.16, from = [20.825, 4], to = [19.599018, 4.243863] }
    track SENSE_V = { layer = In4.Cu, width = 0.23, from = [21.325, 2.05], to = [19.599018, 2.05] }
    track SENSE_V = { layer = In4.Cu, width = 0.23, from = [19.599018, 2.05], to = [19.599018, 4.243863] }
    track SENSE_V = { layer = In4.Cu, width = 0.23, from = [-15.825, -3], to = [-11.9525, -3] }
    track SENSE_V = { layer = In4.Cu, width = 0.23, from = [-11.9525, 14.75], to = [-4.08, 14.75] }
    track SENSE_V = { layer = F.Cu, width = 0.16, from = [-4.08, 14.75], to = [-5.494214, 16.164214] }
    track SENSE_V = { layer = In2.Cu, width = 0.23, from = [-5.494214, 16.164214], to = [-5.494214, 18.204038] }
    track SENSE_V = { layer = In2.Cu, width = 0.23, from = [-5.494214, 18.204038], to = [19.599018, 18.204038] }
    track SENSE_V = { layer = In2.Cu, width = 0.25, from = [21.325, 2.05], to = [19.599018, 2.05] }
    track SENSE_V = { layer = In2.Cu, width = 0.25, from = [19.599018, 2.05], to = [19.599018, 4.243863] }
    track SENSE_V = { layer = In4.Cu, width = 0.25, from = [19.599018, 4.243863], to = [19.599018, 3.893863] }
    track SENSE_V = { layer = In4.Cu, width = 0.25, from = [19.599018, 3.893863], to = [19.249018, 3.543863] }
    track SENSE_V = { layer = In4.Cu, width = 0.25, from = [19.249018, 3.543863], to = [19.249018, 2.493863] }
    track SENSE_V = { layer = B.Cu, width = 0.25, from = [19.249018, 2.493863], to = [19.949018, 1.793863] }
    track SENSE_V = { layer = B.Cu, width = 0.25, from = [19.949018, 1.793863], to = [21.349018, 1.793863] }
    track SENSE_V = { layer = B.Cu, width = 0.25, from = [21.349018, 1.793863], to = [21.325, 2.05] }
    track SENSE_V = { layer = In4.Cu, width = 0.25, from = [-15.825, -3], to = [-14.775, -3] }
    track SENSE_V = { layer = In4.Cu, width = 0.25, from = [-14.775, -3], to = [-13.725, -1.95] }
    track SENSE_V = { layer = In4.Cu, width = 0.25, from = [-13.725, -1.95], to = [-13.725, 9.95] }
    track SENSE_V = { layer = In4.Cu, width = 0.25, from = [-13.725, 9.95], to = [-8.825, 14.85] }
    track SENSE_V = { layer = In4.Cu, width = 0.25, from = [-8.825, 14.85], to = [-5.325, 14.85] }
    track SENSE_V = { layer = In4.Cu, width = 0.25, from = [-5.325, 14.85], to = [-4.08, 14.75] }
    track SENSE_V = { layer = F.Cu, width = 0.2, from = [20.825, 2.05], to = [21.820929, 1.475] }
    track SENSE_V = { layer = In2.Cu, width = 0.2, from = [21.820929, 1.475], to = [20.709973, 9.839519] }
    track SENSE_V = { layer = In2.Cu, width = 0.2, from = [19.599018, 18.204038], to = [20.709973, 9.839519] }
    track SENSE_W = { layer = F.Cu, width = 0.16, from = [17.175, -10], to = [14.723037, -9.512274] }
    track SENSE_W = { layer = F.Cu, width = 0.16, from = [17.175, -11.95], to = [14.036487, -11.325711] }
    track SENSE_W = { layer = In3.Cu, width = 0.23, from = [14.723037, -9.512274], to = [14.036487, -11.325711] }
    track SENSE_W = { layer = F.Cu, width = 0.16, from = [-3.45, 15.25], to = [-2.81249, 15.376809] }
    track SENSE_W = { layer = In3.Cu, width = 0.23, from = [-15.825, 10], to = [-10.448191, 15.376809] }
    track SENSE_W = { layer = In3.Cu, width = 0.23, from = [-10.448191, 15.376809], to = [-2.81249, 15.376809] }
    track SENSE_W = { layer = F.Cu, width = 0.16, from = [-2.9, 15.25], to = [-3.026809, 15.88751] }
    track SENSE_W = { layer = F.Cu, width = 0.16, from = [17.175, -10], to = [12.175, -10] }
    track PWM_UL = { layer = B.Cu, width = 0.2, from = [16.76, -1.73], to = [16.12, -1.41] }
    track PWM_UL = { layer = B.Cu, width = 0.2, from = [16.12, -1.41], to = [15.8, -1.41] }
    track PWM_UL = { layer = In3.Cu, width = 0.2, from = [9.72, 4.67], to = [9.72, 7.87] }
    track PWM_UL = { layer = In3.Cu, width = 0.2, from = [9.72, 7.87], to = [7.48, 10.11] }
    track PWM_UL = { layer = In3.Cu, width = 0.2, from = [7.48, 10.11], to = [3.96, 10.11] }
    track PWM_UL = { layer = In3.Cu, width = 0.2, from = [3.96, 10.11], to = [3.64, 9.79] }
    track PWM_UL = { layer = In3.Cu, width = 0.2, from = [3.64, 9.79], to = [2.68, 9.79] }
    track PWM_UL = { layer = In3.Cu, width = 0.2, from = [2.68, 9.79], to = [2.04, 10.43] }
    track PWM_UL = { layer = In3.Cu, width = 0.2, from = [2.04, 10.43], to = [-0.52, 10.43] }
    track PWM_UL = { layer = In3.Cu, width = 0.2, from = [-0.52, 10.43], to = [-1.16, 9.79] }
    track PWM_UL = { layer = In3.Cu, width = 0.2, from = [-1.16, 9.79], to = [-1.25, 9.55] }
    track PWM_VL = { layer = B.Cu, width = 0.2, from = [19.3, -1.73], to = [18.66, -1.41] }
    track PWM_VL = { layer = F.Cu, width = 0.2, from = [13.22, 3.07], to = [9.7, 6.59] }
    track PWM_VL = { layer = F.Cu, width = 0.2, from = [9.7, 6.59], to = [9.7, 7.87] }
    track PWM_VL = { layer = F.Cu, width = 0.2, from = [9.7, 7.87], to = [7.46, 10.11] }
    track PWM_VL = { layer = F.Cu, width = 0.2, from = [7.46, 10.11], to = [4.26, 10.11] }
    track PWM_VL = { layer = F.Cu, width = 0.2, from = [4.26, 10.11], to = [3.3, 9.15] }
    track PWM_VL = { layer = B.Cu, width = 0.2, from = [3.3, 9.15], to = [2.02, 10.43] }
    track PWM_VL = { layer = B.Cu, width = 0.2, from = [2.02, 10.43], to = [0.42, 10.43] }
    track PWM_VL = { layer = B.Cu, width = 0.2, from = [0.42, 10.43], to = [-0.22, 9.79] }
    track PWM_VL = { layer = B.Cu, width = 0.2, from = [-0.22, 9.79], to = [-0.25, 9.55] }
    track PWM_VL = { layer = B.Cu, width = 0.2, from = [18.66, -1.41], to = [17.41, 0.755064] }
    track PWM_VL = { layer = F.Cu, width = 0.2, from = [9.7, 6.59], to = [9.7, 0.755064] }
    track PWM_VL = { layer = In4.Cu, width = 0.2, from = [17.41, 0.755064], to = [9.7, 0.755064] }
    track nFAULT = { layer = F.Cu, width = 0.24, from = [15.175, 5.3], to = [15.175, 5.95] }
    track nFAULT = { layer = F.Cu, width = 0.24, from = [20.825, 5.95], to = [20.825, 5.3] }
    track nFAULT = { layer = F.Cu, width = 0.24, from = [17.175, -8.7], to = [17.175, -8.05] }
    track nFAULT = { layer = F.Cu, width = 0.24, from = [22.825, -8.05], to = [17.175, -8.05] }
    track nFAULT = { layer = F.Cu, width = 0.24, from = [7.125, -8.7], to = [3.825, -12] }
    track nFAULT = { layer = F.Cu, width = 0.16, from = [24.38, -1.73], to = [23.997317, -0.80612] }
    track nFAULT = { layer = F.Cu, width = 0.16, from = [22.825, -8.05], to = [22.36306, -7.858658] }
    track nFAULT = { layer = In4.Cu, width = 0.23, from = [23.997317, -0.80612], to = [22.36306, -7.858658] }
    track nFAULT = { layer = In4.Cu, width = 0.23, from = [24.38, -1.73], to = [20.825, 5.3] }
    track nFAULT = { layer = F.Cu, width = 0.16, from = [-4.08, 12.75], to = [-4.680522, 12.998744] }
    track nFAULT = { layer = F.Cu, width = 0.16, from = [15.175, 5.95], to = [15.366342, 6.41194] }
    track nFAULT = { layer = In2.Cu, width = 0.23, from = [-4.680522, 12.998744], to = [-4.680522, 17.705342] }
    track nFAULT = { layer = In2.Cu, width = 0.23, from = [-4.680522, 17.705342], to = [15.366342, 17.705342] }
    track nFAULT = { layer = In2.Cu, width = 0.23, from = [15.366342, 17.705342], to = [15.366342, 6.41194] }
    track nFAULT = { layer = In4.Cu, width = 0.25, from = [15.366342, 6.41194], to = [19.71306, 6.41194] }
    track nFAULT = { layer = In4.Cu, width = 0.25, from = [19.71306, 6.41194], to = [20.825, 5.3] }
    track nFAULT = { layer = F.Cu, width = 0.25, from = [15.366342, 6.41194], to = [14.666342, 7.11194] }
    track nFAULT = { layer = B.Cu, width = 0.25, from = [-4.933658, 13.41194], to = [-4.233658, 12.71194] }
    track nFAULT = { layer = B.Cu, width = 0.25, from = [-4.233658, 12.71194], to = [-4.08, 12.75] }
    track nFAULT = { layer = In4.Cu, width = 0.25, from = [20.825, 5.3], to = [21.175, 4.6] }
    track nFAULT = { layer = In4.Cu, width = 0.25, from = [21.175, 4.6], to = [21.175, 3.55] }
    track nFAULT = { layer = In4.Cu, width = 0.25, from = [21.175, 3.55], to = [23.275, 1.45] }
    track nFAULT = { layer = In4.Cu, width = 0.25, from = [23.275, 1.45], to = [23.275, 0.4] }
    track nFAULT = { layer = In4.Cu, width = 0.25, from = [23.275, 0.4], to = [23.997317, -0.80612] }
    track nFAULT = { layer = F.Cu, width = 0.25, from = [10.11306, -9.608658], to = [7.66306, -9.608658] }
    track nFAULT = { layer = F.Cu, width = 0.25, from = [7.66306, -9.608658], to = [6.96306, -8.908658] }
    track nFAULT = { layer = F.Cu, width = 0.25, from = [6.96306, -8.908658], to = [7.125, -8.7] }
    track nFAULT = { layer = In4.Cu, width = 0.2, from = [15.366342, 6.41194], to = [15.366342, 7.56194] }
    track nFAULT = { layer = In2.Cu, width = 0.2, from = [15.366342, 7.56194], to = [15.366342, 6.41194] }
    track nFAULT = { layer = In3.Cu, width = 0.2, from = [15.366342, 7.56194], to = [14.666342, 7.11194] }
    track DRV_ENABLE = { layer = F.Cu, width = 0.16, from = [-2.25, 9.55], to = [-2.376809, 10.18751] }
    track DRV_ENABLE = { layer = In2.Cu, width = 0.23, from = [-17.825, -7], to = [-17.825, 1.593755] }
    track DRV_ENABLE = { layer = In2.Cu, width = 0.23, from = [-17.825, 1.593755], to = [-2.376809, 1.593755] }
    track DRV_ENABLE = { layer = In2.Cu, width = 0.23, from = [-2.376809, 1.593755], to = [-2.376809, 10.18751] }
    track DRV_ENABLE = { layer = In3.Cu, width = 0.2, from = [41.27, -13], to = [40.95, -12.36] }
    track DRV_ENABLE = { layer = In3.Cu, width = 0.2, from = [40.95, -12.36], to = [39.35, -10.76] }
    track DRV_ENABLE = { layer = In3.Cu, width = 0.2, from = [39.35, -10.76], to = [39.35, -10.12] }
    track DRV_ENABLE = { layer = F.Cu, width = 0.2, from = [39.35, -10.12], to = [36.15, -10.12] }
    track DRV_ENABLE = { layer = F.Cu, width = 0.2, from = [36.15, -10.12], to = [34.23, -8.2] }
    track DRV_ENABLE = { layer = F.Cu, width = 0.2, from = [34.23, -8.2], to = [34.23, -7.56] }
    track DRV_ENABLE = { layer = F.Cu, width = 0.2, from = [34.23, -7.56], to = [33.27, -6.6] }
    track DRV_ENABLE = { layer = F.Cu, width = 0.2, from = [33.27, -6.6], to = [20.79, -6.6] }
    track DRV_ENABLE = { layer = F.Cu, width = 0.2, from = [20.79, -6.6], to = [20.47, -6.92] }
    track DRV_ENABLE = { layer = F.Cu, width = 0.2, from = [20.47, -6.92], to = [11.83, -6.92] }
    track DRV_ENABLE = { layer = B.Cu, width = 0.2, from = [4.47, -3.72], to = [3.19, -3.72] }
    track DRV_ENABLE = { layer = B.Cu, width = 0.2, from = [3.19, -3.72], to = [-1.61, 1.08] }
    track DRV_ENABLE = { layer = B.Cu, width = 0.2, from = [-1.61, 1.08], to = [-1.61, 6.84] }
    track DRV_ENABLE = { layer = B.Cu, width = 0.2, from = [-1.61, 6.84], to = [-2.57, 7.8] }
    track DRV_ENABLE = { layer = B.Cu, width = 0.2, from = [-2.57, 7.8], to = [-2.57, 9.4] }
    track DRV_ENABLE = { layer = B.Cu, width = 0.2, from = [-2.57, 9.4], to = [-2.25, 9.72] }
    track DRV_ENABLE = { layer = B.Cu, width = 0.2, from = [-2.25, 9.72], to = [-2.25, 9.55] }
    track DRV_ENABLE = { layer = F.Cu, width = 0.2, from = [11.83, -6.92], to = [12.63, -6.92] }
    track DRV_ENABLE = { layer = B.Cu, width = 0.2, from = [3.19, -3.72], to = [3.19, -5.32] }
    track DRV_ENABLE = { layer = B.Cu, width = 0.2, from = [12.63, -6.92], to = [3.19, -5.32] }
    track ADC_BUS = { layer = F.Cu, width = 0.24, from = [-26.825, 5], to = [-26.825, 8.65] }
    track ADC_BUS = { layer = F.Cu, width = 0.24, from = [-26.825, 8.65], to = [-28.175, 10] }
    track ADC_BUS = { layer = F.Cu, width = 0.24, from = [-23.175, 5], to = [-21.825, 5] }
    track ADC_BUS = { layer = F.Cu, width = 0.16, from = [44.7, -4.27], to = [45.178354, -3.115151] }
    track ADC_BUS = { layer = F.Cu, width = 0.16, from = [22.825, -11.95], to = [23.178553, -12.303553] }
    track ADC_BUS = { layer = In3.Cu, width = 0.24, from = [45.178354, -3.115151], to = [23.178553, -3.115151] }
    track ADC_BUS = { layer = In3.Cu, width = 0.24, from = [23.178553, -3.115151], to = [23.178553, -12.303553] }
    track ADC_BUS = { layer = F.Cu, width = 0.16, from = [22.825, -11.95], to = [22.325, -11.95] }
    track ADC_BUS = { layer = In3.Cu, width = 0.24, from = [-21.825, 5], to = [-4.875, -11.95] }
    track ADC_BUS = { layer = In3.Cu, width = 0.24, from = [-4.875, -11.95], to = [22.325, -11.95] }
    track ADC_BUS = { layer = F.Cu, width = 0.25, from = [-28.175, 10], to = [-21.825, 10] }
    track ADC_BUS = { layer = F.Cu, width = 0.25, from = [-21.825, 10], to = [-21.825, 5] }
    track ADC_TPCB = { layer = F.Cu, width = 0.24, from = [34.825, 5], to = [33, 3.175] }
    track ADC_TPCB = { layer = F.Cu, width = 0.24, from = [33, 3.175], to = [30, 3.175] }
    track ADC_TPCB = { layer = F.Cu, width = 0.16, from = [47.24, -4.27], to = [48.394849, -3.791646] }
    track ADC_TPCB = { layer = In3.Cu, width = 0.24, from = [48.394849, -3.791646], to = [48.394849, 5] }
    track ADC_TPCB = { layer = In3.Cu, width = 0.24, from = [48.394849, 5], to = [34.825, 5] }
    track ADC_TPCB = { layer = F.Cu, width = 0.25, from = [48.394849, -3.791646], to = [48.394849, 5.780151] }
    track ADC_TPCB = { layer = F.Cu, width = 0.25, from = [48.394849, 5.780151], to = [32.175, 22] }
    track ADC_TMOTOR = { layer = F.Cu, width = 0.24, from = [32.825, -11], to = [49.78, -11] }
    track ADC_TMOTOR = { layer = F.Cu, width = 0.24, from = [49.78, -11], to = [49.78, -4.27] }
    track ADC_TMOTOR = { layer = In4.Cu, width = 0.24, from = [33.175, 2], to = [33.175, -10.65] }
    track ADC_TMOTOR = { layer = In4.Cu, width = 0.24, from = [33.175, -10.65], to = [32.825, -11] }
    track OC_HI = { layer = F.Cu, width = 0.24, from = [34.175, 11], to = [33.825, 11] }
    track OC_HI = { layer = F.Cu, width = 0.24, from = [33.825, 11], to = [31, 8.175] }
    track OC_HI = { layer = F.Cu, width = 0.16, from = [22.825, -11.3], to = [22.025, -11.3] }
    track OC_HI = { layer = In3.Cu, width = 0.24, from = [17.175, -10.65], to = [22.025, -11.3] }
    track OC_HI = { layer = F.Cu, width = 0.16, from = [17.175, -10.65], to = [18.175, -10.65] }
    track OC_HI = { layer = In3.Cu, width = 0.24, from = [20.825, 2.7], to = [18.175, 0.05] }
    track OC_HI = { layer = In3.Cu, width = 0.24, from = [18.175, 0.05], to = [18.175, -10.65] }
    track OC_HI = { layer = In3.Cu, width = 0.25, from = [31, 8.175], to = [25.525, 2.7] }
    track OC_HI = { layer = In3.Cu, width = 0.25, from = [25.525, 2.7], to = [20.825, 2.7] }
    track OC_HI = { layer = In2.Cu, width = 0.2, from = [3.825, 23], to = [31, 23] }
    track OC_HI = { layer = In2.Cu, width = 0.2, from = [31, 8.175], to = [31, 23] }
    track OC_LO = { layer = F.Cu, width = 0.24, from = [32.175, 18], to = [32.175, 14.35] }
    track OC_LO = { layer = F.Cu, width = 0.24, from = [32.175, 14.35], to = [31, 13.175] }
    track OC_LO = { layer = F.Cu, width = 0.24, from = [32.175, 14.35], to = [32.475, 14.35] }
    track OC_LO = { layer = F.Cu, width = 0.24, from = [32.475, 14.35], to = [35.825, 11] }
    track OC_LO = { layer = F.Cu, width = 0.16, from = [15.175, 2.7], to = [15.675, 2.7] }
    track OC_LO = { layer = F.Cu, width = 0.16, from = [20.825, 3.35], to = [16.901859, 2.569639] }
    track OC_LO = { layer = F.Cu, width = 0.16, from = [15.175, 2.7], to = [14.675, 2.7] }
    track OC_LO = { layer = F.Cu, width = 0.16, from = [17.175, -11.3], to = [15.605744, -10.987855] }
    track OC_LO = { layer = In3.Cu, width = 0.24, from = [15.605744, 1.769256], to = [15.605744, -10.987855] }
    track OC_LO = { layer = F.Cu, width = 0.16, from = [20.825, 3.35], to = [20.325, 3.35] }
    track OC_LO = { layer = In3.Cu, width = 0.24, from = [31, 13.175], to = [20.325, 3.35] }
    track OC_LO = { layer = F.Cu, width = 0.25, from = [16.901859, 2.569639], to = [15.805361, 2.569639] }
    track OC_LO = { layer = F.Cu, width = 0.25, from = [15.805361, 2.569639], to = [15.675, 2.7] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [31, 13.175], to = [29.95, 12.125] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [29.95, 12.125], to = [28.55, 12.125] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [28.55, 12.125], to = [21.2, 4.775] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [21.2, 4.775], to = [21.2, 4.075] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [21.2, 4.075], to = [20.325, 3.35] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [15.605744, -10.987855], to = [15.605744, -8.187855] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [15.605744, -8.187855], to = [12.805744, -5.387855] }
    track OC_LO = { layer = In4.Cu, width = 0.25, from = [12.805744, -3.987855], to = [12.805744, -1.187855] }
    track OC_LO = { layer = In4.Cu, width = 0.25, from = [12.805744, -1.187855], to = [13.855744, -0.137855] }
    track OC_LO = { layer = In4.Cu, width = 0.25, from = [13.855744, -0.137855], to = [14.905744, -0.137855] }
    track OC_LO = { layer = In4.Cu, width = 0.25, from = [14.905744, -0.137855], to = [15.255744, -0.487855] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [15.255744, -0.487855], to = [15.255744, -0.137855] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [15.255744, -0.137855], to = [18.755744, 3.362145] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [18.755744, 3.362145], to = [20.155744, 3.362145] }
    track OC_LO = { layer = In3.Cu, width = 0.25, from = [20.155744, 3.362145], to = [20.325, 3.35] }
    track OC_LO = { layer = In3.Cu, width = 0.2, from = [31, 13.175], to = [35.825, 13.175] }
    track OC_LO = { layer = F.Cu, width = 0.2, from = [35.825, 11], to = [35.825, 13.175] }
    track ADC_U = { layer = In3.Cu, width = 0.24, from = [-1.825, -6], to = [-8.175, -6] }
    track ADC_U = { layer = In3.Cu, width = 0.24, from = [-8.175, -6], to = [-14.175, 0] }
    track ADC_U = { layer = In4.Cu, width = 0.24, from = [-1.825, -6], to = [-1.825, -13.135] }
    track ADC_U = { layer = In4.Cu, width = 0.24, from = [-1.825, -13.135], to = [37.08, -13.135] }
    track ADC_U = { layer = In4.Cu, width = 0.24, from = [37.08, -13.135], to = [37.08, -4.27] }
    track ADC_U = { layer = In3.Cu, width = 0.2, from = [-8.175, -6], to = [-7.425, -7.299038] }
    track ADC_U = { layer = F.Cu, width = 0.2, from = [-14.175, 0], to = [-10.8, -7.299038] }
    track ADC_U = { layer = F.Cu, width = 0.2, from = [-7.425, -7.299038], to = [-10.8, -7.299038] }
    track ADC_V = { layer = F.Cu, width = 0.24, from = [38.35, -3], to = [39.62, -4.27] }
    track ADC_V = { layer = F.Cu, width = 0.16, from = [-14.175, -3], to = [-13.609315, -2.434315] }
    track ADC_V = { layer = In4.Cu, width = 0.25, from = [39.62, -4.27], to = [39.62, -8.12] }
    track ADC_V = { layer = In4.Cu, width = 0.25, from = [39.62, -8.12], to = [38.22, -9.52] }
    track ADC_V = { layer = In4.Cu, width = 0.25, from = [38.22, -9.52], to = [37.87, -9.52] }
    track ADC_V = { layer = In3.Cu, width = 0.25, from = [37.87, -9.52], to = [37.17, -10.22] }
    track ADC_V = { layer = In3.Cu, width = 0.25, from = [37.17, -10.22], to = [35.07, -10.22] }
    track ADC_V = { layer = B.Cu, width = 0.25, from = [35.07, -10.22], to = [32.97, -12.32] }
    track ADC_V = { layer = B.Cu, width = 0.25, from = [32.97, -12.32], to = [25.97, -12.32] }
    track ADC_V = { layer = In3.Cu, width = 0.25, from = [25.97, -12.32], to = [24.92, -13.37] }
    track ADC_V = { layer = In3.Cu, width = 0.25, from = [24.92, -13.37], to = [10.57, -13.37] }
    track ADC_V = { layer = In3.Cu, width = 0.25, from = [10.57, -13.37], to = [10.22, -13.02] }
    track ADC_V = { layer = In3.Cu, width = 0.25, from = [10.22, -13.02], to = [0.77, -13.02] }
    track ADC_V = { layer = In3.Cu, width = 0.25, from = [0.77, -13.02], to = [-1.33, -15.12] }
    track ADC_V = { layer = In3.Cu, width = 0.25, from = [-1.33, -15.12], to = [-6.93, -15.12] }
    track ADC_V = { layer = In3.Cu, width = 0.25, from = [-6.93, -15.12], to = [-9.38, -12.67] }
    track ADC_V = { layer = F.Cu, width = 0.25, from = [-9.38, -12.67], to = [-13.58, -8.47] }
    track ADC_V = { layer = F.Cu, width = 0.25, from = [-13.58, -8.47], to = [-13.58, -3.22] }
    track ADC_V = { layer = F.Cu, width = 0.25, from = [-13.58, -3.22], to = [-13.609315, -2.434315] }
    track ADC_V = { layer = F.Cu, width = 0.2, from = [-13.609315, -2.434315], to = [-17.825, -0.434315] }
    track ADC_V = { layer = F.Cu, width = 0.2, from = [-14.825, 4], to = [-17.825, -0.434315] }
    track ADC_W = { layer = F.Cu, width = 0.24, from = [-14.175, 10], to = [-14.175, 7.65] }
    track ADC_W = { layer = F.Cu, width = 0.24, from = [-14.175, 7.65], to = [-14.825, 7] }
    track ADC_W = { layer = F.Cu, width = 0.16, from = [42.16, -4.27], to = [43.314849, -3.791646] }
    track ADC_W = { layer = F.Cu, width = 0.16, from = [-14.175, 7.65], to = [-14.528553, 7.296447] }
    track ADC_W = { layer = In4.Cu, width = 0.24, from = [43.314849, -3.791646], to = [43.314849, 17.7524] }
    track ADC_W = { layer = In4.Cu, width = 0.24, from = [43.314849, 17.7524], to = [-14.528553, 17.7524] }
    track ADC_W = { layer = In4.Cu, width = 0.24, from = [-14.528553, 17.7524], to = [-14.528553, 7.296447] }
    track ENC_nCS = { layer = F.Cu, width = 0.16, from = [32, -1.73], to = [30.845151, -1.251646] }
    track ENC_nCS = { layer = F.Cu, width = 0.16, from = [32.825, -8], to = [32.471447, -8.353553] }
    track ENC_nCS = { layer = In4.Cu, width = 0.24, from = [30.845151, -1.251646], to = [30.845151, -6.727257] }
    track ENC_nCS = { layer = In4.Cu, width = 0.24, from = [30.845151, -6.727257], to = [32.471447, -8.353553] }
    track ENC_nCS = { layer = F.Cu, width = 0.16, from = [50.35, -18], to = [50.828354, -16.845151] }
    track ENC_nCS = { layer = F.Cu, width = 0.16, from = [32.825, -8], to = [32.442317, -8.92388] }
    track ENC_nCS = { layer = In3.Cu, width = 0.24, from = [50.828354, -16.845151], to = [40.363588, -16.845151] }
    track ENC_nCS = { layer = In3.Cu, width = 0.24, from = [40.363588, -16.845151], to = [32.442317, -8.92388] }
    track ARM_CMD = { layer = In3.Cu, width = 0.24, from = [38.73, -13], to = [38.73, -8.46] }
    track ARM_CMD = { layer = In3.Cu, width = 0.24, from = [38.73, -8.46], to = [34.54, -4.27] }
    track ENC_CLK = { layer = F.Cu, width = 0.24, from = [20.825, -15], to = [39.73, -15] }
    track ENC_CLK = { layer = F.Cu, width = 0.24, from = [39.73, -15], to = [42.73, -18] }
    track ENC_MOSI = { layer = F.Cu, width = 0.16, from = [24.825, -18], to = [24.346646, -19.154849] }
    track ENC_MOSI = { layer = In3.Cu, width = 0.24, from = [45.27, -18], to = [44.115151, -19.154849] }
    track ENC_MOSI = { layer = F.Cu, width = 0.24, from = [44.115151, -19.154849], to = [45.27, -18] }
    track ENC_MOSI = { layer = In4.Cu, width = 0.24, from = [24.346646, -19.154849], to = [44.115151, -19.154849] }
    track ENC_MOSI = { layer = In4.Cu, width = 0.24, from = [44.115151, -19.154849], to = [45.27, -18] }
    track ENC_MISO = { layer = F.Cu, width = 0.16, from = [47.81, -18], to = [47.331646, -19.154849] }
    track ENC_MISO = { layer = F.Cu, width = 0.16, from = [34.175, 8], to = [33.821447, 7.646447] }
    track ENC_MISO = { layer = In2.Cu, width = 0.24, from = [47.331646, -19.154849], to = [56.576546, -19.154849] }
    track ENC_MISO = { layer = In2.Cu, width = 0.24, from = [56.576546, -19.154849], to = [56.576546, 7.646447] }
    track ENC_MISO = { layer = In2.Cu, width = 0.24, from = [56.576546, 7.646447], to = [33.821447, 7.646447] }
    track MOTOR_T = { layer = F.Cu, width = 0.16, from = [37.825, -8], to = [37.633658, -8.46194] }
    track MOTOR_T = { layer = In2.Cu, width = 0.24, from = [37.633658, -8.46194], to = [31.175, -11] }
    track MOTOR_T = { layer = F.Cu, width = 0.16, from = [41.73, -22], to = [42.208354, -20.845151] }
    track MOTOR_T = { layer = F.Cu, width = 0.16, from = [37.825, -8], to = [38.74888, -7.617317] }
    track MOTOR_T = { layer = In3.Cu, width = 0.24, from = [42.208354, -20.845151], to = [56.478617, -20.845151] }
    track MOTOR_T = { layer = In3.Cu, width = 0.24, from = [56.478617, -20.845151], to = [56.478617, -7.617317] }
    track MOTOR_T = { layer = In3.Cu, width = 0.24, from = [56.478617, -7.617317], to = [38.74888, -7.617317] }
    track BLEEDMID = { layer = In3.Cu, width = 0.24, from = [-31.175, 14], to = [-35.825, 11] }
    track PWM_UH = { layer = F.Cu, width = 0.16, from = [16.76, -4.27], to = [16.281646, -5.424849] }
    track PWM_UH = { layer = In4.Cu, width = 0.23, from = [16.281646, -5.424849], to = [-1.75, -5.424849] }
    track PWM_UH = { layer = In4.Cu, width = 0.23, from = [-1.75, -5.424849], to = [-1.75, 8.92] }
    track PWM_VH = { layer = F.Cu, width = 0.16, from = [19.3, -4.27], to = [20.454849, -3.791646] }
    track PWM_VH = { layer = In4.Cu, width = 0.23, from = [20.454849, -3.791646], to = [20.454849, 1.564177] }
    track PWM_VH = { layer = In4.Cu, width = 0.23, from = [20.454849, 1.564177], to = [-0.75, 1.564177] }
    track PWM_VH = { layer = In4.Cu, width = 0.23, from = [-0.75, 1.564177], to = [-0.75, 8.92] }
    track PWM_WH = { layer = F.Cu, width = 0.16, from = [21.84, -4.27], to = [20.072233, -6.037767] }
    track PWM_WH = { layer = In2.Cu, width = 0.23, from = [20.072233, -6.037767], to = [0.25, -6.037767] }
    track PWM_WH = { layer = In2.Cu, width = 0.23, from = [0.25, -6.037767], to = [0.25, 8.92] }
    track V3V3 = { layer = B.Cu, width = 0.2, from = [12.42, -4.43], to = [12.42, -4.88] }
    track V3V3 = { layer = B.Cu, width = 0.2, from = [12.42, -4.88], to = [15.57, -8.03] }
    track nFAULT = { layer = In4.Cu, width = 0.2, from = [10.11306, -9.608658], to = [11.86306, -7.858658] }
    track nFAULT = { layer = In4.Cu, width = 0.2, from = [11.86306, -7.858658], to = [22.36306, -7.858658] }
    track V3V3 = { layer = F.Cu, width = 0.18, from = [0.825, 23], to = [1.51782, 23.4] }
    track V3V3 = { layer = In2.Cu, width = 0.18, from = [12.723037, 5.137726], to = [11.673037, 5.487726] }
    track V3V3 = { layer = B.Cu, width = 0.18, from = [11.673037, 5.487726], to = [8.173037, 9.687726] }
    track V3V3 = { layer = B.Cu, width = 0.18, from = [8.173037, 17.387726], to = [1.51782, 23.4] }
    track SPI_CLK = { layer = In2.Cu, width = 0.18, from = [4.022912, -10.256137], to = [1.522912, -10.256137] }
    track SPI_CLK = { layer = In4.Cu, width = 0.18, from = [-3.45, 11.25], to = [-2.2, 7.05] }
    track SPI_CLK = { layer = In4.Cu, width = 0.18, from = [-2.2, 7.05], to = [-2.2, -2.05] }
    track SPI_CLK = { layer = In4.Cu, width = 0.18, from = [-2.2, -2.05], to = [-2.55, -2.4] }
    track SPI_CLK = { layer = In2.Cu, width = 0.18, from = [-2.55, -2.4], to = [1.522912, -10.256137] }
    track SPI_MOSI = { layer = F.Cu, width = 0.18, from = [12.82, -2.37], to = [13.815929, -2.945] }
    track SPI_MOSI = { layer = B.Cu, width = 0.18, from = [13.14, -10.69], to = [17.02, -10.11] }
    track SPI_MOSI = { layer = B.Cu, width = 0.18, from = [17.02, -10.11], to = [17.72, -9.41] }
    track SPI_MOSI = { layer = B.Cu, width = 0.18, from = [17.72, -9.41], to = [15.62, -7.31] }
    track SPI_MOSI = { layer = B.Cu, width = 0.18, from = [15.62, -7.31], to = [15.62, -3.46] }
    track SPI_MOSI = { layer = B.Cu, width = 0.18, from = [15.62, -3.46], to = [15.27, -3.11] }
    track SPI_MOSI = { layer = B.Cu, width = 0.18, from = [15.27, -3.11], to = [13.815929, -2.945] }
    track DRV_nCS = { layer = In4.Cu, width = 0.18, from = [-10.95338, 10.137707], to = [-9.9, 10.05] }
    track DRV_nCS = { layer = In4.Cu, width = 0.18, from = [-9.9, 10.05], to = [-9.55, 9.35] }
    track DRV_nCS = { layer = In4.Cu, width = 0.18, from = [-9.55, 9.35], to = [-9.9, -2.55] }
    track DRV_nCS = { layer = In4.Cu, width = 0.18, from = [-9.9, -2.55], to = [-2.2, -10.25] }
    track DRV_nCS = { layer = In4.Cu, width = 0.18, from = [-2.2, -10.25], to = [-2.2, -13.4] }
    track DRV_nCS = { layer = In4.Cu, width = 0.18, from = [-2.2, -13.4], to = [-1.85, -13.75] }
    track DRV_nCS = { layer = In4.Cu, width = 0.18, from = [-1.85, -13.75], to = [6.9, -15.5] }
    track DRV_nCS = { layer = In4.Cu, width = 0.18, from = [6.9, -15.5], to = [14.471447, -15.353553] }
    track PWM_UL = { layer = In3.Cu, width = 0.18, from = [9.72, 4.67], to = [10.41282, 4.27] }
    track PWM_UL = { layer = B.Cu, width = 0.18, from = [15.8, -1.41], to = [16.2, -0.71718] }
    track PWM_UL = { layer = In2.Cu, width = 0.18, from = [10.41282, 4.27], to = [11.82, -4.78] }
    track PWM_UL = { layer = In2.Cu, width = 0.18, from = [11.82, -4.78], to = [12.52, -5.48] }
    track PWM_UL = { layer = In2.Cu, width = 0.18, from = [12.52, -5.48], to = [15.32, -5.48] }
    track PWM_UL = { layer = In2.Cu, width = 0.18, from = [15.32, -5.48], to = [16.2, -0.71718] }
    track DIVMID = { layer = F.Cu, width = 0.18, from = [-22.175, 15], to = [-20.175, 15] }
    track DIVMID = { layer = In2.Cu, width = 0.18, from = [-29.825, 10], to = [-25.275, 14.2] }
    track DIVMID = { layer = In2.Cu, width = 0.18, from = [-25.275, 14.2], to = [-20.175, 15] }
    track SENSE_U = { layer = F.Cu, width = 0.18, from = [-13.421447, 2.403553], to = [-11.421447, 2.403553] }
    track SENSE_U = { layer = In3.Cu, width = 0.18, from = [6.749413, 16.790061], to = [7.05, 19.5] }
    track SENSE_U = { layer = In2.Cu, width = 0.18, from = [7.05, 19.5], to = [-5.55, 18.8] }
    track SENSE_U = { layer = In2.Cu, width = 0.18, from = [-5.55, 18.8], to = [-5.9, 18.45] }
    track SENSE_U = { layer = In2.Cu, width = 0.18, from = [-5.9, 18.45], to = [-6.25, 12.5] }
    track SENSE_U = { layer = In2.Cu, width = 0.18, from = [-6.25, 12.5], to = [-7.65, 11.1] }
    track SENSE_U = { layer = In2.Cu, width = 0.18, from = [-7.65, 11.1], to = [-9.05, 9] }
    track SENSE_U = { layer = In2.Cu, width = 0.18, from = [-9.05, 9], to = [-11.421447, 2.403553] }
    track SENSE_W = { layer = F.Cu, width = 0.18, from = [-15.825, 10], to = [-15.825, 9.2] }
    track SENSE_W = { layer = In2.Cu, width = 0.18, from = [12.175, -10], to = [11.125, -9.65] }
    track SENSE_W = { layer = In2.Cu, width = 0.18, from = [11.125, -9.65], to = [9.025, -11.05] }
    track SENSE_W = { layer = In2.Cu, width = 0.18, from = [9.025, -11.05], to = [1.325, -11.05] }
    track SENSE_W = { layer = In2.Cu, width = 0.18, from = [1.325, -11.05], to = [-9.525, -2.65] }
    track SENSE_W = { layer = In2.Cu, width = 0.18, from = [-9.525, -2.65], to = [-10.925, -1.25] }
    track SENSE_W = { layer = In2.Cu, width = 0.18, from = [-10.925, -1.25], to = [-11.275, 0.85] }
    track SENSE_W = { layer = B.Cu, width = 0.18, from = [-11.275, 0.85], to = [-14.775, 6.45] }
    track SENSE_W = { layer = B.Cu, width = 0.18, from = [-14.775, 6.45], to = [-15.825, 9.2] }
    track V3V3 = { layer = F.Cu, width = 0.18, from = [22.825, -10], to = [20.825, -10] }
    track V3V3 = { layer = F.Cu, width = 0.18, from = [13.175, -15], to = [13.525, -14.65] }
    track V3V3 = { layer = In2.Cu, width = 0.18, from = [13.525, -14.65], to = [20.825, -10] }
    track SPI_MOSI = { layer = B.Cu, width = 0.18, from = [-11.69981, 11.75], to = [-9.55, 9.65] }
    track SPI_MOSI = { layer = B.Cu, width = 0.18, from = [-9.55, 9.65], to = [-10.25, 4.05] }
    track SPI_MOSI = { layer = In4.Cu, width = 0.18, from = [-10.25, 4.05], to = [-11.3, -9.95] }
    track SPI_MOSI = { layer = B.Cu, width = 0.18, from = [-11.3, -9.95], to = [-11.69981, -11.149619] }
    track SENSE_U = { layer = F.Cu, width = 0.18, from = [15.175, 2.05], to = [18.499018, 2.143863] }
    track SENSE_U = { layer = In4.Cu, width = 0.18, from = [18.499018, 2.143863], to = [13.949018, 7.043863] }
    track SENSE_U = { layer = In4.Cu, width = 0.18, from = [13.949018, 7.043863], to = [14.299018, 7.743863] }
    track SENSE_U = { layer = In2.Cu, width = 0.18, from = [14.299018, 7.743863], to = [13.949018, 7.393863] }
    track SENSE_U = { layer = In2.Cu, width = 0.18, from = [13.949018, 7.393863], to = [13.949018, 4.243863] }
    track V3V3 = { layer = B.Cu, width = 0.18, from = [9.025, 14.1], to = [8.173037, 17.387726] }
    track V3V3 = { layer = B.Cu, width = 0.18, from = [-6.262742, 15.932742], to = [-7.062742, 15.932742] }
    track V3V3 = { layer = F.Cu, width = 0.18, from = [-7.062742, 15.932742], to = [-6.262742, 20.437742] }
    track V3V3 = { layer = F.Cu, width = 0.18, from = [12.723037, 5.137726], to = [11.673037, 5.487726] }
    track DRV_VL = { layer = F.Cu, width = 0.2, from = [21.46, 14.675], to = [19.61, 14.075] }
    track KS_U_P = { layer = In4.Cu, width = 0.2, from = [3.45, 14.75], to = [-1.75, 15.55] }
    track KS_U_P = { layer = In4.Cu, width = 0.2, from = [-1.75, 15.55], to = [-2.95, 16.75] }
    track KS_U_P = { layer = In4.Cu, width = 0.2, from = [-2.95, 16.75], to = [-3.35, 16.35] }
    track KS_U_P = { layer = In4.Cu, width = 0.2, from = [-3.35, 16.35], to = [-5.75, 16.75] }
    track KS_U_P = { layer = In4.Cu, width = 0.2, from = [-5.75, 16.75], to = [-12.15, 15.55] }
    track KS_U_P = { layer = In4.Cu, width = 0.2, from = [-12.15, 15.55], to = [-12.93, 15.125] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [1.75, 17.08], to = [1.35, 22.68] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [1.35, 22.68], to = [0.95, 23.08] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [0.95, 23.08], to = [0.95, 23.88] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [0.95, 23.88], to = [1.35, 24.28] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [1.35, 24.28], to = [6.15, 20.28] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [6.15, 20.28], to = [7.75, 19.88] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [7.75, 19.88], to = [8.15, 18.28] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [8.15, 18.28], to = [10.95, 15.08] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [10.95, 15.08], to = [19.75, 13.48] }
    track KS_V_P = { layer = B.Cu, width = 0.2, from = [19.75, 13.48], to = [21.39, 13.555] }
    track KS_V_N = { layer = In4.Cu, width = 0.18, from = [2.25, 16.45], to = [7.05, 16.25] }
    track KS_V_N = { layer = In4.Cu, width = 0.18, from = [7.05, 16.25], to = [9.85, 16.25] }
    track KS_V_N = { layer = In4.Cu, width = 0.18, from = [9.85, 16.25], to = [10.25, 15.45] }
    track KS_V_N = { layer = In4.Cu, width = 0.18, from = [10.25, 15.45], to = [9.65, 12.45] }
    track KS_V_N = { layer = In4.Cu, width = 0.18, from = [9.65, 12.45], to = [9.45, 12.25] }
    track KS_V_N = { layer = B.Cu, width = 0.18, from = [9.45, 12.25], to = [11.25, 11.45] }
    track KS_V_N = { layer = B.Cu, width = 0.18, from = [11.25, 11.45], to = [19.45, 11.05] }
    track KS_V_N = { layer = B.Cu, width = 0.18, from = [19.45, 11.05], to = [24.74, 10.845] }
    track KS_W_P = { layer = In3.Cu, width = 0.18, from = [-1.75, 16.45], to = [-2.95, 10.05] }
    track KS_W_P = { layer = In3.Cu, width = 0.18, from = [-2.95, 10.05], to = [-2.75, 9.25] }
    track KS_W_P = { layer = In3.Cu, width = 0.18, from = [-2.75, 9.25], to = [-0.95, 7.25] }
    track KS_W_P = { layer = In3.Cu, width = 0.18, from = [-0.95, 7.25], to = [2.45, 3.85] }
    track KS_W_P = { layer = In2.Cu, width = 0.18, from = [2.45, 3.85], to = [6.45, 2.65] }
    track KS_W_P = { layer = In2.Cu, width = 0.18, from = [6.45, 2.65], to = [8.45, 2.65] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [8.45, 2.65], to = [9.25, 0.45] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [9.25, 0.45], to = [13.05, -4.35] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [13.05, -4.35], to = [13.05, -5.15] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [13.05, -5.15], to = [13.45, -5.55] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [13.45, -5.55], to = [15.25, -5.35] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [15.25, -5.35], to = [15.45, -4.95] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [15.45, -4.95], to = [15.65, -3.75] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [15.65, -3.75], to = [16.25, -3.15] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [16.25, -3.15], to = [17.65, -2.55] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [17.65, -2.55], to = [18.05, -1.75] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [18.05, -1.75], to = [17.45, -0.75] }
    track KS_W_P = { layer = F.Cu, width = 0.18, from = [17.45, -0.75], to = [16.85, -0.35] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [16.85, -0.35], to = [17.85, -1.15] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [17.85, -1.15], to = [18.05, -4.35] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [18.05, -4.35], to = [17.65, -4.95] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [17.65, -4.95], to = [16.05, -6.35] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [16.05, -6.35], to = [12.45, -6.35] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [12.45, -6.35], to = [9.45, -9.55] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [9.45, -9.55], to = [9.65, -9.95] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [9.65, -9.95], to = [9.85, -10.15] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [9.85, -10.15], to = [10.85, -10.15] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [10.85, -10.15], to = [12.25, -9.35] }
    track KS_W_P = { layer = In4.Cu, width = 0.18, from = [12.25, -9.35], to = [13.51, -8.865] }
    track SENSE_V = { layer = F.Cu, width = 0.16, from = [20.825, 4], to = [21.699018, 3.793863] }
    track SENSE_V = { layer = F.Cu, width = 0.16, from = [21.699018, 3.793863], to = [21.999018, 3.493863] }
    track SENSE_V = { layer = F.Cu, width = 0.16, from = [21.999018, 3.493863], to = [21.820929, 1.475] }
    track PWM_WL = { layer = In2.Cu, width = 0.16, from = [0.75, 9.55], to = [1.71, 10.15] }
    track PWM_WL = { layer = In2.Cu, width = 0.16, from = [1.71, 10.15], to = [2.19, 9.91] }
    track PWM_WL = { layer = In2.Cu, width = 0.16, from = [2.19, 9.91], to = [2.79, 9.19] }
    track PWM_WL = { layer = In2.Cu, width = 0.16, from = [2.79, 9.19], to = [2.79, 8.71] }
    track PWM_WL = { layer = In2.Cu, width = 0.16, from = [2.79, 8.71], to = [1.83, 3.79] }
    track PWM_WL = { layer = In2.Cu, width = 0.16, from = [1.83, 3.79], to = [2.19, 3.31] }
    track PWM_WL = { layer = In2.Cu, width = 0.16, from = [2.19, 3.31], to = [7.35, 0.19] }
    track PWM_WL = { layer = In4.Cu, width = 0.16, from = [7.35, 0.19], to = [8.07, 0.55] }
    track PWM_WL = { layer = In4.Cu, width = 0.16, from = [8.07, 0.55], to = [9.15, 0.55] }
    track PWM_WL = { layer = In4.Cu, width = 0.16, from = [9.15, 0.55], to = [9.51, 0.19] }
    track PWM_WL = { layer = In4.Cu, width = 0.16, from = [9.51, 0.19], to = [16.83, 0.31] }
    track PWM_WL = { layer = In4.Cu, width = 0.16, from = [16.83, 0.31], to = [19.83, -0.53] }
    track PWM_WL = { layer = F.Cu, width = 0.16, from = [19.83, -0.53], to = [21.84, -1.73] }
    track KS_U_N = { layer = F.Cu, width = 0.200, from = [-13.9600, 11.9450], to = [-13.4900, 11.4750] }
    via KS_U_N = { at = [-13.4900, 11.4750], size = 0.55, drill = 0.25 }
    track KS_U_N = { layer = F.Cu, width = 0.150, from = [2.90000, 15.25000], to = [4.08000, 15.25000] }
    track KS_W_N = { layer = F.Cu, width = 0.18, from = [-2.25, 17.08], to = [-1.05, 20.38] }
    track KS_W_N = { layer = F.Cu, width = 0.18, from = [-1.05, 20.38], to = [-0.45, 20.98] }
    track KS_W_N = { layer = F.Cu, width = 0.18, from = [-0.45, 20.98], to = [1.35, 21.58] }
    track KS_W_N = { layer = F.Cu, width = 0.18, from = [1.35, 21.58], to = [4.65, 21.58] }
    track KS_W_N = { layer = F.Cu, width = 0.18, from = [4.65, 21.58], to = [6.75, 20.68] }
    track KS_W_N = { layer = In3.Cu, width = 0.18, from = [6.75, 20.68], to = [7.65, 19.78] }
    track KS_W_N = { layer = In3.Cu, width = 0.18, from = [7.65, 19.78], to = [8.25, 18.58] }
    track KS_W_N = { layer = In3.Cu, width = 0.18, from = [8.25, 18.58], to = [15.15, 12.88] }
    track KS_W_N = { layer = In3.Cu, width = 0.18, from = [15.15, 12.88], to = [16.35, 12.88] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [16.35, 12.88], to = [17.25, 12.28] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [17.25, 12.28], to = [22.95, 4.18] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [22.95, 4.18], to = [25.65, -1.82] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [25.65, -1.82], to = [25.65, -4.52] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [25.65, -4.52], to = [22.65, -8.42] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [22.65, -8.42], to = [15.75, -8.42] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [15.75, -8.42], to = [13.35, -9.62] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [13.35, -9.62], to = [12.45, -10.52] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [12.45, -10.52], to = [11.85, -10.52] }
    track KS_W_N = { layer = In4.Cu, width = 0.18, from = [11.85, -10.52], to = [11.54, -10.385] }
    track KS_U_N = { layer = In2.Cu, width = 0.18, from = [4.08, 15.25], to = [6.48, 14.35] }
    track KS_U_N = { layer = In2.Cu, width = 0.18, from = [6.48, 14.35], to = [11.28, 13.45] }
    track KS_U_N = { layer = In2.Cu, width = 0.18, from = [11.28, 13.45], to = [13.08, 13.45] }
    track KS_U_N = { layer = B.Cu, width = 0.18, from = [13.08, 13.45], to = [17.28, 13.45] }
    track KS_U_N = { layer = B.Cu, width = 0.18, from = [17.28, 13.45], to = [17.88, 12.85] }
    track KS_U_N = { layer = F.Cu, width = 0.18, from = [17.88, 12.85], to = [14.28, 16.15] }
    track KS_U_N = { layer = F.Cu, width = 0.18, from = [14.28, 16.15], to = [11.28, 17.05] }
    track KS_U_N = { layer = F.Cu, width = 0.18, from = [11.28, 17.05], to = [10.68, 18.55] }
    track KS_U_N = { layer = F.Cu, width = 0.18, from = [10.68, 18.55], to = [10.68, 21.55] }
    track KS_U_N = { layer = F.Cu, width = 0.18, from = [10.68, 21.55], to = [4.98, 24.85] }
    track KS_U_N = { layer = F.Cu, width = 0.18, from = [4.98, 24.85], to = [1.08, 23.95] }
    track KS_U_N = { layer = F.Cu, width = 0.18, from = [1.08, 23.95], to = [-6.12, 21.25] }
    track KS_U_N = { layer = In2.Cu, width = 0.18, from = [-6.12, 21.25], to = [-8.22, 19.45] }
    track KS_U_N = { layer = In2.Cu, width = 0.18, from = [-8.22, 19.45], to = [-8.22, 19.15] }
    track KS_U_N = { layer = In2.Cu, width = 0.18, from = [-8.22, 19.15], to = [-9.12, 18.25] }
    track KS_U_N = { layer = In2.Cu, width = 0.18, from = [-9.12, 18.25], to = [-15.42, 15.55] }
    track KS_U_N = { layer = In2.Cu, width = 0.18, from = [-15.42, 15.55], to = [-15.72, 14.95] }
    track KS_U_N = { layer = In2.Cu, width = 0.18, from = [-15.72, 14.95], to = [-13.49, 11.475] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [1.25, 16.45], to = [1.25, 17.45] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [1.25, 17.45], to = [2, 17.7] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [2, 17.7], to = [3.75, 16.45] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [3.75, 16.45], to = [4.25, 16.45] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [4.25, 16.45], to = [5, 17.45] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [5, 17.45], to = [5, 19.2] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [5, 19.2], to = [5.5, 19.45] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [5.5, 19.45], to = [5.75, 19.45] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [5.75, 19.45], to = [7.5, 17.2] }
    track DRV_VL = { layer = F.Cu, width = 0.15, from = [7.5, 17.2], to = [7.25, 12.7] }
    track DRV_VL = { layer = In4.Cu, width = 0.15, from = [7.25, 12.7], to = [9.25, 11.7] }
    track DRV_VL = { layer = In4.Cu, width = 0.15, from = [9.25, 11.7], to = [9.75, 11.7] }
    track DRV_VL = { layer = In4.Cu, width = 0.15, from = [9.75, 11.7], to = [11, 13.45] }
    track DRV_VL = { layer = In4.Cu, width = 0.15, from = [11, 13.45], to = [12.25, 13.95] }
    track DRV_VL = { layer = In4.Cu, width = 0.15, from = [12.25, 13.95], to = [13.75, 15.45] }
    track DRV_VL = { layer = In4.Cu, width = 0.15, from = [13.75, 15.45], to = [19.61, 14.075] }
    track OC_HI = { layer = F.Cu, width = 0.16, from = [15.175, 3.35], to = [16.075, 3.59] }
    track OC_HI = { layer = F.Cu, width = 0.16, from = [16.075, 3.59], to = [16.255, 3.77] }
    track OC_HI = { layer = F.Cu, width = 0.16, from = [16.255, 3.77], to = [17.215, 9.11] }
    track OC_HI = { layer = In2.Cu, width = 0.16, from = [17.215, 9.11], to = [20.935, 3.59] }
    track OC_HI = { layer = In2.Cu, width = 0.16, from = [20.935, 3.59], to = [20.825, 2.7] }
    via KS_U_N = { at = [4.08000, 15.25000], size = 0.550, drill = 0.250 }
    via KS_W_N = { at = [6.75, 20.68], size = 0.55, drill = 0.25 }
    via KS_W_N = { at = [16.35, 12.88], size = 0.55, drill = 0.25 }
    via KS_U_N = { at = [13.08, 13.45], size = 0.55, drill = 0.25 }
    via KS_U_N = { at = [17.88, 12.85], size = 0.55, drill = 0.25 }
    via KS_U_N = { at = [-6.12, 21.25], size = 0.55, drill = 0.25 }
    via DRV_VL = { at = [7.25, 12.7], size = 0.55, drill = 0.25 }
    via OC_HI = { at = [17.215, 9.11], size = 0.55, drill = 0.25 }
    track nFAULT = { layer = F.Cu, width = 0.15, from = [20.82500, 5.30000], to = [20.50500, 6.58000] }
    via nFAULT = { at = [20.50500, 6.58000], size = 0.55, drill = 0.25 }
    track nFAULT = { layer = In4.Cu, width = 0.15, from = [20.5050, 6.5800], to = [20.825, 5.3] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [12.5, 0], to = [20.3, 9] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [20.3, 9], to = [25.1, 9] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [25.1, 9], to = [26.3, 9.8] }
    track PH_W = { layer = B.Cu, width = 2.6, from = [26.3, 9.8], to = [38.5, 18.5] }
    track AUX12 = { layer = In2.Cu, width = 0.2, from = [6, 10.125], to = [7.125, 11.5] }
    track AUX12 = { layer = B.Cu, width = 0.25, from = [7.125, 11.5], to = [6.675, 11.5] }
    track V3V3 = { layer = B.Cu, width = 0.18, from = [8.173037, 9.687726], to = [9.5, 10.75] }
    track V3V3 = { layer = F.Cu, width = 0.18, from = [9.5, 10.75], to = [10.125, 12.625] }
    track V3V3 = { layer = F.Cu, width = 0.18, from = [10.125, 12.625], to = [8.75, 13.25] }
    track V3V3 = { layer = B.Cu, width = 0.18, from = [8.75, 13.25], to = [8.173037, 17.387726] }
    track VBUS = { layer = In3.Cu, width = 1.2, from = [12, 12.775], to = [16.25, 10.5] }
    track GND = { layer = B.Cu, width = 0.16, from = [8.325, 11.5], to = [8.675, 11.4] }
    via AUX12 = { at = [7.125, 11.5], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [9.5, 10.75], size = 0.55, drill = 0.25 }
    via V3V3 = { at = [8.75, 13.25], size = 0.55, drill = 0.25 }
    via VBUS = { at = [16.25, 10.5], size = 0.7, drill = 0.3 }
    via GND = { at = [8.675, 11.4], size = 0.55, drill = 0.25 }
