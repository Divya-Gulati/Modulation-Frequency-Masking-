clear;clc;

%%%%% getting Model Data %%%
filepath = 'E:\eegData\data\savedData\';

protocolName = 'GRF_002';
savedestination = ("E:\eegData\data\savedData\" +protocolName);  % destination to save the model fits
FileNameSave = "Figure4_Data.mat";
load(fullfile(filepath,protocolName,FileNameSave));

% Parameters
cList = [0 0.25 0.5];%modulation depth - same for both target and mask
tfList = 22:6:58;%modulation frequency of mask
TargetFrequency = 40;%modulation frequency of target
maskTFList = [22 28 34 46 52 58]; % modulation frequencies of maask except at 40Hz

numTotalTF = length(tfList);
numContrasts  = length(cList);
GroupNumberToProcess = [8 9];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%% averaging across electrodes %%%%%
[~,GroupedElectrodes] = getElectrodeGroups;
goodElecs = [GroupedElectrodes{GroupNumberToProcess}];

input_Subjectdata = squeeze(mean(dataFig4.AmpChange(:,goodElecs,:,:,:),2,'omitNan'));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%  Model 1 - Untuned normalization model- Salelkar and Ray 2020
%  Model 2 - New reduced Model
ModelNames = {'Optimal_Model_GroupLRAvg','Optimal_Model_GroupLR'};

for modelNum =1:length(ModelNames)

    if modelNum == 1
        %%%% averaging across subjects %%%%%
        input_data = (mean(input_Subjectdata,1,'omitNan'));%
    else
        input_data = input_Subjectdata; %individual subject data
    end

    clearvars d eData Parameters exitflag expVar n_temp

    %%%%%%%%%%%%
    
    for iMon =1:size(input_data,1) % subject across rows
        
        data_model = squeeze(input_data(iMon,:,:,:));
       
        
        targetTf = find(tfList==TargetFrequency);
        
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        good_freqList = setdiff(1:numTotalTF,targetTf);
        
        % taking only 6 mask frequency - removing mask freq that is same
        % as target frequency
        clearvars mData
        mData= data_model(:,:,good_freqList);

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Data Fitting %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

            observedData(iMon,:,:,:,:)=  mData;

                dataToBeFitted = mData;
                
                numTFs = size(mData,3);
                
                % gets the starting values and bounds for the respective
                % mode, plaid and monkey
                [startPoint,lowerbound,upperbound] = getStartValsDualTFModel_ASSR;
                
                
                opts = optimoptions(@fmincon, 'algorithm','interior-point','StepTolerance',1e-15,...
                    'FunctionTolerance',1e-15,'OptimalityTolerance',1e-15...
                    ,'MaxIterations',2e3,'MaxFunctionEvaluations',1e10,...
                    'ConstraintTolerance',1e-15,'FiniteDifferenceType','central',...
                    'Display','iter-detailed');
                 
                clearvars params ef
                while true  
                    [params,~,ef,~] = fmincon(@(params) getResponsefit_ASSR(params,cList,dataToBeFitted,TargetFrequency,maskTFList),startPoint,[],[],[],[],lowerbound,upperbound,[],opts);
                    [errorResidual(iMon,:),estData(iMon,:,:,:)] = getResponsefit_ASSR(params,cList,dataToBeFitted,TargetFrequency,maskTFList);
                    if isreal(params) && isreal(estData(iMon,:,:,:)) 
                        break;
                    end 
                end
                
                Parameters(iMon,:) = params;
                exitflag(iMon,:) = ef;
                
                clearvars expVarDenom_temp n_temp numerator_errorVar
                expVarDenom_temp = sum((dataToBeFitted(:)-mean(dataToBeFitted(:))).^2);
                n_temp = length(reshape(estData(iMon,:,:,:),1,[]));
                numerator_errorVar = sqrt(errorResidual(iMon,:)./n_temp);
                
                expVar(iMon,:) = 1 - ((errorResidual(iMon,:))./expVarDenom_temp);
                errorVar(iMon,:) = 1- (numerator_errorVar./mean(dataToBeFitted(:)));
                   
    end
     
  
    SaveFilname = ("Model_Data_for_allsub_"+ ModelNames{modelNum} +".mat");
    save(fullfile(savedestination,SaveFilname),'observedData','estData','errorResidual','Parameters','expVar','errorVar','exitflag','tfList','cList','TargetFrequency','maskTFList');

end

