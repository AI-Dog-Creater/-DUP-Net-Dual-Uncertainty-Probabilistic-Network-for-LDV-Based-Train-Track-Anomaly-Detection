function batch_convert_real_data(varargin)
% BATCH_CONVERT_REAL_DATA 批量将轨道检测数据文件夹中的 .csv.bin 文件转换为 CSV
%
% 默认输入目录：当前脚本所在目录下的 "轨道检测数据"
% 默认输出目录：当前脚本所在目录下的 "real_data"
% 输出文件名保持原名，仅把扩展名从 .csv.bin 改为 .csv
%
% 可选参数：
%   'SourceFolder' - 输入文件夹路径
%   'OutputFolder' - 输出文件夹路径
%
% 示例：
%   batch_convert_real_data();
%   batch_convert_real_data('SourceFolder', 'C:\Data\轨道检测数据', 'OutputFolder', 'C:\Data\real_data');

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
    
    pattern = fullfile(sourceFolder, '*.csv.bin');
    files = dir(pattern);
    
    if isempty(files)
        error('在输入文件夹中未找到 .csv.bin 文件: %s', sourceFolder);
    end
    
    fprintf('共找到 %d 个待转换文件。\n', numel(files));
    
    summary = table('Size', [0 3], 'VariableTypes', {'string', 'string', 'string'}, ...
        'VariableNames', {'SourceFile', 'OutputFile', 'Status'});
    
    successCount = 0;
    failCount = 0;
    
    for i = 1:numel(files)
        sourceFile = fullfile(sourceFolder, files(i).name);
        sourceName = files(i).name;
        
        [~, baseName, ~] = fileparts(sourceName);
        baseName = regexprep(baseName, '\.csv$', '', 'ignorecase');
        outputFile = fullfile(outputFolder, [baseName, '.csv']);
        
        try
            [data, time, ~, ~] = read_vib_data(sourceFile);
            
            if isempty(data) || isempty(time)
                error('读取的数据或时间序列为空');
            end
            
            T = table(time(:), data(:), 'VariableNames', {'Time_s', 'Displacement_nm'});
            writetable(T, outputFile);
            fprintf('转换成功: %s -> %s\n', sourceName, [baseName, '.csv']);
            status = '成功';
            successCount = successCount + 1;
        catch ME
            status = ['失败: ' ME.message];
            failCount = failCount + 1;
        end
        
        summary = [summary; {string(sourceFile), string(outputFile), string(status)}];
    end
    
    fprintf('\n转换完成。成功: %d，失败: %d。\n', successCount, failCount);
    
    if successCount > 0
        summaryPath = fullfile(outputFolder, 'batch_convert_summary.csv');
        writetable(summary, summaryPath);
        fprintf('转换汇总已保存到: %s\n', summaryPath);
    end
    
    if nargout == 1
        varargout{1} = summary;
    end
end
