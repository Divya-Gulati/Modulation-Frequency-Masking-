function [GroupNum,GroupedElectrodes] = getElectrodeGroups

clear index; index=1; GroupNum(index) = 1;  GroupedElectrodes{index} = [2 13 17 24 (32+[ 3 16 21 32])]; %Saggital
clear index; index=2; GroupNum(index) = 2;  GroupedElectrodes{index} = [1 3 4 (32+[ 1 2 4 5])];   %Left Frontal
clear index; index=3; GroupNum(index) = 3;  GroupedElectrodes{index} = [30:32 (32+(28:31))];     %Right Frontal
clear index; index=4; GroupNum(index) = 4;  GroupedElectrodes{index} = [5:9 (32+ (6:9))];             % Left Fronto-temporal and fronto-central
clear index; index=5; GroupNum(index) = 5;  GroupedElectrodes{index} = [25:29 (32+(24:27))];      % Right Fronto-temporal and fronto-central
clear index; index=6; GroupNum(index) = 6;  GroupedElectrodes{index} = [12 (32+11)];                   % Left Centro-parietal
clear index; index=7; GroupNum(index) = 7;  GroupedElectrodes{index} = [23 (32+22)];                   % Right Centro-parietal                         
clear index; index=8; GroupNum(index) = 8;  GroupedElectrodes{index} = [10 11 14:16  (32+[10 12:15])]; % Left Parietal and Occipital
clear index; index=9; GroupNum(index) = 9;  GroupedElectrodes{index} = [18:22 (32+[17:20 23])];  % Right Parietal and Occipital
end