function test_reprocessing_monitorSiteHH

yearIn = 2026;
structProject = get_TAB_project;
siteFolderPath = fullfile(structProject.sitesPath,'Common\monitorSiteLI7x00\hhour');
allFiles = dir(fullfile(siteFolderPath,sprintf('*.%d*',yearIn)));
allFileNames = sort({allFiles(:).name});
destinationPath = 'monitorSites1';
%%

progressListFileName = 'progressList_monitorSites.mat';
if exist(progressListFileName,'file')
    load(progressListFileName,'filesProcessProgressList');
else
    filesProcessProgressList = [];
end

stTime = datetime;
numOfFilesProcessed = 0;
numOfDataPointsProcessed = 0;
for cntFiles = 1:length(allFileNames)
    fileName = char(allFileNames(cntFiles));
    % check if this file needs processing
    indProgressList = findFileInProgressList(fileName, filesProcessProgressList);
        % if it doesn't exist add a new value
    if indProgressList > length(filesProcessProgressList)
        filesProcessProgressList(indProgressList).Name = allFiles(cntFiles).name; %#ok<*AGROW>
        filesProcessProgressList(indProgressList).Modified = 0;      % datenum(h(i).date);
    end
    % if the file modification data change since the last processing then
    % reprocess it
    if filesProcessProgressList(indProgressList).Modified < datenum(allFiles(cntFiles).date) %#ok<*DATNM>
        try
            load(fullfile(siteFolderPath,fileName),'Stats');
            % otherwise process and reset allStats
            allSites = fieldnames(Stats);
            for cntSites = 1:length(allSites)
                siteID = char(allSites(cntSites));
                excludeSites = setdiff(allSites,{siteID, 'TimeVector'});
                if ~strcmpi(siteID,'TimeVector')
                    outputPath = fullfile(biomet_path('yyyy',siteID),destinationPath);
                    db_struct2database(Stats,outputPath,0,excludeSites,[],NaN,[],[]);
                end
            end        
        catch ME
            fprintf(2,'\nError processing file: %s. \n',fileName);
            fprintf(2,'%s\n',ME.message);
            fprintf(2,'Error on line: %d in %s\n\n',ME.stack(1).line,ME.stack(1).file);
        end

        % if there is no errors update records
        numOfFilesProcessed = numOfFilesProcessed + 1;
        numOfDataPointsProcessed = numOfDataPointsProcessed + length(Stats);
        filesProcessProgressList(indProgressList).Modified = datenum(allFiles(cntFiles).date);
        save(progressListFileName,'filesProcessProgressList');
        fprintf('Processed file %3d - %s\n',numOfFilesProcessed,fileName);
    end
end

fprintf('Processed %d files with %d samples in %s.\n',numOfFilesProcessed,numOfDataPointsProcessed,datetime-stTime);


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
