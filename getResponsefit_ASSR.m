function [d,estData] = getResponsefit_ASSR(params,cList,dataToBeFitted,TargetFrequency,maskTFList)

numContrasts = length(cList);

sigma = params(1); % sigma(f_target)
n = 2;
Lamp = params(2);
cutOff = params(end-3);
alpha1 = params(end-2);
alpha2 = params(end-1);
scalingFactor = params(end);

Fs = 1000; % Sampling Frequency
FilterOrder = 2;
[BFilt,AFilt] = butter(FilterOrder,cutOff/(Fs/2),'low');

T = 0.8; % Stimulus Duration (in seconds)

timeVals = 0:(1/Fs):(T-(1/Fs)); % time vector

numTFs = length(maskTFList);
estData = zeros(numContrasts,numContrasts,numTFs);

for icT = 1:numContrasts % target contrast
    cT = cList(icT);
    targetWave = sin(2 * pi * TargetFrequency * timeVals);

    for iM = 1:numContrasts % mask contrast
        cM = cList(iM);

        for iTF=1:numTFs

            maskWave = sin(2 * pi * maskTFList(iTF)* timeVals);

            Lt = Lamp;

            excitatoryDrive = Lt.*cT;

            inh1 = (targetWave+scalingFactor.*(maskWave)).^2;
            inh2 = (targetWave.^2) + scalingFactor.*(maskWave.^2);

            inh1 = inh1 - mean(inh1);
            inh2 = inh2 - mean(inh2);

            LPF_inh1 = filtfilt(BFilt,AFilt,inh1);
            LPF_inh2 = filtfilt(BFilt,AFilt,inh2);

            inhibitoryDrive = (alpha1.*(LPF_inh1))+((alpha2).*(LPF_inh2));

            mag_inhibitoryDrive = mean(inhibitoryDrive(1:end).^2);

            normalization = (excitatoryDrive./sqrt((sigma).^2+cT.^2+(mag_inhibitoryDrive.*(cM.^2)))).^n;

            normalization(isnan(normalization))=0;

            estData(icT,iM,iTF) = normalization;

        end
    end
end

if ~exist('dataToBeFitted','var')
    d=0;
else
    d = sum((dataToBeFitted(:) - estData(:)).^2);
end
end