function dataSaved = getDataForFigure4(SubjectIDs,folderSourceString,protocolName,BadTrialNameStr)

[subjectNames,expDates] = AuditoryASSREEGData;

goodSubNum = 1;

Fs =1000;
timeRange = [0.25 0.75]; % time Range for stimulus period analysis
dataSaved.freq = 0:1/diff(timeRange):Fs-1/diff(timeRange); % Frequency axis
N= Fs*(timeRange(2)- timeRange(1)); % number of sample

for iload = 1:length(SubjectIDs)
    
    subjectName = cell2mat(subjectNames(SubjectIDs(iload)));
    expDate =  cell2mat(expDates(SubjectIDs(iload)));
    fileName = fullfile(folderSourceString,protocolName,[subjectName expDate BadTrialNameStr 'Decimated.mat']);
    load(fileName); %#ok
    
    % making badElecs values as NaN in eegSortedData and BaselineData
    badElectrodesInfo = Data.badTrialsAndElecs.badElecs;
    allbadElecs = unique([badElectrodesInfo.badImpedanceElecs;badElectrodesInfo.noisyElecs;...
        badElectrodesInfo.flatPSDElecs;badElectrodesInfo.declaredBadElectrodes]);
    
    % rejecting subject if more than 25% electrodes are bad
    if iload == 1
        dataSaved.BadSubjectId = [];
    end
    
    totalElecs = 64;
    percentBad = (length(allbadElecs)./totalElecs)*100;
    
     if percentBad(1) > 25
        dataSaved.BadSubjectId =[dataSaved.BadSubjectId;iload];
        disp(percentBad); disp (iload);
        continue;
    end
    
    %%% doing Fourier Transform for stimulus & baseline period
    uniqueMF = unique(Data.StimVals(:,1));
    stPos = Data.timeVals >= timeRange(1) & Data.timeVals < timeRange(2); % stimRange time indices
    
    modfreq = uniqueMF(1); % finding indices in frequency axis that match to the modulation frequency 1 -- 40Hz
    FreqInd = find(dataSaved.freq==modfreq);
    
    for jElec = 1:size(Data.eegSortedData,1)
        FFTStimBaseline = (abs(fft(squeeze(Data.eegSortedData(jElec,1,1,:,stPos)),[],2)))./(N);
        for jMD = 1:size(Data.eegSortedData,2)
            for jMD2 = 1:size(Data.eegSortedData,3)
                for jMF2 = 1:size(Data.eegSortedData,4)
                    dataSaved.FFTST(goodSubNum,jElec,jMD,jMD2,jMF2,:)=(abs(fft(squeeze(Data.eegSortedData(jElec,jMD,jMD2,jMF2,stPos)))))./(N);
                    dataSaved.FFTBL(goodSubNum,jElec,jMD,jMD2,jMF2,:)= (abs(fft(squeeze(Data.BaselineData(jElec,stPos)))))./(N);
                    dataSaved.FFTStimBaseline(goodSubNum,jElec,jMD,jMD2,jMF2,:) =  mean(FFTStimBaseline,1,'omitnan');% taking only 0% MD and 0%MD2 condition as a baseline
                end                
                 dataSaved.AmpChange(goodSubNum,jElec,jMD,jMD2,:)= (dataSaved.FFTST(goodSubNum,jElec,jMD,jMD2,:,FreqInd))- (dataSaved.FFTStimBaseline(goodSubNum,jElec,jMD,jMD2,:,FreqInd));
            end
        end
    end
    
    % making badElecs Nan
    dataSaved.FFTST(goodSubNum,allbadElecs,:,:,:,:) = NaN;
    dataSaved.FFTBL(goodSubNum,allbadElecs,:,:,:,:) = NaN;
    dataSaved.FFTStimBaseline(goodSubNum,allbadElecs,:,:,:,:) = NaN;
    dataSaved.AmpChange(goodSubNum,allbadElecs,:,:,:)= NaN;
    
    goodSubNum = goodSubNum+1;
end
end