clear;clc;
folderSourceString= 'E:\eegData\data\savedData';
protocolName = 'GRF_001';
BadTrialNameStr = 'v8';
SubjectIDs = 1:24;
ModFrequencyToPlot = 40;
CommonMontageFolder = 'D:\OneDrive - Indian Institute of Science\divya\Programs\ProgramsMAP\';
capType = 'actiCap64_UOL';
GroupNumberToProcess = [8,9];
ModFreqsToPlot = [40 58];
saveFlag =1;

%%%%%%%%%%%% Figure 2 %%%%%%%%%%%%
FileName = "Figure2_Data.mat";
fullFileName = fullfile(folderSourceString,protocolName,FileName);

if exist(fullFileName, 'file')
    load(fullFileName); % loading respective saved data %
else
    dataFig2 =  getDataForFigure2(SubjectIDs,folderSourceString,protocolName,BadTrialNameStr);
    if saveFlag == 1
        save(fullFileName,'dataFig2');
    end
end
plotFigure2(dataFig2,ModFrequencyToPlot,GroupNumberToProcess,CommonMontageFolder,capType);


%%%%%%%%%%%% Figure 3 %%%%%%%%%%%%
FileName2 = "Figure3_Data.mat";
fullFileName2 = fullfile(folderSourceString,protocolName,FileName2);

if exist(fullFileName2, 'file')
    load(fullFileName2); % loading respective saved data %
else
    dataFig3 =  getDataForFigure3(SubjectIDs,folderSourceString,protocolName,BadTrialNameStr);
    if saveFlag == 1
        save(fullFileName2,'dataFig3');
    end
end
LI_data = plotFigure3(dataFig3,ModFreqsToPlot,GroupNumberToProcess,CommonMontageFolder,capType);
