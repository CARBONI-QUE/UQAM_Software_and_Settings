pthSitesFolder = biomet_sites_default;
siteID = 'MCGILL_1';
folderPathIn = fullfile(pthSitesFolder,siteID,'Phenocam');
allPictures = dir(fullfile(folderPathIn,'*.jpg'));
%%
cntMoves = 0;
for cntPics = 1:length(allPictures)
    if ~contains(allPictures(cntPics).name,'current')
        % find the year string
        strYear = extractAfter(allPictures(cntPics).name,[siteID '_']);
        strYear = strYear(1:4);
        %fprintf('%5d  - %s\n',cntPics,strYear)
        if ~strcmp(strYear(1), '2')
            fprintf('     %s\n',allPictures(cntPics).name);
        end
        % create folder if needed
        outputFolder = fullfile(folderPathIn,strYear);
        if ~exist(outputFolder,'dir')
            mkdir(outputFolder);
        end
        try
            movefile(fullfile(folderPathIn,allPictures(cntPics).name),...
                 fullfile(outputFolder,allPictures(cntPics).name));
            cntMoves = cntMoves +1;
        catch ME
            fprintf('Could not move: %s\n',fullfile(folderPathIn,allPictures(cntPics).name));
        end
    end
end
fprintf('Moved %d out of %d pictures.\n',cntMoves,length(allPictures))