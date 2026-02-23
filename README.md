# SciMLHHModels.jl

This repository contains the code used in https://www.biorxiv.org/content/10.1101/2025.04.24.650426v1

Briefly, the data processing is done in `process_data.jl` (see `load_process_split_multiple_folders`) and then the fitting is split into two different model types:
1. One SciML model per Kv channel type, done in `training_split.jl`
2. One SciML model for all Kv types, done in `training_analysis.jl`
Subsequent analyses are done in `training_analysis.jl`.

The dataset used to produce the results can be found at https://doi.org/10.7488/ds/8052

For any more questions please raise an issue in this repository.
