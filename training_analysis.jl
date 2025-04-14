using SciMLHHModels
using DeepPumas
using Pumas
using CairoMakie
using StableRNGs
using Serialization
using DataFrames
using DataFramesMeta
using AlgebraOfGraphics
using LaTeXStrings
using HypothesisTests
using Combinatorics
using PumasPlots


### training fraction 0.6
### validation fraction 0.2
### test fraction 0.2
data_all = deserialize("Data_processed/all_data.jls");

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
    #    kv71=("kv71", i_mat[16, :], :kv71, "Kv7.1"),
    #    kv73=("kv73", i_mat[17, :], :kv73, "Kv7.3"),
    kv101=("kv101", i_mat[18, :], :kv101, "Kv10.1"),
    kv102=("kv102", i_mat[19, :], :kv102, "Kv10.2"),
    kv121=("kv121", i_mat[20, :], :kv121, "Kv12.1"),
    kv123=("kv123", i_mat[21, :], :kv123, "Kv12.3"),
);

down_lengths = (Activation=127, Deactivation=123, Inactivation=387, Recovery=414)

exclude_ctypes = [:kv71; :kv73]
gen_ctypes = [:kv18, :kv42, :kv123]


validation_data_pooled = vcat(
    map(keys(data_all)) do k
        if !in(k, exclude_ctypes)
            return data_all[k].validation_data
        end
        return Vector{Pumas.Subject}()
    end...,
);
val_df_full = construct_df(validation_data_pooled, down_lengths, nt_ctypes);


validation_data_split = map(keys(data_all)) do k
    if !in(k, exclude_ctypes)
        return data_all[k].validation_data
    end
    return missing
end;
validation_data_split = NamedTuple{Tuple(setdiff(keys(data_all), exclude_ctypes))}(skipmissing(validation_data_split));


test_data_pooled = vcat(
    map(keys(data_all)) do k
        if !in(k, exclude_ctypes)
            return data_all[k].test_data
        end
        return Vector{Pumas.Subject}()
    end...,
);
test_df_full = construct_df(test_data_pooled, down_lengths, nt_ctypes);
test_data_split = map(keys(data_all)) do k
    if !in(k, exclude_ctypes)
        return data_all[k].test_data
    end
    return missing
end;
test_data_split = NamedTuple{Tuple(setdiff(keys(data_all), exclude_ctypes))}(skipmissing(test_data_split));


################################
### CLASSICAL MODEL ANALYSIS ###
################################

no_ref_models = (
    kv11=kv11_bl_model,
    kv12=kv12_bl_model,
    kv15=kv15_bl_model,
    kv31=kv31_bl_model,
    kv33=kv33_bl_model,
    kv34=kv34_bl_model,
    kv43=kv43_bl_model,
)
ref_models = (
    kv11=kv11_bl_ref_model,
    kv12=kv12_bl_ref_model,
    kv15=kv15_bl_ref_model,
    kv31=kv31_bl_ref_model,
    kv33=kv33_bl_ref_model,
    kv34=kv34_bl_ref_model,
    kv43=kv43_bl_ref_model,
)

###df_classical_no_ref = construct_df_multiple(
###    no_ref_models,
###    :classical_no_ref,
###    test_data_split,
###    FOCE(),
###    down_lengths,
###    nt_ctypes
###)
###serialize("Models_classical/df_no_ref_full.jls", df_classical_no_ref)
df_classical_no_ref = deserialize("Models_classical/df_no_ref_full.jls")

###df_classical_with_ref = construct_df_multiple(
###    ref_models,
###    :classical_with_ref,
###    test_data_split,
###    FOCE(),
###    down_lengths,
###    nt_ctypes
###)
###serialize("Models_classical/df_with_ref_full.jls", df_classical_with_ref)
df_classical_with_ref = deserialize("Models_classical/df_with_ref_full.jls")

############################
### SPLIT MODEL ANALYSIS ###
############################

hp_nt_split = (;
    λ=1e-4,
    N_ref=2,
    N_layer_inf=2,
    N_layer_tau=2,
    N_hidden=5,
)

model_split = inf_tau_no_g_model(
    hp_nt_split
);

split_suffix = ""

###ch_screen = [
###    ###:kv11,
###    ###:kv12,
###    ###:kv13,
###    ###:kv14,
###    ###:kv15,
###    ###:kv16,
###    ###:kv18,
###    :kv21,
###    ###:kv22,
###    ###:kv31,
###    ###:kv32,
###    ###:kv33,
###    ###:kv34,
###    ###:kv41,
###    ###:kv42,
###    ###:kv43,
###    ###:kv101,
###    ###:kv102,
###    ###:kv121,
###    ###:kv123,
###]
###seed_screen = 15
###seed_df = prescreen_split_seed(
###    ch_screen,
###    model_split,
###    hp_nt_split,
###    split_suffix,
###    validation_data_split,
###    seed_screen,
###    300;
###    savedf=true,
###    ll_approx=FOCE()
###)
###
###
###
###
###chans_to_load = [
###    (:kv11, 1),
###    (:kv12, 4),
###    (:kv13, 3),
###    (:kv14, 2),
###    (:kv15, 3),
###    (:kv16, 3),
###    (:kv18, 2),
###    (:kv21, 13),
###    (:kv22, 7),
###    (:kv31, 2),
###    (:kv32, 3),
###    (:kv33, 3),
###    (:kv34, 1),
###    (:kv41, 2),
###    (:kv42, 2),
###    (:kv43, 2),
###    (:kv101, 1),
###    (:kv102, 2),
###    (:kv121, 1),
###    (:kv123, 1),
###]

###df_es_split = construct_early_stopping_df(
###    chans_to_load,
###    model_split,
###    hp_nt_split,
###    test_data_split;
###    savedf=true,
###    ll_approx=FOCE()
###);
###df_es_split = deserialize(split_nt_to_dir(hp_nt_split) * "/es_df.jls")
###fig = plot_early_stopping_bands(df_es_split, w=300, h=300)
###save("Plots_model_v2_7_cells_no_kv18_kv42_kv123/fig_es_split.png", fig, px_per_unit=3)

### median RMSE for Seed #: 0.025/0.975/0.5 quantiles
best_its_split = (;
    kv11=(300, 1),
    ###### SEED 1: _____0.0141453  0.0446536  0.0217097_______  
    ###### SEED 2:      0.0245901  0.090019   0.0639643
    kv12=(240, 4),
    ###### SEED 1:      0.0187846  0.0923661  0.0670219
    ###### SEED 2:      0.0223331  0.0903414  0.065771
    ###### SEED 3:      0.0139911  0.0923311  0.065068
    ###### SEED 4:______0.0135266  0.033514   0.0213331_______
    kv13=(300, 3),
    ###### SEED 1:      0.019304   0.0838718  0.0421311 
    ###### SEED 2:      0.0568065  0.178021   0.106371
    ###### SEED 3:______0.0074569  0.0571898  0.021514________
    kv14=(225, 2),
    ###### SEED 2: _____0.00539944 0.0202595  0.00938207______
    kv15=(300, 3),
    ###### SEED 1:      0.0231253  0.0965209  0.0621818 
    ###### SEED 2:      0.0214062  0.0949413  0.0606718
    ###### SEED 3:______0.0079711  0.0256921  0.0136814_______
    kv16=(300, 3),
    ###### SEED 1:      0.024551   0.100737   0.044036
    ###### SEED 2:      0.0202696  0.0935023  0.0396971
    ###### SEED 3:______0.0103033  0.0254921  0.0162074_______
    kv18=(210, 2),
    ###### SEED 1:      0.0304737  0.0696748  0.0369225
    ###### SEED 2:_____ 0.0262461  0.048936   0.0401744_______
    kv21=(300, 13),
    ###### SEED 1:      0.0244079  0.126689   0.0871452
    ###### SEED 2:      0.0247165  0.126357   0.0873526
    ###### SEED 3:      0.0246832  0.124939   0.0868266
    ###### SEED 4:      0.0252939  0.125342   0.0866783
    ###### SEED 5:      0.0245202  0.125051   0.0867032
    ###### SEED 6:      0.0243167  0.125719   0.0869205
    ###### SEED 7:      0.0246134  0.125736   0.0867773
    ###### SEED 8:      0.0245943  0.125577   0.0869422
    ###### SEED 9:      0.0247585  0.125416   0.0868925
    ###### SEED10:      0.0252109  0.125996   0.0869513
    ###### SEED11:      0.0245738  0.126541   0.0868329 
    ###### SEED12:      0.0246598  0.12586    0.0867137 
    ###### SEED13:______0.0106961  0.037289   0.0191132_______
    ###### SEED15:      0.025242   0.124879   0.086609 
    kv22=(270, 7),
    ###### SEED 1:      0.0191371  0.127078   0.0869997 
    ###### SEED 2:      0.0208981  0.127111   0.0865777
    ###### SEED 3:      0.0183624  0.127115   0.0863045
    ###### SEED 4:      0.0186067  0.127039   0.0855768
    ###### SEED 5:      0.0186992  0.126004   0.0850088
    ###### SEED 6:      0.0208471  0.127533   0.0867336
    ###### SEED 7:______0.0091174  0.0420426  0.0154762_______
    ###### SEED 8:      0.0208471  0.127533   0.0867336
    ###### SEED 9:      0.0186586  0.125436   0.0851102
    ###### SEED10:      0.0192442  0.125273   0.0848848
    kv31=(270, 2),
    ###### SEED 1:      0.0186721  0.0713802  0.0439108
    ###### SEED 2:______0.0142371  0.0399138  0.0231526_______
    kv32=(90, 3),
    ###### SEED 1:      0.0207837  0.11216    0.0451141
    ###### SEED 2:      0.0212426  0.110519   0.044861
    ###### SEED 3:______0.0206202  0.108734   0.0448606_______
    kv33=(300, 3),
    ###### SEED 1:      0.0380963  0.129785   0.0962522 
    ###### SEED 2:      0.0529512  0.130385   0.0982262
    ###### SEED 3:______0.0099626  0.0382658  0.0255648_______
    kv34=(300, 1),
    ###### SEED 1: _____0.010064   0.0443869  0.0194187_____
    ###### SEED 2:      0.0460935  0.135713   0.0941112
    kv41=(255, 2),
    ###### SEED 2:______0.0065786  0.0286049  0.0136271_____
    kv42=(270, 2),
    ###### SEED 2:______0.0140702  0.0457578  0.0257009_____
    kv43=(300, 2),
    ###### SEED 2: _____0.0055938  0.0180356  0.00913742____
    kv101=(240, 1),
    ###### SEED 1:______0.0079352  0.0285782  0.013347______
    ###### SEED 2:      0.00795535 0.0283174  0.015734
    kv102=(300, 2),
    ###### SEED 1:      0.0170826  0.0624752  0.026671
    ###### SEED 2: _____0.0183232  0.0358551  0.026217______
    kv121=(195, 1),
    ###### SEED 1: _____0.0158293  0.089697   0.024660______
    ###### SEED 2:      0.0156686  0.111349   0.0240452
    kv123=(90, 1),
    ###### SEED 1:______0.0259005  0.043299   0.030160______
    ###### SEED 2:      0.0258526  0.0459792  0.0295909
)

cfs_split = load_split_cfs(hp_nt_split, best_its_split);

###df_split = construct_df_multiple(
###    hp_nt_split,
###    model_split,
###    :SciML_split,
###    test_data_split,
###    cfs_split,
###    FOCE(),
###    down_lengths,
###    nt_ctypes,
###)
###serialize(split_nt_to_dir(hp_nt_split) * "/df_full.jls", df_split)
###df_split = deserialize(split_nt_to_dir(hp_nt_split) * "/df_full.jls")



#df_full_split_with_data = vcat(df_full_split, filter(r -> (r.id ∈ df_full_split[!, :id]), val_df_full))
#fig_grid_pooled = rows_cells_cols_prots(df_full_pooled_with_data, nrows=10, w=150, alpha=0.7);

#############################
### POOLED MODEL ANALYSIS ###
#############################

hp_nt_pooled = (;
    λ=1e-4,
    aug_λ=1e-4,
    #λ=1e-3,
    #aug_λ=1e-2,
    N_ref=2,
    N_layer_inf=2,
    N_layer_tau=2,
    N_hidden=5,
    aug_N_hidden=10,
    aug_N_layer=1,
)

model_pooled = inf_tau_no_g_model_with_augment_v2(
    hp_nt_pooled
);


seed_pooled = 2
pooled_suffix = "_model_v2_7_cells_no_kv18_kv42_kv123"


###df_es_pooled = construct_early_stopping_df(
###    model_pooled,
###    hp_nt_pooled,
###    seed_pooled,
###    validation_data_pooled;
###    savedf=true,
###    ll_approx=FOCE(),
###    suffix=pooled_suffix
###);
#########df_es_pooled = deserialize(pooled_nt_to_dir(hp_nt_pooled) * "/es_df.jls")
###es_pooled_plot = plot_early_stopping_bands(df_es_pooled, w=300, h=300)
######save("Plots" * suffix * "/early_stopping.png", es_pooled_plot, px_per_unit=3)


###best_its_pooled = 270
###cfs_pooled = deserialize(
###    pooled_nt_to_dir(hp_nt_pooled) *
###    pooled_suffix * "_seed_" *
###    string(seed_pooled) *
###    "/" * string(best_its_pooled) * "_its.jls"
###);
cfs_foce = deserialize(
    pooled_nt_to_dir(hp_nt_pooled) *
    pooled_suffix * "_seed_" *
    string(seed_pooled) * "/best_after_foce.jls");

###df_pooled = construct_df(hp_nt_pooled,
###    model_pooled,
###    :SciML_pooled,
###    test_data_pooled,
###    cfs_foce,
###    FOCE(),
###    down_lengths,
###    nt_ctypes,
###)
###serialize(pooled_nt_to_dir(hp_nt_pooled) * pooled_suffix * "_seed_" * string(seed_pooled) * "/df_full.jls", df_pooled)
###df_pooled = deserialize(pooled_nt_to_dir(hp_nt_pooled) * "/df_full.jls")
###serialize(pooled_nt_to_dir(hp_nt_pooled) * pooled_suffix * "_seed_" * string(seed_pooled) * "/df_full_foce.jls", df_pooled)
###df_pooled = deserialize(pooled_nt_to_dir(hp_nt_pooled) * "/df_full_foce.jls")

######################
### JOINT ANALYSIS ###
######################

###df_es_split = deserialize(split_nt_to_dir(hp_nt_split) * "/es_df.jls");
###df_es_pooled = deserialize(pooled_nt_to_dir(hp_nt_pooled) * "/es_df.jls");
###df_es_merged = vcat(df_es_split, df_es_pooled);
###fig_es = plot_early_stopping_bands(df_es_merged, w=150, h=150)
###save("Plots/early_stopping.png", fig_es, px_per_unit=3)

###########

df_split = deserialize(split_nt_to_dir(hp_nt_split) * split_suffix * "/df_full.jls")
df_pooled = deserialize(pooled_nt_to_dir(hp_nt_pooled) *
                        pooled_suffix *
                        "_seed_" * string(seed_pooled) * "/df_full_foce.jls")


fig_grid_pag_trained = rows_cells_cols_prots(vcat(df_pooled, test_df_full),
    :Activation,
    [:kv11, :kv22, :kv31, :kv41, :kv101, :kv121],
    nrows=5,
    w=100, h=100
)
save("Plots" * pooled_suffix * "/ipred_grid_trained.png", fig_grid_pag_trained[1], px_per_unit=3)

fig_grid_pag_untrained = rows_cells_cols_prots(vcat(df_pooled, test_df_full),
    :Activation,
    [:kv18, :kv42, :kv123],
    nrows=5,
    w=200, h=75
)
save("Plots" * pooled_suffix * "/ipred_grid_untrained.png", fig_grid_pag_untrained[1], px_per_unit=3)


###fig_grid_pag_bad = rows_cells_cols_prots(vcat(df_split, val_df_full),
###fig_grid_pag_bad = rows_cells_cols_prots(
###    vcat(df_split,
###        filter(r -> in(r.ctype, [:kv12, :kv21]), val_df_full)),
###    :Activation,
###    [:kv12, :kv21],
###    nrows=10,
###    w=200, h=100
###)
###fig_grid_pag_bad[1]
###save("Plots/ipred_grid_bad.png", fig_grid_pag_bad[1], px_per_unit=3)
###########


###data_unstacked = deserialize("Data_processed/all_data_unstacked.jls");
###data_kv11_unstacked = data_unstacked[:kv11].validation_data
###val_p80 = [i for i in data_kv11_unstacked if i.covariates.u.prot == :act_p80][1:10]
###
###uSciML_p80 = DataFrame(predict(model_pooled, val_p80, cfs_foce));
######uSciML_p80 = DataFrame(predict(model_pooled, val_p80, cfs_pooled));
###uSciML_p80[!, :model_type] = repeat([:SciML_pooled], size(uSciML_p80)[1]);
###
###iSciML_p80 = DataFrame(predict(model_split, val_p80, cfs_split[:kv11]));
###iSciML_p80[!, :model_type] = repeat([:SciML_split], size(iSciML_p80)[1]);
###
###cHH_p80 = DataFrame(predict(no_ref_models[:kv11], val_p80, init_params(no_ref_models[:kv11])));
###cHH_p80[!, :model_type] = repeat([:classical_no_ref], size(cHH_p80)[1]);
###
###cHH_ref_p80 = DataFrame(predict(ref_models[:kv11], val_p80, init_params(ref_models[:kv11])));
###cHH_ref_p80[!, :model_type] = repeat([:classical_with_ref], size(cHH_ref_p80)[1]);
###
###cols = [:time, :I_obs, :I_obs_ipred, :model_type, :id];
###joint_p80 = vcat(uSciML_p80[!, cols], iSciML_p80[!, cols], cHH_p80[!, cols], cHH_ref_p80[!, cols]);
###serialize("Plots"*pooled_suffix*"/p_80_all.jls", joint_p80);
joint_p80 = deserialize("Plots" * pooled_suffix * "/p_80_all.jls");

df_combined = vcat(df_pooled, df_split, val_df_full, df_classical_no_ref, df_classical_with_ref)

fig_example_boxplot = example_boxplot_with_traces(df_combined, joint_p80,
    w=1000, h=250)
save("Plots" * pooled_suffix * "/sample_boxplot.png", fig_example_boxplot, px_per_unit=3)

fig_boxplots = df_to_boxplot(df_combined,
    w=100, h=100)
save("Plots" * pooled_suffix * "/boxplot.png", fig_boxplots, px_per_unit=3)

###########

df_inf_tau_pooled = df_cell_mtau_minf(df_pooled, model_pooled, (-90:0.1:90) / 80, [:im1_τ, :im1_∞, :im2_τ, :im2_∞])

first_batch = [
    :kv11, :kv12, :kv13, :kv14, :kv15,
    :kv16, :kv18, :kv21, :kv22, :kv31,
]
#:kv32, :kv33]
second_batch = [
    :kv32, :kv33, :kv34, :kv41, :kv42,
    :kv43, :kv101, :kv102, :kv121, :kv123
    ###:kv71, :kv73, :kv101, :kv102, :kv121,
]

fig_inf_tau = make_big_grid_bands(
    df_inf_tau_pooled,
    first_batch,
    second_batch,
    [:im1_∞, :im2_∞, :im1_τ, :im2_τ, :v],
    [
        L"m_{1,\infty}(V)",
        L"m_{2,\infty}(V)",
        L"\tau_1(V)",
        L"\tau_2(V)",
    ],
    [
        [2, 1],
        [2, 2],
        [2, 3],
        [2, 4],
    ],
    [
        [2, 5],
        [2, 6],
        [2, 7],
        [2, 8],
    ],
    [
        x -> x,
        x -> x,
        x -> 1 / x,
        x -> 1 / x,
    ], w=900, h=1100, alpha=0.2)

save("Plots" * pooled_suffix * "/inf_tau_grid.png", fig_inf_tau, px_per_unit=3)

###########

ebe_names = [:η₁, :η₂, :η₃, :η₄, :η₅, :η₆, :η₇, :η₈];
df_pooled_ebes = add_ebe_columns(copy(df_pooled), ebe_names)
fig_pairplots = df_to_pairplot(df_pooled_ebes, ebe_names;
    w=800,
    h=800,
    cgap=15,
    rgap=15,
    labelfontsize=15,
    ticklabelsize=10,
    contour_lims=(-5, 5, -5, 5),
    hist_lims=(-5, 5, nothing, nothing),
    nbins=15
)
save("Plots" * pooled_suffix * "/pooled_pairplots.png", fig_pairplots, px_per_unit=10)

###########

df_combined_no_data = vcat(df_pooled, df_split, df_classical_no_ref, df_classical_with_ref)
tests_df = do_stats_tests(df_combined_no_data, SignedRankTest);
println(filter(r -> (r.s1 == :SciML_pooled && r.s2 == :SciML_split && r.median > 0), tests_df))
println(filter(r -> (r.s1 == :SciML_pooled && r.s2 == :classical_with_ref && r.median < 0), tests_df))
println(filter(r -> (r.s1 == :SciML_pooled && r.s2 == :classical_no_ref), tests_df))
println(filter(r -> r.ctype == :kv18, tests_df))

###########

###df_pooled_zero_ebes = df_to_zero_ebes(df_pooled, 15:0.1:35, -1.125:0.01:1.125, nt_ctypes)
df_pooled_zero_ebes = df_to_zero_ebes(df_pooled, [15; 20; 25; 30; 35], -1.125:0.01:1.125, nt_ctypes)
fig_stuff_v_temp = df_to_stuff_v_temp(
    df_pooled_zero_ebes,
    first_batch,
    second_batch,
    [:m1_∞, :m2_∞, :m1_τ, :m2_τ, :v],
    w=950,
    h=1100
)

save("Plots" * pooled_suffix * "/pooled_stuff_v_temp_5ln.png", fig_stuff_v_temp, px_per_unit=3)
##save("Plots/pooled_stuff_v_temp.png", fig_stuff_v_temp, px_per_unit=3)

###########

first_batch = [
    :kv11, :kv12, :kv13, :kv14, :kv15,
    :kv16, :kv18, :kv21, :kv22, :kv31,
]
second_batch = [
    :kv32, :kv33, :kv34, :kv41, :kv42,
    :kv43, :kv101, :kv102, :kv121, :kv123]
df_pooled_zero_ebes_temp = df_to_zero_ebes_temp_version(df_pooled, ([15; 25], [25; 35]), -80:1:80, nt_ctypes)
fig_ratios_v_temp = df_temp_to_plot(
    df_pooled_zero_ebes_temp,
    first_batch,
    second_batch,
    w=1100,
    h=1100
)
save("Plots" * pooled_suffix * "/pooled_ratios_v_temp.png", fig_ratios_v_temp, px_per_unit=3)
###df_pooled_zero_ebes_temp_ipreds = df_to_zero_ebes_temp_ipred_version(df_pooled, 100, ([15; 25], [25; 35]), -80:1:80, nt_ctypes)
###fig_ratios_v_temp_ipreds = df_temp_to_plot_ipreds(
###    df_pooled_zero_ebes_temp_ipreds,
###    first_batch,
###    second_batch,
###    w=1100,
###    h=1100
###)
###save("Plots" * pooled_suffix * "/pooled_ratios_v_temp_ipreds.png", fig_ratios_v_temp_ipreds, px_per_unit=3)




###########

df_uni = DataFrame([i[1, :] for i in groupby(df_pooled, :id)]);
pop_uni = df_uni[!, :subject];
p = df_uni[1, :params];
ebes = df_uni[!, :ebe];

fpm_uni = fit(
    model_pooled,
    pop_uni,
    p,
    MAP(FOCE()),
    optim_options=(; iterations=0),
    init_randeffs=ebes,
    constantcoef=filter(i -> i !== :σ, keys(p)),
);

insp = inspect(fpm_uni) ### serializing it is a bit pointless because it just breaks

fig_gof = cust_gof(insp,
    w=600,
    h=400,
    xy_lw=3,
    loess_lw=3,
    ols_lw=3,
    xy_col=(:orange, 0.4),
    loess_col=(:red, 0.4),
    ols_col=(:green, 0.4),
    hbins=50,
    cbins=10,
    cmap=:binary
)

save("Plots" * pooled_suffix * "/goodness_of_fit.png", fig_gof, px_per_unit=3)


########### VPC


data_unstacked = deserialize("Data_processed/all_data_unstacked.jls");

data_all_unstacked = vcat(
    map(keys(data_unstacked)) do k
        if !in(k, exclude_ctypes)
            return [
                data_unstacked[k].training_data;
                data_unstacked[k].validation_data;
                data_unstacked[k].test_data
            ]
        end
        return Vector{Pumas.Subject}()
    end...,
)

println(length(unique([i.covariates.u.T for i in data_all_unstacked])))

map(keys(nt_ctypes)) do k

    all_k = [i.covariates.u.T for i in data_all_unstacked if i.covariates.u.ctype == nt_ctypes[k][2]]
    Ts = counter([i.covariates.u.T for i in data_all_unstacked if i.covariates.u.ctype == nt_ctypes[k][2]])
    prots = counter([string(i.covariates.u.prot)[1:3] for i in data_all_unstacked if i.covariates.u.ctype == nt_ctypes[k][2]])

    println("================")
    ###println(k,":", length(all_k))
    ###println(k, " 15: ",counter(Ts)[15])
    ###println(k, " 25:",counter(Ts)[25])
    ###println(k, " 35: ",counter(Ts)[35])
    ###println(k,":","act: ",counter(prots)["act"])
    println(k, ":", "dea: ", counter(prots)["rec"])
end

###val_df_unstacked = construct_df_unstacked_for_vpc(data_all_unstacked, df_pooled);
###figs_vpc = protocol_vpcs(val_df_unstacked, model_pooled, 1:58);
###
###serialize("Plots" * pooled_suffix * "/pooled_procotol_vpcs_foce.jls", figs_vpc);

figs_vpc = deserialize("Plots" * pooled_suffix * "/pooled_procotol_vpcs_foce.jls");

text_x_act = 0.9
text_x_dea = 0.9
text_x_ina = 0.9
text_x_rec = 0.9
text_y_act = 650
text_y_dea = 675
text_y_ina = 1700
text_y_rec = 4100
vpc_texts = [
    [text_y_act; text_x_act; "-90mV"],
    [text_y_act; text_x_act; "-40mV"],
    [text_y_act; text_x_act; "+10mV"],
    [text_y_act; text_x_act; "+60mV"],
    [text_y_act; text_x_act; "-80mV"],
    [text_y_act; text_x_act; "-30mV"],
    [text_y_act; text_x_act; "+20mV"],
    [text_y_act; text_x_act; "+70mV"],
    [text_y_act; text_x_act; "-70mV"],
    [text_y_act; text_x_act; "-20mV"],
    [text_y_act; text_x_act; "+30mV"],
    [text_y_act; text_x_act; "+80mV"],
    [text_y_act; text_x_act; "-60mV"],
    [text_y_act; text_x_act; "-10mV"],
    [text_y_act; text_x_act; "+40mV"],
    [text_y_act; text_x_act; "-50mV"],
    [text_y_act; text_x_act; "0mV"],
    [text_y_act; text_x_act; "+50mV"],
    #########
    [text_y_dea; text_x_dea; "-80mV"],
    [text_y_dea; text_x_dea; "-40mV"],
    [text_y_dea; text_x_dea; "0mV"],
    [text_y_dea; text_x_dea; "-70mV"],
    [text_y_dea; text_x_dea; "-30mV"],
    [text_y_dea; text_x_dea; "+10mV"],
    [text_y_dea; text_x_dea; "-60mV"],
    [text_y_dea; text_x_dea; "-20mV"],
    [text_y_dea; text_x_dea; "+20mV"],
    [text_y_dea; text_x_dea; "-50mV"],
    [text_y_dea; text_x_dea; "-10mV"],
    [text_y_dea; text_x_dea; "+30mV"],
    #########
    [text_y_ina; text_x_ina; "-40mV"],
    [text_y_ina; text_x_ina; "0mV"],
    [text_y_ina; text_x_ina; "+40mV"],
    [text_y_ina; text_x_ina; "-30mV"],
    [text_y_ina; text_x_ina; "+10mV"],
    [text_y_ina; text_x_ina; "+50mV"],
    [text_y_ina; text_x_ina; "-20mV"],
    [text_y_ina; text_x_ina; "+20mV"],
    [text_y_ina; text_x_ina; "+60mV"],
    [text_y_ina; text_x_ina; "-10mV"],
    [text_y_ina; text_x_ina; "+30mV"],
    [text_y_ina; text_x_ina; "+70mV"],
    #########
    [text_y_rec; text_x_rec; "50ms"],
    [text_y_rec; text_x_rec; "650ms"],
    [text_y_rec; text_x_rec; "1250ms"],
    [text_y_rec; text_x_rec; "1850ms"],
    [text_y_rec; text_x_rec; "200ms"],
    [text_y_rec; text_x_rec; "800ms"],
    [text_y_rec; text_x_rec; "1400ms"],
    [text_y_rec; text_x_rec; "2000ms"],
    [text_y_rec; text_x_rec; "350ms"],
    [text_y_rec; text_x_rec; "950ms"],
    [text_y_rec; text_x_rec; "1550ms"],
    [text_y_rec; text_x_rec; "2150ms"],
    [text_y_rec; text_x_rec; "500ms"],
    [text_y_rec; text_x_rec; "1100ms"],
    [text_y_rec; text_x_rec; "1700ms"],
    [text_y_rec; text_x_rec; "2300ms"]
];
vpc_all = plot_all_vpcs(figs_vpc; w=850, h=1000, text=vpc_texts)

save("Plots" * pooled_suffix * "/vpc_all.png", vpc_all, px_per_unit=3)