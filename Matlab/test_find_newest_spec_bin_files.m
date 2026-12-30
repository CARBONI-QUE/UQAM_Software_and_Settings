% Find all bin spectra in all recalc folders
% Sort them by time stamps of the time of recalce
% Create a list of file names (full paths) of the latest versions of each 
% 30-min file. Another program will then copy only those (the newest) files

tic
siteID = 'MCGILL_1';
structProject = get_TAB_project;
outputPath = fullfile(structProject.sitesPath,siteID,'HighFrequencyData','eddypro_binned_cospectra');

allFolders = dir(fullfile(structProject.EPAPI_output,siteID,'20*'));
%allFilesToCopy =[];
clear allFilesToCopy
cntAllFilesToCopy = 0;
for cntFolders = 1:length(allFolders)
    curFolder = fullfile(allFolders(cntFolders).folder,allFolders(cntFolders).name);
    try
        % find all sub-folders with group data "group_*"
        allGroups = dir(fullfile(curFolder,'group_*'));
        for cntGroups = 1:length(allGroups)
            if allGroups(cntGroups).isdir
                inputPath = fullfile(allGroups(cntGroups).folder,...
                                  allGroups(cntGroups).name,'eddypro_binned_cospectra');
                filesToCopy = dir(fullfile(inputPath,'*.csv'));
                for cntFiles=1:length(filesToCopy)
                    cntAllFilesToCopy = cntAllFilesToCopy + 1;
                    allFilesToCopy(cntAllFilesToCopy) = filesToCopy(cntFiles);
                end               
            end
        end        
    catch ME
        fprintf(2,'\nError processing folder: %s. \n',allGroups(cntGroups).folder);
        fprintf(2,'%s\n',ME.message);
        fprintf(2,'Error on line: %d in %s\n\n',ME.stack(1).line,ME.stack(1).file);
    end
end

fprintf('\n\nCollected all file names in %6.2f seconds.\n',toc);
%%
tic
cntUnique = 0;
uniqueFiles = struct([]);
while ~isempty(allFilesToCopy)
    allTempFiles = {allFilesToCopy.name};
    curFileName = char(allTempFiles(1));
    indCurHHour = find(startsWith(allTempFiles,curFileName(1:13)));
    [tempStr,mainInd] = sort(allTempFiles(indCurHHour));
    cntUnique = cntUnique + 1;
    if cntUnique == 1
        uniqueFiles= allFilesToCopy(indCurHHour(mainInd(end)));
    else
        uniqueFiles(cntUnique) = allFilesToCopy(indCurHHour(mainInd(end)));
    end
    allFilesToCopy(indCurHHour) = [];
end
fprintf('Extraced unique file names in %6.2f seconds.\n',toc);


