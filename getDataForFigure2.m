% getting TF plot and Change in Amp Value for MD-100% for all MFs conditions
% load decimated data for each subject and save subject averaged values

function dataSaved = getDataForFigure2(SubjectIDs,folderSourceString,protocolName,BadTrialNameStr)

[subjectNames,expDates] = AuditoryASSREEGData;

%params
Fs = 1000;
movingwin = [0.5 0.025];
params.tapers   = [1 1];
params.pad      = -1;
params.Fs       = Fs;
params.trialave = 0;
params.fpass = [0 150];
goodSubNum = 1;

timeRange = [0.25 0.75]; % time Range for stimulus period analysis
freq = 0:1/diff(timeRange):Fs-1/diff(timeRange); % Frequency axis
N= Fs*(timeRange(2)- timeRange(1)); % number of sample

for iload = 1:length(SubjectIDs)
    
    subjectName = cell2mat(subjectNames(SubjectIDs(iload)));
    expDate =  cell2mat(expDates(SubjectIDs(iload)));
    fileName = fullfile(folderSourceString,protocolName,[subjectName expDate BadTrialNameStr 'Decimated.mat']);
    load(fileName); %#ok
    
    % making badElecs values as NaN towards the end
    badElectrodesInfo = Data.badTrialsAndElecs.badElecs;
    allbadElecs = unique([badElectrodesInfo.badImpedanceElecs;badElectrodesInfo.noisyElecs;...
        badElectrodesInfo.flatPSDElecs;badElectrodesInfo.declaredBadElectrodes]);
    
    % rejecting subject if more than 25% electrodes are bad
    if iload == 1
        dataSaved.BadSubjectId = [];
    end
    
    totalElecs = 64;
    percentBad = (length(allbadElecs)./totalElecs)*100;
    
    if percentBad >= 25
        dataSaved.BadSubjectId =[dataSaved.BadSubjectId;iload];
        disp(percentBad); disp (iload);
        continue;
    end
    
     stPos = Data.timeVals >= -0.4 & Data.timeVals < 1.2;
     blPos = Data.timeVals >= 0 & Data.timeVals <1;
    %%%% %%%%%% Data for MD of 100% only %%% %%%%%%%
    
    % % % TF Data % % %
    for jElec = 1:size( Data.eegSortedData,1)
        for jMF = 1:size( Data.eegSortedData,2)
            for jMD = size(Data.eegSortedData,3)
                [TFPowDatast,TimeSt,FreqSt]= mtspecgramc(squeeze(Data.eegSortedData(jElec,jMF,jMD,stPos)),movingwin,params);
                [TFPowDatabl,~,~]=mtspecgramc(squeeze(Data.BaselineData(jElec,blPos))',movingwin,params);
                TFPowBl = repmat(mean(log10(TFPowDatabl),1),length(TimeSt),1);
                TFPowSt = log10(TFPowDatast);
                dataSaved.PowerChangeTF(goodSubNum,jElec,jMF,:,:) =10.*(TFPowSt-TFPowBl);
            end
        end
    end
    
    % calculating Change in Amp for different MF at 100% MD
    uniqueMF = unique(Data.StimVals(:,1));
    stFPos = Data.timeVals >= timeRange(1) & Data.timeVals < timeRange(2); % stimRange time indices
    for jElec = 1:size(Data.eegSortedData,1)
        for jMD = size(Data.eegSortedData,3)
            for jMF = 1:size(Data.eegSortedData,2)
                modfreq = uniqueMF(jMF);% finding indices in frequency axis that match to the modulation frequencies
                FreqInd = find(freq==modfreq);
                ErpFftDatast=(abs(fft(squeeze(Data.eegSortedData(jElec,jMF,jMD,stFPos)))))./(N);
                ErpFftDatabl=(abs(fft(squeeze(Data.BaselineData(jElec,stFPos))')))./(N);
                Stim = ErpFftDatast(FreqInd);
                base = ErpFftDatabl(FreqInd);
                dataSaved.ChangeInAmp(goodSubNum,jElec,jMF,:) = Stim-base;
            end
        end
    end
    
    % making badElecs Nan
    dataSaved.PowerChangeTF(goodSubNum,allbadElecs,:,:,:) = NaN;
    dataSaved.ChangeInAmp(goodSubNum,allbadElecs,:,:) = NaN;
    goodSubNum = goodSubNum+1;
end

startTime = Data.timeVals(stPos);
dataSaved.TfTimeAxis = TimeSt+startTime(1)-1/Fs;
dataSaved.TfFreqAxis = FreqSt;
end