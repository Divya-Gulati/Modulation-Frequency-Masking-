function PlotModelFits(PlotData,TargetTF,TFList,ConList)

colorArray = [186 32 70]./255;
newDefaultColors = [0.3855 0.6525 0.9680; 0.0618 0.8018 0.8415;0.5582 0.9969 0.0832];
newgColors =flipud(newDefaultColors);

f = figure;f.Position = [50 100 1500 400];
plotHandles_a= getPlotHandles(1,3,[0.085 0.17 0.6 0.68],0.023,0.08,0);
plotHandles_b= getPlotHandles(1,1,[0.75 0.17 0.18 0.68],0.023,0.08,0);

good_freqList = setdiff(TFList,TargetTF);
tf_index = find(TFList == TargetTF);

for imodel= 1:size(PlotData,2)
    clearvars Data
    Data = PlotData;
    plotHandles = plotHandles_b;
    
    subplot(plotHandles(1,1))
    
    data = (Data.mean_SuppressionProfile);
    stdData = squeeze(Data.sem_SuppressionProfile);
    
    errorbar(good_freqList,data,stdData,stdData,'v','color',colorArray(1,:),'MarkerSize',8,'MarkerFaceColor',colorArray(1,:),'linewidth',2);
    xticks(good_freqList);xticklabels(good_freqList);
    hold on; plot(good_freqList(1:tf_index-1),data(1:tf_index-1),':','color',colorArray(1,:),'linewidth',2.5);
    hold on; plot(good_freqList(tf_index:end),data(tf_index:end),':','color',colorArray(1,:),'linewidth',2.5);
    
    ylabel('Supression Values');
    xlabel('Modulation Frequency of Mask (Hz)');

    text(45,0.15 ,"CutOff = " +num2str(round(Data.mean_goodParams(1,3),2))+"Hz",'Color',colorArray(1,:));

    ylim([0.1 1.02]);
    box off;
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %maxScale = max(Data.mean_good_fitted_data,[],'all');
    
    plotHandles=plotHandles_a;
    for iConL = 1:size(Data.mean_exp_obt_data,1)
        subplot(plotHandles(1,iConL))
        for iConR = 1:size(Data.mean_exp_obt_data,2)
            plot(good_freqList,squeeze(Data.mean_exp_obt_data(iConL,iConR,:)),'o','color',newgColors(iConR,:),'lineWidth',2,'MarkerSize',6,'MarkerFaceColor',newgColors(iConR,:));
            hold on;
        end
        for iConR = 1:size(Data.mean_exp_obt_data,2)
            hold on;
            plot(good_freqList(1:tf_index-1),squeeze(Data.mean_good_fitted_data(iConL,iConR,(1:tf_index-1))),':','color',newgColors(iConR,:),'lineWidth',2,'MarkerSize',6);
        end
        
        for iConR = 1:size(Data.mean_exp_obt_data,2)
            hold on;
            plot(good_freqList(tf_index:end),squeeze(Data.mean_good_fitted_data(iConL,iConR,(tf_index:end))),':','color',newgColors(iConR,:),'lineWidth',2,'MarkerSize',6);
        end
        
        for iConR = 1:size(Data.mean_exp_obt_data,2)
            hold on;
            patch([good_freqList(1:tf_index-1) fliplr(good_freqList(1:tf_index-1))], ...
                [squeeze(Data.mean_good_fitted_data(iConL,iConR,(1:tf_index-1)))'-squeeze(Data.sem_good_fitted_data(iConL,iConR,(1:tf_index-1)))'...
                fliplr(squeeze(Data.mean_good_fitted_data(iConL,iConR,(1:tf_index-1)))'+squeeze(Data.sem_good_fitted_data(iConL,iConR,(1:tf_index-1)))')],...
                newgColors(iConR,:),'EdgeColor','none','FaceColor',newgColors(iConR,:),'LineWidth',0.2, 'FaceAlpha',0.2);
            
            hold on;
            
            patch([good_freqList(tf_index:end) fliplr(good_freqList(tf_index:end))], ...
                [squeeze(Data.mean_good_fitted_data(iConL,iConR,(tf_index:end)))'-squeeze(Data.sem_good_fitted_data(iConL,iConR,(tf_index:end)))'...
                fliplr(squeeze(Data.mean_good_fitted_data(iConL,iConR,(tf_index:end)))'+squeeze(Data.sem_good_fitted_data(iConL,iConR,(tf_index:end)))')],...
                newgColors(iConR,:),'EdgeColor','none','FaceColor',newgColors(iConR,:),'LineWidth',0.2, 'FaceAlpha',0.2);
        end
        
        ylim([-0.05 0.25])
        xticks([22 28 34 46 52 58]);
        
        
        if iConL ~= 1
            set(gca,'yticklabels',[]);
        end
        
        if iConL == 1
            ylabel({'Change in Amplitude at 40Hz (\muV)'});
        end
   

        title ("Target at " +ConList(iConL)*100 + "%",'Fontweight','bold','FontSize',15);

        if iConL == 1
            legend('0- Obs','25- Obs','50- Obs','0- Fit','25- Fit','50- Fit','Location','best','Fontweight','bold');
            xlabel('Modulation Frequency of Mask (Hz)');
        end

        if  iConL == size(Data.mean_exp_obt_data,1)
            text(37,0.-0.03 ,"GoodFitsSubjects = " +num2str(round(100*Data.goodSubjectPercent,1))+"%");
            text(44.5,0 ,"ExpVar_a_v_g = " +num2str(round(mean(Data.goodSubjectsExpVar),2)));
        end

        box off;
    end
    
end
annotation(gcf,'textarrow',...
    [0.037 0.1] ,[0.85 0.5],...
    'String','A', 'HeadStyle', 'none', 'LineStyle', 'none',...
    'FontSize',18, 'color','k','FontWeight','bold', 'TextRotation',0,'Fontname','Arial');

annotation(gcf,'textarrow',...
    [0.71 0.1] ,[0.87 0.5],...
    'String','B', 'HeadStyle', 'none', 'LineStyle', 'none',...
    'FontSize',18, 'color','k','FontWeight','bold', 'TextRotation',0,'Fontname','Arial');


end