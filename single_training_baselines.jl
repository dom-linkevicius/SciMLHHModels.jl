using SciMLHHModels
using DeepPumas
using CairoMakie
using StatsBase
using StableRNGs
using Serialization
using KissSmoothing
using Random
using StableRNGs

## kv11 fit is prepped
## kv12 fit is prepped
## kv13 fit is prepped
## kv14 fit is prepped
## kv15 fit is prepped
## kv16 fit is prepped
## kv17 sampled differently, skip for now
## kv18 fit is prepped
## kv21 fit is prepped
## kv22 fit is prepped
## kv31 fit is prepped
## kv32 fit is prepped
## kv33 fit is prepped
## kv34 fit is skipped because it's too weird
## kv41 fit is prepped
## kv42 fit is prepped
## kv43 fit is prepped
## kv51 NOT ENOUGH DATA
## kv61 NOT ENOUGH DATA
## kv62 NOT ENOUGH DATA
## kv63 NOT ENOUGH DATA
## kv64 NOT ENOUGH DATA
## kv71 NOT ENOUGH DATA AT 35°C
## kv72 NOT ENOUGH DATA AT 35°C
## kv73 NOT ENOUGH DATA AT 25°C/35°C
## kv74 NOT ENOUGH DATA
## kv8-9 NOT ENOUGH DATA
## kv101 fit is prepped
## kv102 fit is prepped
## kv111-112 NOT ENOUGH DATA
## kv121 fit is prepped
## kv123 fit is prepped

rng_seed = 2;
denoiser(x) = denoise(x, factor = 1.0)[1];
downsampler_M4(t, s, nbins) = M4downsample(t, s, nbins);
downsampler_none(t, s, nbins) = (t, s);

z_vec = zeros(21)
i_mat = Float64.(I(21))

nt_ctypes = (
    kv11 = ("kv11" , z_vec,       :kv11,  "Kv1.1"),
    kv12 = ("kv12" , i_mat[1,:],  :kv12,  "Kv1.2"),
###    kv13 = ("kv13" , i_mat[2,:],  :kv13,  "Kv1.3"),
###    kv14 = ("kv14" , i_mat[3,:],  :kv14,  "Kv1.4"),
    kv15 = ("kv15" , i_mat[4,:],  :kv15,  "Kv1.5"),
###    kv16 = ("kv16" , i_mat[5,:],  :kv16,  "Kv1.6"),
###    kv18 = ("kv18" , i_mat[6,:],  :kv18,  "Kv1.8"),
###    kv21 = ("kv21" , i_mat[7,:],  :kv21,  "Kv2.1"),
###    kv22 = ("kv22" , i_mat[8,:],  :kv22,  "Kv2.2"),
    kv31 = ("kv31" , i_mat[9,:],  :kv31,  "Kv3.1"),
###    kv32 = ("kv32" , i_mat[10,:], :kv32,  "Kv3.2"),
    kv33 = ("kv33" , i_mat[11,:], :kv33,  "Kv3.3"),
    kv34 = ("kv34" , i_mat[12,:], :kv34,  "Kv3.4"),
###    kv41 = ("kv41" , i_mat[13,:], :kv41,  "Kv4.1"),
###    kv42 = ("kv42" , i_mat[14,:], :kv42,  "Kv4.2"),
    kv43 = ("kv43" , i_mat[15,:], :kv43,  "Kv4.3"),
###    kv71 = ("kv71" , i_mat[16,:], :kv71,  "Kv7.1"),
###    kv73 = ("kv73" , i_mat[17,:], :kv73,  "Kv7.3"),
###    kv101= ("kv101", i_mat[18,:], :kv101, "Kv10.1"),
###    kv102= ("kv102", i_mat[19,:], :kv102, "Kv10.2"),
###    kv121= ("kv121", i_mat[20,:], :kv121, "Kv12.1"),
###    kv123= ("kv123", i_mat[21,:], :kv123, "Kv12.3"),
)

data_all = load_process_split_all_data(
    nt_ctypes,
    rng_seed,
    denoiser,
    downsampler_M4;
    ###downsampler_none;
    verbose = false,
    exclude_outliers = true,
    exclude_negatives = true,
    outlier_cutoff = 0.05,
    protocols = [:act, :dea, :ina, :rec],
    downsampler_bins = (          ### sample 60 bins/sec
        Activation = 30,          ### Activation clamp is 500m
        Deactivation = [18; 12], ### Deactivation 1st clamp is 300ms, second is 200ms 
        Inactivation = [90; 6], ### Inactivation first clamp is 1500ms, second clamp is 100ms 
        Recovery = [90; 12],      ### Recovery first clamp is 1500ms, second clamp is either 150ms or 200ms, varies,
    ),
);

validation_data = map(data_all) do k
    k.validation_data
end;

models = (
    kv11 = (baseline = kv11_bl_model, ref = kv11_bl_ref_model, iterations=200),
    kv12 = (baseline = kv12_bl_model, ref = kv12_bl_ref_model, iterations=200),
    kv15 = (baseline = kv15_bl_model, ref = kv15_bl_ref_model, iterations=200),
    kv31 = (baseline = kv31_bl_model, ref = kv31_bl_ref_model, iterations=200),
    kv33 = (baseline = kv33_bl_model, ref = kv33_bl_ref_model, iterations=800),
    kv34 = (baseline = kv34_bl_model, ref = kv34_bl_ref_model, iterations=200),
    kv43 = (baseline = kv43_bl_model, ref = kv43_bl_ref_model, iterations=200),
);


rmses = map(keys(models)) do m

    fpm_baseline = fit(
        models[m][:baseline],
        validation_data[m],
        sample_params(models[m][:baseline], rng = StableRNG(rng_seed)),
        JointMAP(),
        optim_options = (; iterations = models[m][:iterations], store_trace = true, allow_f_increases = true),
    );

    fpm_ref = fit(
        models[m][:ref],
        validation_data[m],
        sample_params(models[m][:ref], rng = StableRNG(rng_seed)),
        JointMAP(),
        optim_options = (; iterations = models[m][:iterations], store_trace = true, allow_f_increases = true),
    );

    rmse_baseline = rmse(fpm_baseline);
    rmse_ref      = rmse(fpm_ref);

    (baseline = rmse_baseline, ref = rmse_ref)
end

rmses_nt = NamedTuple{keys(models)}(rmses)
serialize("Baseline_results/baseline_results.jls", rmses_nt)
