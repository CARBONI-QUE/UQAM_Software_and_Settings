siteData(1).name    =  {'MCGILL_1'};
siteData(1).estYear =  2025;
siteData(2).name    =  {'UQAM_5'};
siteData(2).estYear =  2026;
siteData(3).name    =  {'UQAM_4'};
siteData(3).estYear =  2026;
siteData(4).name    =  {'UQAM_3'};
siteData(4).estYear =  2025;
siteData(5).name    =  {'UQAM_2'};
siteData(5).estYear =  2025;
siteData(6).name    =  {'UQAM_1'};
siteData(6).estYear =  2024;

for cntSites = 1:length(siteData)
    siteID = siteData(cntSites).name;
    for yearIn = siteData(cntSites).estYear:year(datetime)
        % wait for the time period between xx:15->xx: 27 
        %  or xx:45 -> xx:57 to start processing
        % The idea is that we don't want to have this process
        % delete clean stage 1,2, or 3 during the regular processing run
        % so if the calcs should start and finish (<2min) during the period
        % when the regular calcs are not running
        while minute(datetime) < 15 || ...
               minute(datetime) > 27 && minute(datetime) < 45 ||...
               minute(datetime) > 57            
            pause(10)
        end
        fr_automated_cleaning(yearIn,siteID,[1 2 7 8]);
    end
end