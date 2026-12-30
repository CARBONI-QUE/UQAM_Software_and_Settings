%% Moving binned spectral data from EP API output folder to the server

% Go through all API output folders
% Sort by date (from the file name, oldest first)
% process only the ones that have not been already processed (keep track)
% go through all group folders and copy binned files
% 
% !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
% This will create duplicate files (same 30-min period has been processed
% multiple times). Only the newest version of each file should be kept.
% !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

siteID = 'MCGILL_1';
structProject = get_TAB_project;
outputPath = fullfile(structProject.sitesPath,siteID,'HighFrequencyData','eddypro_binned_cospectra');
% load the progress list
processProgressListPath = fullfile(structProject.databasePath,'log',sprintf('%s_bin_spectra_progressList.mat',siteID));

if exist(processProgressListPath) %#ok<*EXIST> * do not use 'var' option  here. It does not work correctly
    load(processProgressListPath,'foldersProcessProgressList');
else
    foldersProcessProgressList = [];
end

allFolders = dir(fullfile(structProject.EPAPI_output,siteID,'20*'));
% sort in ascending order
[~,indSorted] = sort({allFolders.name});
allFolders = allFolders(indSorted);
for cntFolders = 1:length(allFolders)
    curFolder = fullfile(allFolders(cntFolders).folder,allFolders(cntFolders).name);
    % Find the current folder in the fileProcessProgressList
    indProgressList = findFileInProgressList(allFolders(cntFolders).name, foldersProcessProgressList);
    % if it doesn't exist add a new value
    if indProgressList > length(foldersProcessProgressList)
        foldersProcessProgressList(indProgressList).Name = allFolders(cntFolders).name; %#ok<*AGROW>
        foldersProcessProgressList(indProgressList).Modified = 0;      % datenum(h(i).date);
    end
    % if this folder hasn't been processed before process it now
    if foldersProcessProgressList(indProgressList).Modified < datenum(allFolders(cntFolders).date)
        try
            % find all sub-folders with group data "group_*"
            allGroups = dir(fullfile(curFolder,'group_*'));
            for cntGroups = 1:length(allGroups)
                if allGroups(cntGroups).isdir
                    inputPath = fullfile(allGroups(cntGroups).folder,...
                                      allGroups(cntGroups).name,'eddypro_binned_cospectra');
                    filesToCopy = dir(fullfile(inputPath,'*.csv'));
                    for cntFiles=1:length(filesToCopy)
                        fName = filesToCopy(cntFiles).name;
                        sYear = fName(1:4);
                        sMonth = fName(5:6);
                        outputFolder = fullfile(outputPath,sYear,sMonth);
                        if ~isfolder(outputFolder)
                            mkdir(outputFolder);
                        end
                        fullOutputPath = fullfile(outputFolder,fName);                        
                        fullInputPath  = fullfile(inputPath,fName);
                        copyfile(fullInputPath,fullOutputPath);
                    end               
                end
            end
            foldersProcessProgressList(indProgressList).Modified = datenum(allFolders(cntFolders).date);
        catch ME
            fprintf(2,'\nError processing folder: %s. \n',allGroups(cntGroups).folder);
            fprintf(2,'%s\n',ME.message);
            fprintf(2,'Error on line: %d in %s\n\n',ME.stack(1).line,ME.stack(1).file);
        end
    end
end

save(processProgressListPath,'foldersProcessProgressList')


% this function returns and index pointing to where fileName is in the 
% fileProcessProgressList.  If fileName doesn't exist in the list
% the output is list length + 1
function ind = findFileInProgressList(fileName, filesProcessProgressList)

    ind = [];
    for cntList = 1:length(filesProcessProgressList)
        if strcmp(fileName,filesProcessProgressList(cntList).Name)
            ind = cntList;
            break
        end %  strcmp(fileName,filesProcessProgressList(cntList).Name)
    end % cntList = 1:length(filesProcessProgressList)
    if isempty(ind)
        ind = length(filesProcessProgressList)+1;
    end 
end
