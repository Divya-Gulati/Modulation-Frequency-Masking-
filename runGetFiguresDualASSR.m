clear;clc;
folderSourceString= 'E:\eegData\data\savedData';
protocolName = 'GRF_002';
BadTrialNameStr = 'v8';
SubjectIDs = 1:24;
CommonMontageFolder = 'D:\OneDrive - Indian Institute of Science\divya\Programs\ProgramsMAP\';
capType = 'actiCap64_UOL';
saveFlag =1;
GroupNumberToProcess = [8,9];

%%%%%%%%%%%% Figure 4 %%%%%%%%%%%%
FileName = 'Figure4_Data.mat';
fullFileName = fullfile(folderSourceString,protocolName,FileName);

if exist(fullFileName, 'file')
    load(fullFileName); % loading respective saved data %
else
    dataFig4 =  getDataForFigure4(SubjectIDs,folderSourceString,protocolName,BadTrialNameStr);
    
    if saveFlag == 1
        save(fullFileName,'dataFig4');
    end
end

AmpChangeDiffGrouped = plotFigure4(dataFig4,GroupNumberToProcess,CommonMontageFolder,capType);

if saveFlag == 1
    FileName = 'Figure4_Metric.mat';
    fullFileName = fullfile(folderSourceString,protocolName,FileName);
    save(fullFileName,'AmpChangeDiffGrouped');
end

