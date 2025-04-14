using SciMLHHModels
using KissSmoothing
using LinearAlgebra
using Serialization
using CairoMakie

## kv11 prepped
## kv12 prepped
## kv13 prepped
## kv14 prepped
## kv15 prepped
## kv16 prepped
## kv17 sampled differently, resolve and add
## kv18 prepped
## kv21 prepped
## kv22 prepped
## kv31 prepped
## kv32 prepped
## kv33 prepped
## kv34 prepped
## kv41 prepped
## kv42 prepped
## kv43 prepped
## kv51 NOT ENOUGH DATA
## kv61 NOT ENOUGH DATA
## kv62 NOT ENOUGH DATA
## kv63 NOT ENOUGH DATA
## kv64 NOT ENOUGH DATA
## kv71 prepped
## kv72 add?
## kv73 prepped
## kv74 NOT ENOUGH DATA
## kv8-9 NOT ENOUGH DATA
## kv101 prepped
## kv102 prepped
## kv111 add?
## kv112 NOT ENOUGH DATA
## kv113 NOT ENOUGH DATA
## kv121 prepped
## kv123 prepped

rng_seed = 2;
denoiser(x) = denoise(x, factor=1.0)[1];
downsampler_M4(t, s, nbins) = M4downsample(t, s, nbins);

z_vec = zeros(21)
i_mat = Float64.(I(21))

nt_ctypes = (
    kv11=("kv11", z_vec, :kv11, "Kv1.1"),
    kv12=("kv12", i_mat[1, :], :kv12, "Kv1.2"),
    kv13=("kv13", i_mat[2, :], :kv13, "Kv1.3"),
    kv14=("kv14", i_mat[3, :], :kv14, "Kv1.4"),
    kv15=("kv15", i_mat[4, :], :kv15, "Kv1.5"),
    kv16=("kv16", i_mat[5, :], :kv16, "Kv1.6"),
    kv18=("kv18", i_mat[6, :], :kv18, "Kv1.8"),
    kv21=("kv21", i_mat[7, :], :kv21, "Kv2.1"),
    kv22=("kv22", i_mat[8, :], :kv22, "Kv2.2"),
    kv31=("kv31", i_mat[9, :], :kv31, "Kv3.1"),
    kv32=("kv32", i_mat[10, :], :kv32, "Kv3.2"),
    kv33=("kv33", i_mat[11, :], :kv33, "Kv3.3"),
    kv34=("kv34", i_mat[12, :], :kv34, "Kv3.4"),
    kv41=("kv41", i_mat[13, :], :kv41, "Kv4.1"),
    kv42=("kv42", i_mat[14, :], :kv42, "Kv4.2"),
    kv43=("kv43", i_mat[15, :], :kv43, "Kv4.3"),
    #kv71=("kv71", i_mat[16, :], :kv71, "Kv7.1"),
    #v73=("kv73", i_mat[17, :], :kv73, "Kv7.3"),
    kv101=("kv101", i_mat[18, :], :kv101, "Kv10.1"),
    kv102=("kv102", i_mat[19, :], :kv102, "Kv10.2"),
    kv121=("kv121", i_mat[20, :], :kv121, "Kv12.1"),
    kv123=("kv123", i_mat[21, :], :kv123, "Kv12.3"),
);


data_all = load_process_split_multiple_folders(
    "Data_raw/",
    nt_ctypes,
    rng_seed,
    denoiser,
    downsampler_M4;
    verbose=false,
    exclude_outliers=true,
    exclude_negatives=true,
    outlier_cutoff=0.05,
    protocols=[:act, :dea, :ina, :rec],
    downsampler_bins=(          ### sample 60 bins/sec
        Activation=30,          ### Activation clamp is 500m
        Deactivation=[18; 12],  ### Deactivation 1st clamp is 300ms, second is 200ms 
        Inactivation=[90; 6],   ### Inactivation first clamp is 1500ms, second clamp is 100ms 
        Recovery=[90; 12],      ### Recovery first clamp is 1500ms, second clamp is either 150ms or 200ms, varies,
    ),
    training=0.6,
    validation=0.2,
    test=0.2
);

serialize("Data_processed/all_data.jls", data_all)


data_all_unstacked = load_process_split_multiple_folders(
    "Data_raw/",
    nt_ctypes,
    rng_seed,
    denoiser,
    downsampler_M4;
    stack=false,
    verbose=false,
    exclude_outliers=true,
    exclude_negatives=true,
    outlier_cutoff=0.05,
    protocols=[:act, :dea, :ina, :rec],
    downsampler_bins=(          ### sample 60 bins/sec
        Activation=30,          ### Activation clamp is 500m
        Deactivation=[18; 12],  ### Deactivation 1st clamp is 300ms, second is 200ms 
        Inactivation=[90; 6],   ### Inactivation first clamp is 1500ms, second clamp is 100ms 
        Recovery=[90; 12],      ### Recovery first clamp is 1500ms, second clamp is either 150ms or 200ms, varies,
    ),
    training=0.6,
    validation=0.2,
    test=0.2
);

serialize("Data_processed/all_data_unstacked.jls", data_all_unstacked)

hdf5_data, fnames = SciMLHHModels.load_folder("Data_raw/kv11");
fg_proc = plot_data_processing(hdf5_data[255], w=1400, h=600)
save("Plots_model_v2_7_cells_no_kv18_kv42_kv123/data_processing.png", fg_proc, px_per_unit=3)