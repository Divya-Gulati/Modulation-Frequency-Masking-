function plotFigure2(Processed_Data,ModFrequencyToPlot,GroupNumberToProcess,CommonMontageFolder,capType)

ModFrequency = 22:6:58;
ModFrequencyInd = ModFrequencyToPlot==ModFrequency;

% getting EEG channel names and location 
channelLocs = load(fullfile([CommonMontageFolder 'Montages\Layouts\' capType '\' [capType 'Labels.mat']]),'montageLabels');
eegLabels = channelLocs.montageLabels(:,2);
channelInfo = load(fullfile([CommonMontageFolder '\Montages\Layouts\' capType '\' capType]));
channelInfo = channelInfo.chanlocs;

[~,~,electrodeArray,~] = electrodePositionOnGrid(1,'EEG',[],6);

[numRows,numCols] = size(electrodeArray);

% taking average across subjects %
meanTFData = squeeze(mean(Processed_Data.PowerChangeTF,1,'omitNan'));
NSub = size(Processed_Data.PowerChangeTF,1);
plotTFData = squeeze(meanTFData(:,ModFrequencyInd,:,:));
meanChangeinAmp = squeeze(mean(Processed_Data.ChangeInAmp,1,'omitNan'));

f = figure;
f.WindowState = 'Maximized';
plotHandlesTF = getPlotHandles_subplots(electrodeArray,numRows,numCols,[0.02 0.05 0.5 0.92],0.002,0.004);
plotHandles = getPlotHandles(1,1,[0.64 0.07 0.3 0.905],0.001,0.003);
plotHandles_inset = getPlotHandles(1,1,[0.4 0.028 0.15 0.282],0.001,0.003);


for ichannelNum = 1:size(plotTFData,1)
    [row,column] = electrodePositionOnGrid(ichannelNum,'EEG',[],6);
    subplot(plotHandlesTF(row,column));
    
    pcolor(Processed_Data.TfTimeAxis,Processed_Data.TfFreqAxis,squeeze(plotTFData(ichannelNum,:,:))');
    
    shading ('interp');

    xline(plotHandlesTF(row,column),0,'k--','linewidth',1.3);
    xline(plotHandlesTF(row,column),0.8,'k--','linewidth',1.3);
    
    if ichannelNum <64
        set(plotHandlesTF(row,column),'YTickLabel',[])
        set(plotHandlesTF(row,column),'XTickLabel',[])
    end
    
   set(plotHandlesTF(row,column),'YLim',[0 60],'XLim',[-0.15 0.95]);
   caxis(plotHandlesTF(row,column),[-12 12]);%caxis(plotHandlesTF(row,column),[-10 8]);
   colormap('jet');
   
    if ichannelNum == 64
        ylabel(plotHandlesTF(row,column),'Frequency (Hz)');
        xlabel(plotHandlesTF(row,column),'Time(sec)');
    end
    
    box off;
end

c = colorbar(plotHandlesTF(row,column));
c.Label.String = '\Delta Power (dB)';
c.Position = c.Position +[0.025 -0.005 0.001 0.001];
c.Ticks  = [-6 0 6];
c.FontSize = 8;
c.Label.FontSize = 8;
box(c,'off');
yticks(plotHandlesTF(row,column),[0 20 40 60])


%%%%%%%% Change in Amp plotting %%%%%%%%%
subplot(plotHandles); 

% rearranging meanChangeinAmp according to electrode grouping 
[~,GroupedElectrodes] = getElectrodeGroups;

ElecOrder = sortData(meanChangeinAmp,ModFrequencyInd,GroupedElectrodes);

imagesc(meanChangeinAmp(ElecOrder,:));yticks(1:64);
yticklabels(eegLabels(ElecOrder));
xticks(1:7);
xticklabels(22:6:58);set(gca,'TickLength',[0 0]);
box off;
xlabel('Modulation Frequency (Hz)');
set(gca,'colormap',jet);
caxis([-0.1 0.3]);
cm = colorbar;
cm.Label.String = 'Change in Amplitude (\muV)';set(cm,'FontSize',15,'FontName','Helvetica');
box(cm,'off');

% highlighting grouped electrodes
AllcolorArray = [140 140 140;171 130 157;130 171 141;179 64 140;64 179 79;209 6 148;6 209 81;41 186 237; 242 97 20]./255;
AllGroupsToHighlight = 1:9;
highlightGroup(AllGroupsToHighlight,GroupedElectrodes,ElecOrder,AllcolorArray);


% plotting electrode location on a topoplot %
markerType = '.';
colorArray = AllcolorArray([GroupNumberToProcess],:);
electrodeSize = 37;
highlightTopoplot(GroupNumberToProcess,GroupedElectrodes,plotHandles_inset,channelInfo,colorArray,markerType,electrodeSize,1);

markerType = '.';
AllColorSubset = AllcolorArray([1:7],:);
electrodeSize = 12;
highlightTopoplot(1:7,GroupedElectrodes,plotHandles_inset,channelInfo,AllColorSubset,markerType,electrodeSize,0);

subNum = [ ' N = ' num2str(NSub)];
annotation("textbox",[.38 .84 .1 .1],'String',subNum,'FontSize',15,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.02 .905 .1 .1],'String','A','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');
annotation("textbox",[.60 .905 .1 .1],'String','B','FontSize',17,'FontWeight','Bold','EdgeColor','none','FontName','Helvetica');

end

function [plotHandles,gridPos] = getPlotHandles_subplots(electrodeArray,numRows,numCols,gridPos,gapX,gapY,removeLabels)

if ~exist('numRows','var');           numRows=10;                       end
if ~exist('numCols','var');           numCols=10;                       end
if ~exist('gridPos','var');           gridPos=[0.1 0.1 0.85 0.55];      end
if ~exist('gapX','var');              gapX=0.005;                       end
if ~exist('gapY','var');              gapY=gapX;                        end
if ~exist('removeLabels','var');      removeLabels=1;                   end

width = (gridPos(3) - (numCols-1)*gapX)/numCols;
height= (gridPos(4) - (numRows-1)*gapY)/numRows;

plotHandles = zeros(numRows,numCols);
for i=1:numRows
    yPos = gridPos(2)+(height+gapY)*(numRows-i);
    for j=1:numCols
        if electrodeArray(i,j) == 0
            continue
        else
            xPos = gridPos(1)+ (width+gapX)*(j-1);
            plotHandles(i,j) = subplot('position',[xPos yPos width height]);
        end
    end
end

for i=1:numRows
    for j=1:numCols
        if electrodeArray(i,j) == 0
            continue
        else
            if (i==numRows && j==1)
            else
                if removeLabels
                    set(plotHandles(i,j),'XTickLabel',[],'YTickLabel',[]);
                end
            end
        end
    end
end
end

function ElecOrder = sortData(meanChangeinAmp,ModFrequencyInd,GroupedElectrodes)

% sort electrodes in each group according the change in Amplitude value for
% change in Amplitude at selected modulation frequency
allVals = meanChangeinAmp(:,ModFrequencyInd);
for igroup = 1:length(GroupedElectrodes)
    selectedElecs = GroupedElectrodes{1, igroup};
    temp = allVals(selectedElecs);
    [~,sorted_ids] = sort(temp,'ascend');
    ElecIds{igroup} = selectedElecs(sorted_ids);
end

ElecOrder = [ElecIds{ : }];

end

function highlightGroup(GroupNumberToHighlight,GroupedElectrodes,ElecOrder,colorArray)
ax = gca; 

for ihigh = 1:length(GroupNumberToHighlight)
    Gnum = GroupNumberToHighlight(ihigh);
    ElecNums= GroupedElectrodes{Gnum};
    lengthElecNums(ihigh) = length(ElecNums);
    logical_array = ismember(ElecOrder,ElecNums);
    indices = find(logical_array);% Find the indices where vector elements are found
    for ilen = 1:lengthElecNums(ihigh)
        rgb_str = ['\color[rgb]{' num2str(colorArray(ihigh,1)) ',' num2str(colorArray(ihigh,2)) ',' num2str(colorArray(ihigh,3)) '}'];
        ax.YTickLabel{indices(ilen)} = [rgb_str ax.YTickLabel{(indices(ilen))}];
    end
end

lenNonSort = length(ElecOrder)-sum(lengthElecNums);
for ilen = 1:lenNonSort
    rgb_str = ['\color[rgb]{' num2str(0.4) ',' num2str(0.4) ',' num2str(0.4) '}'];% Create the LaTeX color command using the RGB values
    ax.YTickLabel{ilen} = [rgb_str ax.YTickLabel{(ilen)}];
end

end

function highlightTopoplot(GroupNumberToHighlight,GroupedElectrodes,plotHandles,channelInfo,colorArray,markerType,electrodeSize,BaseTopoFlag)

topoplot_style=  'both';
%%%%%%%%% plotting final topoplots %%%%%%%%%%%
subplot(plotHandles)
if BaseTopoFlag == 1
    topoplot([],channelInfo,'electrodes','on','style',topoplot_style,'emarker',{'o',[0.3 0.3 0.3],1.9,1},'plotrad',0.65,'headrad',0.6,'hcolor','k');hold on;
end

hold on;
for ilen= 1:length(GroupNumberToHighlight)
    MarkElec =GroupedElectrodes{GroupNumberToHighlight(ilen)};
    topoplot([],channelInfo,'electrodes','on','style',topoplot_style,'emarker',{markerType,colorArray(ilen,:),electrodeSize,1},'plotchans',MarkElec,'plotrad',0.65,'headrad',0.6,'hcolor','k');
    hold on;
end

end

