clear;clc; %close all;

%%%%%%% calculating average parameters %%%%%%%%%
filepath ='E:\eegData\data\savedData\GRF_002';%
expVarCutOff = 0.4; % cutOff for Explained Variance 
fileString = 'Model_Data_for_allsub_';

%  Model 1 - Optimal-tuned normalization Model
ModelName =  'Optimal_Model_GroupLR';

Name = [fileString ModelName '.mat'];
fileName = fullfile(filepath,Name);

%%%%% taking only those electrodes which have positive exitflag and expVar>0.4 %%%%%%
PlotData = getAveragedModelData(expVarCutOff,fileName);

%save(fullfile(filepath,['PlotData',ModelName]),'PlotData');
%run only first time then comment it

TargetTF = 40;
TFList = 22:6:58;
ConList = [0 0.25 0.5];
PlotModelFits(PlotData,TargetTF,TFList,ConList);