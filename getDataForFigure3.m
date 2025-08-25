% save fft data, change in amp for topoplot data and tuning curves
function dataSaved = getDataForFigure3(SubjectIDs,folderSourceString,protocolName,BadTrialNameStr)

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
    
    % making badElecs values as NaN at the end
    badElectrodesInfo = Data.badTrialsAndElecs.badElecs;
    allbadElecs = unique([badElectrodesInfo.badImpedanceElecs;badElectrodesInfo.noisyElecs;...
        badElectrodesInfo.flatPSDElecs;badElectrodesInfo.declaredBadElectrodes]);
    
    % rejecting subject if more than 25% electrodes are bad
    if iload == 1
        dataSaved.BadSubjectId = [];
    end
    
    totalElecs = 64;
    percentBad = (length(allbadElecs)./totalElecs)*100;
    
    if percentBad(1) >= 25
        dataSaved.BadSubjectId =[dataSaved.BadSubjectId;iload];
        disp(percentBad); disp (iload);
        continue;
    end
    
    uniqueMF = unique(Data.StimVals(:,1));
    stPos = Data.timeVals >= timeRange(1) & Data.timeVals < timeRange(2); % stimRange time indices
    for jElec = 1:size(Data.eegSortedData,1)
        for jMD = 1:size(Data.eegSortedData,3)
            for jMF = 1:size(Data.eegSortedData,2)
                modfreq = uniqueMF(jMF);% finding indices in frequency axis that match to the modulation frequencies
                FreqInd = find(dataSaved.freq==modfreq);
                ErpFftDatast=(abs(fft(squeeze(Data.eegSortedData(jElec,jMF,jMD,stPos)))))./(N);
                ErpFftDatabl=(abs(fft(squeeze(Data.BaselineData(jElec,stPos))')))./(N);
                dataSaved.FFTST(goodSubNum,jElec,jMF,jMD,:) = ErpFftDatast;
                dataSaved.FFTBL(goodSubNum,jElec,jMF,jMD,:) = ErpFftDatabl;
                dataSaved.AmpChange(goodSubNum,jElec,jMF,jMD,:) = ErpFftDatast(FreqInd)-ErpFftDatabl(FreqInd);
                dataSaved.StimAmp(goodSubNum,jElec,jMF,jMD,:) = ErpFftDatast(FreqInd);
            end
        end
    end
    
    % making badElecs Nan
    dataSaved.FFTST(goodSubNum,allbadElecs,:,:,:) = NaN;
    dataSaved.FFTBL(goodSubNum,allbadElecs,:,:,:) = NaN;
    dataSaved.AmpChange(goodSubNum,allbadElecs,:,:)= NaN;
    dataSaved.StimAmp(goodSubNum,allbadElecs,:,:)= NaN;
    
    goodSubNum = goodSubNum+1;
end

end