using SciMLHHModels
using DeepPumas
using CairoMakie
using StatsBase
using Serialization
using KissSmoothing
using StableRNGs
using HypothesisTests
using DataFrames


rng_seed = 2;
λ_reg = 7e1
model = separate_inf_2tau_no_g_model(λ_reg);
denoiser(x) = denoise(x, factor = 1.0)[1];
downsampler_M4(t, s, nbins) = M4downsample(t, s, nbins);
downsampler_none(t, s, nbins) = (t, s);
dir = "Trained_models_all/";
downsampler_bins = (Activation = 80, Deactivation = 100, Inactivation = 180, Recovery = 30)
down_lengths_plotting =
    (Activation = 327, Deactivation = 803, Inactivation = 1609, Recovery = 2126)

########################
### first story beat ###
########################
kv11_names = ["rajnish_kv11", "rajnish_randeffs_kv11", "sciml_kv11"];
kv11_models = [Rajnish_kv11_model, Rajnish_kv11_model_with_randeffs, model];

kv11_names_dict = Dict(
    "sciml_kv11" => "Our model",
    "rajnish_kv11" => "Rajnish et al.",
    "rajnish_randeffs_kv11" => "Rajnish et al. + NLME",
)
###kv11_preds_val = map(zip(kv11_names, kv11_models)) do (k, m)
###    cfs = deserialize(dir*k*"_coefs.jls");
###    data = load_process_split_data(
###        "Data/kv11",
###        rng_seed,
###        denoiser,
###        downsampler_M4;
###        exclude_cells=SciMLHHModels.all_channels_exclusion[:kv11],
###        verbose=false,
###        exclude_outliers=true,
###        outlier_cutoff=0.05,
###        protocols = [
###            :act,
###            :dea,
###            :ina,
###            :rec,
###        ], 
###        downsampler_bins = downsampler_bins
###    )
###    predict(m, data.validation_data, cfs);
###end;
###kv11_preds_val_nt = NamedTuple{Tuple(Symbol.(kv11_names))}(kv11_preds_val);
###kv11_rmse_val_nt  = NamedTuple{Tuple(Symbol.(kv11_names))}(rmse.(kv11_preds_val));
###serialize("Plots/kv11_preds_val_nt.jls", kv11_preds_val_nt)
###serialize("Plots/kv11_rmse_val_nt.jls",  kv11_rmse_val_nt)
kv11_preds_val_nt = deserialize("Plots/kv11_preds_val_nt.jls");
kv11_rmse_val_nt = deserialize("Plots/kv11_rmse_val_nt.jls");


f_bp_kv11, x, y = plot_boxplots_kv11(
    kv11_rmse_val_nt,
    kv11_names,
    kv11_names_dict;
    fig_w = 400,
    fig_h = 400,
)
save("Plots/kv11_boxplot.png", f_bp_kv11)

OneSampleTTest(y[52:102], y[103:end])
std_pool = std(y[52:end]);
m1 = mean(y[52:102]);
m2 = mean(y[103:end]);
print(abs(m2 - m1) / std_pool)

#########################
### second story beat ###
#########################

list_of_names = [
    "kv11",
    "kv12",
    "kv13",
    "kv14",
    "kv15",
    "kv16",
    "kv18",
    "kv21",
    "kv22",
    "kv31",
    "kv32",
    "kv33",
    "kv34",
    "kv41",
    "kv42",
    "kv43",
    "kv101",
    "kv102",
    "kv121",
    "kv123",
]
names_dict = Dict(
    "kv11" => "Kv1.1",
    "kv12" => "Kv1.2",
    "kv13" => "Kv1.3",
    "kv14" => "Kv1.4",
    "kv15" => "Kv1.5",
    "kv16" => "Kv1.6",
    "kv18" => "Kv1.8",
    "kv21" => "Kv2.1",
    "kv22" => "Kv2.2",
    "kv31" => "Kv3.1",
    "kv32" => "Kv3.2",
    "kv33" => "Kv3.3",
    "kv34" => "Kv3.4",
    "kv41" => "Kv4.1",
    "kv42" => "Kv4.2",
    "kv43" => "Kv4.3",
    "kv101" => "Kv10.1",
    "kv102" => "Kv10.2",
    "kv121" => "Kv12.1",
    "kv123" => "Kv12.3",
)


###preds_val = map(list_of_names) do k
###    println("Doing channel " * k)
###    cfs = deserialize(dir*"sciml_"*k*"_coefs.jls");
###    data = load_process_split_data(
###        "Data/"*k,
###        rng_seed,
###        denoiser,
###        downsampler_M4;
###        exclude_cells=SciMLHHModels.all_channels_exclusion[Symbol(k)],
###        verbose=false,
###        exclude_outliers=true,
###        outlier_cutoff=0.05,
###        protocols = [
###            :act,
###            :dea,
###            :ina,
###            :rec,
###        ], 
###        downsampler_bins = downsampler_bins 
###    )
###    predict(model, data.validation_data, cfs);
###end;
###preds_val_nt = NamedTuple{Tuple(Symbol.(list_of_names))}(preds_val);
###rmse_val_nt  = NamedTuple{Tuple(Symbol.(list_of_names))}(rmse.(preds_val));
###serialize("Plots/preds_val_nt.jls", preds_val_nt)
###serialize("Plots/rmse_val_nt.jls", rmse_val_nt)
preds_val_nt = deserialize("Plots/preds_val_nt.jls");
rmse_val_nt = deserialize("Plots/rmse_val_nt.jls");

###sims_val = map(list_of_names) do k
###    println("Doing channel " * k)
###    cfs = deserialize(dir*"sciml_"*k*"_coefs.jls");
###    data = load_process_split_data(
###        "Data/"*k,
###        rng_seed,
###        denoiser,
###        downsampler_M4;
###        exclude_cells=SciMLHHModels.all_channels_exclusion[Symbol(k)],
###        verbose=false,
###        exclude_outliers=true,
###        outlier_cutoff=0.05,
###        protocols = [
###            :act,
###            :dea,
###            :ina,
###            :rec,
###        ], 
###        downsampler_bins = downsampler_bins
###    )
###    simobs(model, data.validation_data, cfs);
###end;
###sims_val_nt = NamedTuple{Tuple(Symbol.(list_of_names))}(sims_val);
###serialize("Plots/sims_val_nt.jls", sims_val_nt)
sims_val_nt = deserialize("Plots/sims_val_nt.jls");

###f_bp_act_max =  plot_act_max_and_boxplots(
###    preds_val_nt,
###    rmse_val_nt,
###    list_of_names,
###    names_dict;
###    ncol=2,
###    bp_rows=2,
###    fig_w=700, 
###    fig_h=700,
###    alpha=0.5,
###) 
###save("Plots/channel_boxplot.png", f_bp_act_max)


f_bp_temps = plot_boxplots_diff_temps(
    preds_val_nt,
    rmse_val_nt,
    list_of_names,
    names_dict;
    fig_w = 700,
    fig_h = 700,
    cat_cols = (
        c15 = RGBf(034 / 255, 113 / 255, 178 / 255),
        c25 = RGBf(053 / 255, 155 / 255, 115 / 255),
        c35 = RGBf(247 / 255, 072 / 255, 165 / 255),
    ),
)
save("Plots/channel_boxplot_temps.png", f_bp_temps)


f_grid = plot_grid_cells(
    preds_val_nt,
    :kv13,
    names_dict;
    downsampler_bins = down_lengths_plotting,
    protocol = :Activation,
    alpha_col = 0.6,
    alpha_data = 0.8,
    fig_w = 800,
    fig_h = 800,
    cat_cols = (
        c15 = RGBf(034 / 255, 113 / 255, 178 / 255),
        c25 = RGBf(053 / 255, 155 / 255, 115 / 255),
        c35 = RGBf(247 / 255, 072 / 255, 165 / 255),
    ),
    lw_data = 1.5,
    lw_model = 1,
)
save("Plots/kv21_val_grid_rec.png", f_grid)


f_o_∞ = plot_o_∞(
    sims_val_nt,
    names_dict;
    alpha = 0.7,
    ribbon_alpha = 0.3,
    cat_cols = (
        c15 = RGBf(034 / 255, 113 / 255, 178 / 255),
        c25 = RGBf(053 / 255, 155 / 255, 115 / 255),
        c35 = RGBf(247 / 255, 072 / 255, 165 / 255),
    ),
)
save("Plots/o_inf_vs_voltage.png", f_o_∞)


f_voltage_vs_temp = plot_voltage_vs_temp(
    list_of_names,
    names_dict,
    -90:0.1:90,
    12.5:0.1:37.5,
    "Trained_models_all/";
    fig_w = 700,
    fig_h = 700,
)
save("Plots/pred_o_inf_vs_voltage.png", f_voltage_vs_temp)


###reaction_rates = plot_reactions_grid(
###    sims_val_nt,
###    names_dict;
###    alpha=0.7,
###    ribbon_alpha=0.3,
###    cat_cols = (
###        a1=RGBf(166/255,206/255,227/255),
###        a2=RGBf(031/255,120/255,180/255),
###        b1=RGBf(178/255,223/255,138/255),
###        b2=RGBf(051/255,160/255,044/255),
###    ),
###)
###save("Plots/reaction_rates_vs_voltage.png", reaction_rates)


temp = 35
f_rates_at_temp = plot_reactions_grid_at_temp(
    sims_val_nt,
    list_of_names,
    names_dict,
    temp;
    alpha = 0.7,
    ribbon_alpha = 0.3,
    fig_h = 1400,
    fig_w = 700,
    cat_cols = (
        ###        a1=RGBf(166/255,206/255,227/255),
        ###        a2=RGBf(031/255,120/255,180/255),
        ###        b1=RGBf(178/255,223/255,138/255),
        ###        b2=RGBf(051/255,160/255,044/255),
        a = RGBf(031 / 255, 120 / 255, 180 / 255),
        b = RGBf(051 / 255, 160 / 255, 044 / 255),
    ),
)
save("Plots/rates_at_" * string(temp) * ".png", f_rates_at_temp)

### VPC??

###k = "kv11"
###cfs = deserialize(dir*"sciml_"*k*"_coefs.jls");
###data = load_process_split_data(
###    "Data/"*k*"/"*k*"_ready",
###    rng,
###    denoiser;
###    n_sub=(;
###        Activation=[18,],
###    )
###)
###
###fpm = fit(
###    model,
###    data.training_data,
###    cfs,
###    JointMAP(),
###    ###FOCE(),
###    optim_options = (;iterations = 300),
###    ###optim_options = (;iterations = 3),
###    constantcoef=keys(cfs)[1:end-1],
###);
###
###vpc_sims = vpc(fpm)#, samples=100)
###f_vpc = vpc_plot(vpc_sims)
###f_vpc.axis.title=names_dict[k] * " Activation at 80mV"
###save("Plots/vpc_"*k*".png", f_vpc)
###
###fpm_inspect = inspect(fpm, nsim=10)

list_to_interpolate = [
    "kv34",# "kv15", "kv11"
]
sims_train = map(list_to_interpolate) do k
    println("Doing channel " * k)
    cfs = deserialize(dir * "sciml_" * k * "_coefs.jls")
    data = load_process_split_data(
        "Data/" * k,
        rng_seed,
        denoiser,
        downsampler_M4;
        exclude_cells = SciMLHHModels.all_channels_exclusion[Symbol(k)],
        verbose = false,
        exclude_outliers = true,
        outlier_cutoff = 0.05,
        protocols = [:act, :dea, :ina, :rec],
        downsampler_bins = downsampler_bins,
    )
    simobs(model, data.training_data, cfs)
end;
sims_train_nt = NamedTuple{Tuple(Symbol.(list_to_interpolate))}(sims_train);

ctype = :kv34
dff = save_interpolations(
    -150:0.1:150,
    sims_train_nt[ctype],
    "Interpolations/" * string(ctype) * "_df.csv",
);
