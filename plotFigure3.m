function LI_data = plotFigure3(Processed_Data,ModFreqsToPlot,GroupNumberToProcess,CommonMontageFolder,capType)

ModFrequency = 22:6:58;
mod_depString = {'6.25','12.5','25','50','100'};

[~,GroupedElectrodes] = getElectrodeGroups;
goodElecIDs = [GroupedElectrodes{:,GroupNumberToProcess}];

% getting EEG channel location
channelInfo = load(fullfile([CommonMontageFolder '\Montages\Layouts\' capType '\' capType]));
channelInfo = channelInfo.chanlocs;
topoplot_style=  'both';

% taking average across subjects for topoplot%
meanAmpDataAllElecs = squeeze(mean(Processed_Data.AmpChange,1,'omitNan'));

%%% doing average across SELECTED electrodes
% %% and then averaging across subjects for FFT and changeinAmp
elecAvgFftSt = mean(Processed_Data.FFTST(:,goodElecIDs,:,:,:,:),2,'omitNan');
elecAvgFftBl = mean(Processed_Data.FFTBL(:,goodElecIDs,:,:,:,:),2,'omitNan');
elecAvgAmp = mean(Processed_Data.AmpChange(:,goodElecIDs,:,:,:,:),2,'omitNan');

% number of subjects
NSub = size(Processed_Data.AmpChange,1);
sem_deno = sqrt(NSub);

% averaging across subjects
meanFFTStData = squeeze(mean(elecAvgFftSt,1,'omitNan'));
meanFFTBlData = squeeze(mean(elecAvgFftBl,1,'omitNan'));
meanAmpData =squeeze(mean(elecAvgAmp,1,'omitNan'));

semFFTStData = (squeeze(std(elecAvgFftSt,[],1,'omitNan')))./sem_deno;
semFFTBlData = (squeeze(std(elecAvgFftBl,[],1,'omitNan')))./sem_deno;
semAmpData =(squeeze(std(elecAvgAmp,[],1,'omitNan')))./sem_deno;

%%%% goodElecs for each hemisphere %%%
goodElec_Left = GroupedElectrodes{GroupNumberToProcess(1)};
goodElec_Right = GroupedElectrodes{GroupNumberToProcess(2)};

[~,~,Li_Median,Li_MedianSem,LI_data.CI,LI_data.signRank] = getLateralityIndex(Processed_Data.StimAmp,goodElec_Left,goodElec_Right);

%%%%% plotting %%%%%
%%%%%%%%%
f = figure;
f.WindowState = 'Maximized';
plotHandles = getPlotHandles(2,5,[0.06 0.46 0.85 0.48],0.04,0.04,0);
plotHandles_2 = getPlotHandles(1,2,[0.06 0.075 0.4 0.32],0.02,0.04,0);
plotHandles_3 = getPlotHandles(1,1,[0.51 0.075 0.25 0.32],0.04,0.04,0);
plotHandles_4 = getPlotHandles(1,1,[0.81 0.075 0.13 0.32],0.04,0.04,0);

for imf = 1:length(ModFreqsToPlot)
    ModFrequencyToPlot = ModFreqsToPlot(imf);
    ModFrequencyInd = ModFrequencyToPlot==ModFrequency;
    for imod=1:size(meanAmpDataAllElecs,3)
        subplot(plotHandles(imf,imod))
        data = squeeze(meanAmpDataAllElecs (:,ModFrequencyInd,imod));
        topoplot(data,channelInfo,'electrodes','on','style',topoplot_style,'drawaxis','off','nosedir','+X','emarkercolors',data,'plotrad',0.65,'headrad',0.6);
        colormap('jet');
        if imf == 1
            title(mod_depString{imod},'FontSize',17,'FontWeight','Bold','FontName','Helvetica');
            caxis([-0.1 0.25]);
        else
            caxis([-0.1 0.15]);
        end
    end
    hold on;
    topoplot([],channelInfo,'electrodes','on','style','blank','emarker',{'.','k',14,2},'plotchans',goodElecIDs,'plotrad',0.65,'headrad',0.6,'hcolor','k');
    c = colorbar;
    c.Label.String = {'\Delta Amplitude (\muV)',("at " +ModFreqsToPlot(imf) +"Hz")};
    c.Position = c.Position +[0.07 -0.05 0.005 0.1];
    c.Ticks  = [-0.07 0 0.07 0.14 0.21];
    c.FontSize = 10;
    c.Label.FontSize = 14;
    box(c,'off');
end
%%%%% plotting fft %%%%%
colorArray = [0.6235 0.4439 0.9916;0.3855 0.6525 0.9680; 0.0618 0.8018 0.8415; 0.2250 0.9130 0.6262; 0.5582 0.9969 0.0832];
newDefaultColors =flipud(colorArray);%(jet(size(meanFFTStData,2)));
Freq= Processed_Data.freq;

for im = 1:length(ModFreqsToPlot)
    
    ModFrequencyToPlot = ModFreqsToPlot(im);
    ModFrequencyInd = ModFrequencyToPlot==ModFrequency;
    ModFreqaxisInd = Freq == ModFrequencyToPlot;
    subplot(plotHandles_2(im))
    % plotting baseline
    plot(Freq,squeeze(meanFFTBlData(ModFrequencyInd,1,:)),'color',[0.5 0.5 0.5],'linewidth',2.5);
    % plotting stimulus
    for imod = 1:size(meanFFTStData,2)
        hold on;
        plot(Freq,squeeze(meanFFTStData(ModFrequencyInd,imod,:)),'color',newDefaultColors(imod,:),'linewidth',2.5);
    end
    
    % plotting sem patches
    hold on;
    patch([Freq fliplr(Freq)], [squeeze(meanFFTBlData(ModFrequencyInd,1,:))'-squeeze(semFFTBlData(ModFrequencyInd,1,:))' ...
        fliplr(squeeze(meanFFTBlData(ModFrequencyInd,1,:))'+squeeze(semFFTBlData(ModFrequencyInd,1,:))')],'k','EdgeColor','none','FaceColor','k','LineWidth',0.1, 'FaceAlpha',0.2);
    for imod = 1:size(meanFFTStData,2)
        hold on;
        patch([Freq fliplr(Freq)], [squeeze(meanFFTStData(ModFrequencyInd,imod,:))'-squeeze(semFFTStData(ModFrequencyInd,imod,:))'...
            fliplr(squeeze(meanFFTStData(ModFrequencyInd,imod,:))'+squeeze(semFFTStData(ModFrequencyInd,imod,:))')],newDefaultColors(imod,:),'EdgeColor','none','FaceColor',newDefaultColors(imod,:),'LineWidth',0.1, 'FaceAlpha',0.2);
    end
    
    plot(ModFrequencyToPlot,meanFFTStData(ModFrequencyInd,5,ModFreqaxisInd)+0.03,'v','color','k','MarkerFaceColor','k','MarkerSize',7);
    xlim([0 70]);ylim([0 0.3]);
    
    if im == 1
        ylabel('Amplitude (\muV)' );
        legend ('Baseline','6.25','12.5','25','50','100','location','SouthWest','FontSize',9);legend('boxoff')
    end
    
    xlabel('Frequency (Hz)');
    title(ModFreqsToPlot(im) + "Hz",'FontSize',18);
    box off;
end

%%%%% plotting change in amp %%%%%
subplot(plotHandles_3)
set(gca, 'ColorOrder', newDefaultColors, 'NextPlot', 'replacechildren');
errorbar(repmat(ModFrequency,5,1)',meanAmpData,semAmpData,'*-','linewidth',4);
yline(0,'--','color',[0.7 0.7 0.7],'LineWidth',2); hold on;
legend (mod_depString,'location','NorthWest');legend('boxoff');
xticks (ModFrequency);
ylabel('Change in Amplitude (\muV)' );
xlabel('Modulation Frequency (Hz)'); box off;

% %% plotting laterality index %%%
testVals = LI_data.signRank.p(:,5)';
goodtestVals = testVals(LI_data.signRank.h(:,5));
goodFreq = ModFrequency( LI_data.signRank.h(:,5));

h = subplot(plotHandles_4);
yline(0,'--','color',[0.7 0.7 0.7],'LineWidth',2); hold on;
errorbar(ModFrequency,Li_Median(:,5),Li_MedianSem(:,5),Li_MedianSem(:,5),'.','LineWidth',2,'MarkerSize',15,'color',[0.3 0.3 0.3]);
hold on;
c = linspace(1,50,length(ModFrequency));
scatter(ModFrequency,Li_Median(:,5),140,c,'fill');

for ival = 1:length(goodFreq)
    jfreq = goodFreq(ival);
    pvals = goodtestVals(ival);
    if pvals>0.01
        plot(jfreq, 0.185, '*m');
    else
        plot(jfreq-1, 0.185, '*m'); hold on;
        plot(jfreq+1, 0.185, '*m');
    end
    hold on;
end

ylim([-0.1 0.2]);
xticks(ModFrequency);colormap(h,'turbo');
xlabel('Modulation Frequency (Hz)');
ylabel('Laterality Index at 100 % Modulation Depth');

subNum = [ ' N = ' num2str(NSub)];
annotation("textbox",[.70 .30 .1 .1],'String',subNum,'FontSize',15,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.015 .86 .1 .1],'String','A','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.015 .35 .1 .1],'String','B','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.47 .35 .1 .1],'String','C','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.76 .35 .1 .1],'String','D','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');

end

function [Li_Mean,Li_Sem,Li_Median,Li_medianSE,CI,signRankTest] = getLateralityIndex(data,goodElec_Left,goodElec_Right)

Left_H_Mean = squeeze(mean(data(:,goodElec_Left,:,:,:,:),2,'omitNan'));
Right_H_Mean =squeeze(mean(data(:,goodElec_Right,:,:,:,:),2,'omitNan'));

Li_sub = double.empty(0,0,0);

for isub = 1:size(Left_H_Mean,1)
    for iMF = 1:size(Left_H_Mean,2)
        for iMD = 1:size(Left_H_Mean,3)
            num = squeeze(Right_H_Mean(isub,iMF,iMD)- Left_H_Mean(isub,iMF,iMD));
            den = squeeze(Right_H_Mean(isub,iMF,iMD)+Left_H_Mean(isub,iMF,iMD));
            Li_sub(isub,iMF,iMD) = num/den;
        end
    end
end

ts = tinv([0.025  0.975],size(Li_sub,1)-1);      % T-Score
Li_Mean = squeeze(mean(Li_sub,1));% omitnan not needed as these are mean of only good electrodes of good subjects
Li_std = squeeze(std(Li_sub,[],1));
Li_Sem = Li_std./sqrt(size(Left_H_Mean,1));
Li_Median= squeeze(median(Li_sub,1));

for iMF = 1:size(Left_H_Mean,2)
    for iMD = 1:size(Left_H_Mean,3)
        rng('default');
        Li_medianSE(iMF,iMD) = getSEMedian(squeeze(Li_sub(:,iMF,iMD)));
        CI(iMF,iMD,:)  = bootci(size(Li_sub,1), {@median, Li_sub(:,iMF,iMD)},'type','normal');
        % CI(iMF,iMD,:) = Li_Mean(iMF,iMD)+ts.*Li_Sem(iMF,iMD);
        [signRankTest.p(iMF,iMD,:), signRankTest.h(iMF,iMD,:)] = signrank(squeeze(Li_sub(:,iMF,iMD)),0,'tail','right','alpha',0.05);
    end
end

end