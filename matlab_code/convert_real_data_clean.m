function convert_real_data_clean(varargin)
% CONVERT_REAL_DATA_CLEAN 清理并重新转换轨道检测数据为正确的 CSV
%
% 该函数会：
% 1. 删除 real_data 中所有 .csv.csv 文件
% 2. 重新转换所有 .csv.bin 文件为 .csv
%
% 可选参数：
%   'SourceFolder' - 输入文件夹路径
%   'OutputFolder' - 输出文件夹路径

    p = inputParser;
    scriptDir = fileparts(mfilename('fullpath'));
    
    defaultSourceFolder = fullfile(scriptDir, '轨道检测数据');
    defaultOutputFolder = fullfile(scriptDir, 'real_data');
    
    addParameter(p, 'SourceFolder', defaultSourceFolder, @ischar);
    addParameter(p, 'OutputFolder', defaultOutputFolder, @ischar);
    parse(p, varargin{:});
    
    sourceFolder = p.Results.SourceFolder;
    outputFolder = p.Results.OutputFolder;
    
    if ~isfolder(sourceFolder)
        error('输入文件夹不存在: %s', sourceFolder);
    end
    
    if ~isfolder(outputFolder)
        mkdir(outputFolder);
        fprintf('已创建输出文件夹: %s\n', outputFolder);
    end
    
    % 删除所有 .csv.csv 文件
    badFiles = dir(fullfile(outputFolder, '*.csv.csv'));
    if ~isempty(badFiles)
        fprintf('发现 %d 个错误的 .csv.csv 文件，正在删除...\n', numel(badFiles));
        for i = 1:numel(badFiles)
            delete(fullfile(outputFolder, badFiles(i).name));
        end
        fprintf('已删除所有 .csv.csv 文件。\n');
    end
    
    % 查找所有 .csv.bin 文件
    pattern = fullfile(sourceFolder, '*.csv.bin');
    files = dir(pattern);
    
    if isempty(files)
        error('在输入文件夹中未找到 .csv.bin 文件: %s', sourceFolder);
    end
    
    fprintf('共找到 %d 个待转换文件。\n', numel(files));
    
    successCount = 0;
    failCount = 0;
    
    for i = 1:numel(files)
        sourceFile = fullfile(sourceFolder, files(i).name);
        sourceName = files(i).name;
        
        % 正确提取基名：去掉 .csv.bin
        if endsWith(sourceName, '.csv.bin', 'IgnoreCase', true)
            baseName = extractBefore(sourceName, '.csv.bin');
        else
            [~, baseName, ~] = fileparts(sourceName);
        end
        
        % 确保输出为 .csv
        if ~endsWith(baseName, '.csv', 'IgnoreCase', true)
            baseName = [baseName, '.csv'];
        end
        
        outputFile = fullfile(outputFolder, baseName);
        
        try
            % 直接读取并写入，不调用 convert_bin_to_csv
            [data, time, ~, ~] = read_vib_data(sourceFile);
            
            if isempty(data) || isempty(time)
                error('读取的数据或时间序列为空');
            end
            
            T = table(time(:), data(:), 'VariableNames', {'Time_s', 'Displacement_nm'});
            writetable(T, outputFile);
            
            fprintf('成功: %s -> %s\n', sourceName, baseName);
            status = '成功';
            successCount = successCount + 1;
        catch ME
            fprintf('失败: %s - %s\n', sourceName, ME.message);
            status = ['失败: ' ME.message];
            failCount = failCount + 1;
        end
    end
    
    fprintf('\n转换完成。成功: %d，失败: %d。\n', successCount, failCount);
end
