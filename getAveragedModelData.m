function PlotData = getAveragedModelData(expVarCutOff,fileName)

Data = load(fullfile(fileName),'exitflag','expVar','Parameters','estData','observedData','TargetFrequency','maskTFList');

clear lenSubjects SubjectIDs
lenSubjects = 1:length(Data.exitflag);
SubjectIDs = Data.exitflag>0 & Data.expVar>=expVarCutOff;
PlotData.goodSubjectsExpVar = Data.expVar(SubjectIDs);
PlotData.goodSubjectIds= lenSubjects(SubjectIDs)';
PlotData.goodSubjectPercent= size(PlotData.goodSubjectIds,1)./size(Data.exitflag,1);

%%%%%% getting parameters only for good elecIDs %%%%%

%%% Parameters 1st two values are sigma and N and rest values are mask
%%% frequencies except when target and mask frequency was same.
PlotData.goodParameters=  Data.Parameters(PlotData.goodSubjectIds,:);

%%%getting fitted data and experimentally obtained for goodElecs %%%
PlotData.good_fitted_data= Data.estData(PlotData.goodSubjectIds,:,:,:);
PlotData.exp_obt_data = Data.observedData(PlotData.goodSubjectIds,:,:,:);

%%% taking mean,median, sem of parameters %%%
PlotData.median_goodParams= median(PlotData.goodParameters,1);
PlotData.mean_goodParams= mean(PlotData.goodParameters,1);
PlotData.sem_goodParams= (std(PlotData.goodParameters,[],1))./sqrt(size(PlotData.goodParameters,1));

if length(SubjectIDs)>1
    for iparam = 1:size(PlotData.goodParameters,2)
        paramTocheck = PlotData.goodParameters(:,iparam);
        SEMedian = getSEMedian(paramTocheck,15);
        PlotData.medianSE_goodParams(iparam) = SEMedian;
    end
end

%%%data mean and sem across elecs %%%
PlotData.mean_exp_obt_data=squeeze(mean(PlotData.exp_obt_data,1));
PlotData.sem_exp_obt_data= squeeze((std(PlotData.exp_obt_data,[],1)))./sqrt(size(PlotData.exp_obt_data,1));
PlotData.mean_good_fitted_data= squeeze(mean(PlotData.good_fitted_data,1));
PlotData.sem_good_fitted_data= squeeze((std(PlotData.good_fitted_data,[],1)))./sqrt(size(PlotData.good_fitted_data,1));


GoodParameters = PlotData.goodParameters;
[PlotData.estSuppressionData,PlotData.mean_SuppressionProfile,PlotData.sem_SuppressionProfile]=getSuppressionProfileFromModel(GoodParameters,Data.TargetFrequency,Data.maskTFList);

end

function [estSuppressionData,mean_SuppressionProfile,sem_SuppressionProfile]=getSuppressionProfileFromModel(GoodParameters,TargetFrequency,maskTFList)

Fs = 1000; % Sampling Frequency
estSuppressionData = [];

for ilen = 1:size(GoodParameters,1)
    
    cutOff = GoodParameters(ilen,end-3);
    alpha1 = GoodParameters(ilen,end-2);
    alpha2 = GoodParameters(ilen,end-1);
    scalingFactor = GoodParameters(ilen,end);
    
    [BFilt,AFilt] = butter(2,cutOff/(Fs/2),'low');
    
    T = 0.8; % Stimulus Duration (in seconds)
    
    timeVals = 0:(1/Fs):(T-(1/Fs)); % time vector
    
    numTFs = length(maskTFList);
    
    targetWave = sin(2 * pi * TargetFrequency * timeVals);
    
    for iTF=1:numTFs
        
        maskWave = sin(2 * pi * maskTFList(iTF)* timeVals);
        
        inh1 = (targetWave+scalingFactor.*(maskWave)).^2;
        inh2 = (targetWave.^2) +scalingFactor.* (maskWave.^2);
        
        inh1 = inh1 - mean(inh1);
        inh2 = inh2 - mean(inh2);
        
        LPF_inh1 = filtfilt(BFilt,AFilt,inh1);
        LPF_inh2 = filtfilt(BFilt,AFilt,inh2);
        
        inhibitoryDrive = (alpha1.*(LPF_inh1))+((alpha2).*(LPF_inh2));
        
        mag_inhibitoryDrive = mean(inhibitoryDrive(1:end).^2);% fft_InhibitoryDrive = (abs(fft(inhibitoryDrive)))./(length(inhibitoryDrive)); sum(fft_InhibitoryDrive(1:end).^2); %can also be done this way -
        
        estSuppressionData(ilen,iTF) = mag_inhibitoryDrive;
        
    end
    estSuppressionData(ilen,:)= estSuppressionData(ilen,:)./max(estSuppressionData(ilen,:));
end
mean_SuppressionProfile = mean(estSuppressionData,1);
sem_SuppressionProfile= std(estSuppressionData,[],1)./sqrt(ilen);

end