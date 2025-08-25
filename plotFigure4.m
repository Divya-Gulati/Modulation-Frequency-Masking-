function AmpChangeDiffGrouped = plotFigure4(Processed_Data,GroupNumberToProcess,CommonMontageFolder,capType)

ModFrequency = 22:6:58;
fTarget = 40;
yyaxislabels = {'22+40Hz','28+40Hz','34+40Hz','40+40Hz','46+40Hz','52+40Hz','58+40Hz'};
colorArray =[0.16 0.73 0.93; 0.95 0.38 0.08];%[83 57 252;247 7 123]./255;%
colorBase = [0.6 0.6 0.6];
colorSingleSAM = [168 218 2]./255;

% getting EEG channel location
channelInfo = load(fullfile([CommonMontageFolder '\Montages\Layouts\' capType '\' capType]));
channelInfo = channelInfo.chanlocs;

[~,GroupedElectrodes] = getElectrodeGroups;

% number of subjects
NSub = size(Processed_Data.FFTST,1);
sem_deno = sqrt(NSub);

f = figure;
f.WindowState = 'Maximized';
plotHandles_a = getPlotHandles(2,7,[0.05 0.52 0.86 0.42],0.01,0.015,0);
plotHandles_c = getPlotHandles(2,1,[0.92 0.52 0.07 0.42],0.01,0.015,0);
plotHandles_b = getPlotHandles(1,2,[0.052 0.065 0.68 0.38],0.05,0.04,0);
plotHandles_d = getPlotHandles(1,1,[0.75 0.065 0.22 0.38],0.05,0.04,0);


% % change in Amp for all elecs - for plotting difference topoplot
allElecAmpChange = squeeze(Processed_Data.AmpChange(:,:,3,3,:));
allElecAmpChangeAt50 = squeeze(allElecAmpChange(:,:,[1 3 5 7]));
allElec_ampChangeDifference(1,:,:) = allElecAmpChangeAt50(:,:,1)-allElecAmpChangeAt50(:,:,2);
allElec_ampChangeDifference(2,:,:) = allElecAmpChangeAt50(:,:,4)-allElecAmpChangeAt50(:,:,3);

subAvg_ampChangeDifference = squeeze(mean(allElec_ampChangeDifference,2,'omitnan'));
subAvgDiff_combined_AmpChange = mean(subAvg_ampChangeDifference,1,'omitnan');

subplot(plotHandles_d(1,1))
dataToPlot = subAvgDiff_combined_AmpChange;
topoplot(dataToPlot,channelInfo,'electrodes','on','style','both','drawaxis','off','nosedir','+X','emarkercolors',dataToPlot,'plotrad',0.65,'headrad',0.6);
colormap('jet');
clim([-0.06  0.06]);
c = colorbar;
c.Label.String = 'Amplitude Difference (\muV)';
c.Label.FontSize = 10;
c.Ticks = [-0.06 -0.04 -0.02 0 0.02 0.04 0.06] ;
c.TickLabels = [-0.06 -0.04 -0.02 0 0.02 0.04 0.06];


for igroup = 1:length(GroupNumberToProcess)

    goodElecs = GroupedElectrodes{GroupNumberToProcess(igroup)};
    % doing average across electrodes only these electrodes
    elecAvgFftSt = mean(Processed_Data.FFTST(:,goodElecs,:,:,:,:),2,'omitNan');

    % avg across subjects
    meanFFTStData = squeeze(mean(elecAvgFftSt,1,'omitNan'));
    semFFTStData = (squeeze(std(elecAvgFftSt,[],1,'omitNan')))./sem_deno;

    % %not plotting true baseline -  plotting single SAM condition that is
    % Modulation depth of 50% and stimbaseline condition where modulation depth
    % for both target and mask is at 0 %
    meanToneData =  mean(elecAvgFftSt(:,:,1,1,:,:),5,'omitNan');
    meanbaselineData = squeeze(mean(meanToneData,1,'omitNan')); % avg across subjects
    sembaselineData = (squeeze(std(meanToneData,[],1,'omitNan')))./sem_deno;

    MFAvgSingleSAMData = mean(elecAvgFftSt(:,:,3,1,:,:),5,'omitNan'); % avgeraging across different modulation frequencies
    meanSingleSAMData = squeeze(mean(MFAvgSingleSAMData,1,'omitNan')); % avg across subjects
    semSingleSAMData = (squeeze(std(MFAvgSingleSAMData,[],1,'omitNan')))./sem_deno;


    %%% change in Amp calculations only for both sounds at 50% modulation
    %%% depth
    elecAvgAmpChange = mean(Processed_Data.AmpChange(:,goodElecs,3,3,:),2,'omitNan');
    meanAmpChange = squeeze(mean(elecAvgAmpChange,1,'omitNan'));
    semAmpChange = (squeeze(std(elecAvgAmpChange,[],1,'omitNan')))./sem_deno;

    elecAvgAmpChangeSingleSAM = mean(mean(Processed_Data.AmpChange(:,goodElecs,3,1,:),2,'omitNan'),5,'omitnan');
    meanAmpChangeSingleSAM = repmat(squeeze(mean(elecAvgAmpChangeSingleSAM,1,'omitNan')),1,7);
    semAmpChangeSingleSAM = repmat(((squeeze(std(elecAvgAmpChangeSingleSAM,[],1,'omitNan')))./sem_deno),1,7);

    ampChangeAt50 = squeeze(elecAvgAmpChange(:,:,1,1,[1 3 5 7]));
    ampChangeDifference(:,1) = ampChangeAt50(:,1) - ampChangeAt50(:,2);
    ampChangeDifference(:,2) = ampChangeAt50(:,4) - ampChangeAt50(:,3);
    AmpChangeDiffGrouped{igroup} = [ampChangeDifference(:,1) ampChangeDifference(:,2)];

    combined_AmpChangeDifference =mean(ampChangeDifference,2); 
    [pDiffall,~] = signrank(combined_AmpChangeDifference,0, 'tail', 'right');
    pDiff = num2str(round(pDiffall,4));
    median_CombinedAmpChangeDifference = median(combined_AmpChangeDifference);
    rng('default');
    se_Median_CombinedAmpChangeDifference = getSEMedian(combined_AmpChangeDifference,50) ;

    %%%%%%%%%% plotting %%%%%%%%%%%%%

    %%%%% plotting fft %%%%%
    Freq= Processed_Data.freq;
    fTargetIndex = find(Freq == fTarget);

    for iMF = 1:size(meanFFTStData,3)
        subplot(plotHandles_a(igroup,iMF))
        plot(Freq,meanbaselineData,'Color',colorBase,'linewidth',2);
        hold on;
        plot(Freq,meanSingleSAMData,'Color',colorSingleSAM,'linewidth',2);
        hold on;
        plot(Freq ,squeeze(meanFFTStData(3,3,iMF,:)),'Color',colorArray(igroup,:),'linewidth',2);
        hold on;
        patch([Freq fliplr(Freq)], [meanbaselineData'-sembaselineData' fliplr(meanbaselineData'+sembaselineData')],...
            colorBase,'EdgeColor','none','FaceColor',colorBase,'LineWidth',0.1, 'FaceAlpha',0.2);
        hold on;
        patch([Freq fliplr(Freq)], [meanSingleSAMData'-semSingleSAMData' fliplr(meanSingleSAMData'+semSingleSAMData')],...
            colorSingleSAM,'EdgeColor','none','FaceColor',colorSingleSAM,'LineWidth',0.1, 'FaceAlpha',0.2);
        hold on;
        patch([Freq fliplr(Freq)], [squeeze(meanFFTStData(3,3,iMF,:))'-squeeze(semFFTStData(3,3,iMF,:))' fliplr(squeeze(meanFFTStData(3,3,iMF,:))'+squeeze(semFFTStData(3,3,iMF,:))')],...
            colorArray(igroup,:),'EdgeColor','none','FaceColor',colorArray(igroup,:),'LineWidth',0.1, 'FaceAlpha',0.2);
        xlim([0 70]); ylim([0 0.3]);
        yticks([0 0.15 0.3]);
        xline(40,':','color',[0.5 0.5 0.5],'linewidth',1.2)
        xline(ModFrequency(iMF),':','color',[0.8 0.3 0.3],'linewidth',1.2)

        PlaidAmp = meanFFTStData(3,3,iMF,fTargetIndex);
        GratingAmp = meanSingleSAMData(fTargetIndex);
        deltaChange = PlaidAmp-GratingAmp;
        deltaChangeMean = mean([PlaidAmp,GratingAmp]);

        hold on;
        errorbar(fTarget+3,deltaChangeMean,abs(deltaChange/2),'color',[0 0 0]./255,'LineWidth',1.2,'CapSize',3);
        text(46,0.28, [num2str(round(deltaChange,3)) '\muV'],'FontSize',8.5,'FontName','courier','Fontweight','bold');

        if iMF ~=1
            set(gca,'YTickLabel',[])
        end

        if igroup == 1
            title (yyaxislabels{iMF},'Fontsize',12);
            set(gca,'XTickLabel',[])
        end

        if igroup == length(GroupNumberToProcess) && iMF ==1
            xlabel('Frequency (Hz)');
            ylabel(' Amplitude (\muV)' );
        end

        if iMF == 1
            legend ('Pure tone','Single SAM','Dual SAM','location','southwest','Fontsize',9);
        end
        box off;
    end

    subplot(plotHandles_c(igroup))
    topoplot([],channelInfo,'electrodes','on','style','both','emarker',{'o',[0.3 0.3 0.3],1.9,1},'plotrad',0.65,'headrad',0.6,'hcolor','k');
    hold on;
    topoplot([],channelInfo,'electrodes','on','style','both','emarker',{'*',colorArray(igroup,:),7,1},'plotchans',goodElecs,'plotrad',0.65,'headrad',0.6,'hcolor','k');

    subplot(plotHandles_b(1,1))

    if igroup == 1
        ls = ':';
    else
        ls = '-';
    end

    hold on;
    errorbar(ModFrequency,meanAmpChangeSingleSAM,semAmpChangeSingleSAM,semAmpChangeSingleSAM,'.-','color',colorSingleSAM,'MarkerSize',7,'MarkerFaceColor',colorSingleSAM...
        ,'linewidth',1.2,'MarkerSize',15,'linestyle',ls);
    hold on;
    errorbar(ModFrequency,meanAmpChange,semAmpChange,semAmpChange,'.-','color',colorArray(igroup,:),'MarkerSize',7,'MarkerFaceColor',colorArray(igroup,:)...
        ,'linewidth',3,'MarkerSize',25,'linestyle',ls);

    if igroup == 1
        xlabel('Modulation Frequency of Mask (Hz)');
        ylabel('Change in Amplitude (\muV) at 40Hz' );
    end

    if igroup == 2
        xticks(ModFrequency);
        ylim([-0.05  0.25]);
        diffFreq_Far = [22 58];
        diffFreq_Near =[34 46];
        markPos = 0.24.*ones(1,2);
        hold on; plot(diffFreq_Far, markPos,'v','MarkerFaceColor','k','MarkerEdgeColor','k');
        hold on; plot(diffFreq_Near, markPos,'v','MarkerFaceColor','m','MarkerEdgeColor','m');
        legend({'Single SAM for Left Group','Dual SAM for Left Group','Single SAM for Right Group','Dual SAM for Right Group'},'Fontsize',9,'location','southwest'); legend('boxoff');
    end

    subplot(plotHandles_b(1,2))

    hold on;
    if igroup == 1

        x_place = -0.13;
        name = "Left Electrode Group";
    else

        x_place = -0.17;
        name = "Right Electrode Group";
    end

    xgroupdata= categorical(repelem(name,[size(combined_AmpChangeDifference,1)]))';
    violinplot(xgroupdata,combined_AmpChangeDifference,'FaceAlpha',0.1,'FaceColor',colorArray(igroup,:));
    hold on ;
    swarmchart(xgroupdata,combined_AmpChangeDifference,85,colorArray(igroup,:),'filled','MarkerFaceAlpha',0.6,'MarkerEdgeAlpha',0.8);
    hold on; 
    e =errorbar(igroup,median_CombinedAmpChangeDifference,se_Median_CombinedAmpChangeDifference,se_Median_CombinedAmpChangeDifference,'square','MarkerSize',7,'MarkerEdgeColor','k','MarkerFaceColor','k');
    e.Color = 'k';
    e.CapSize = 0;
    ylim([-0.2 0.25]);
    hold on;
    text(2.1,x_place, ("p = "+pDiff),'color',colorArray(igroup,:),'FontSize',11,'Fontweight','bold');
    if igroup == 2
        yline(0,'--','linewidth',1.5,'color',colorBase);
        ylabel('Amplitude Difference (\muV)');
    end

end
subNum = [ ' N = ' num2str(NSub)];
annotation("textbox",[.67 .35 .1 .1],'String',subNum,'FontSize',15,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.011 .88 .1 .1],'String','A','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.011 .39 .1 .1],'String','B','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.378 .39 .1 .1],'String','C','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.74 .39 .1 .1],'String','D','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
end

