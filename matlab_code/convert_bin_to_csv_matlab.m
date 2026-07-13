function convert_bin_to_csv_matlab(sourceFolder, outputFolder)
% CONVERT_BIN_TO_CSV_MATLAB 从外部调用者视角批量转换 .csv.bin 为 .csv
%
% 输入参数:
%   sourceFolder - 包含 .csv.bin 的输入文件夹
%   outputFolder - CSV 输出文件夹
%
% 说明:
%   该函数仅作为批处理转换入口，内部复用 batch_convert_real_data。
%   适合 notebook、Python 或其他外部脚本调用时生成所需 CSV。

    if nargin < 1 || isempty(sourceFolder)
        error('sourceFolder 不能为空。');
    end
    if nargin < 2 || isempty(outputFolder)
        error('outputFolder 不能为空。');
    end
    
    batch_convert_real_data('SourceFolder', sourceFolder, 'OutputFolder', outputFolder);
end
