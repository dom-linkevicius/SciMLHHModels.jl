module SciMLHHModels

using DeepPumas
using Pumas
using HDF5
using CairoMakie
using StatsBase
using KissSmoothing
using KernelDensity
using Random
using Serialization
using StableRNGs
using Statistics
using XLSX
using Distributions
using AlgebraOfGraphics
using DataFramesMeta
using PairPlots
using Combinatorics
using HypothesisTests
using PumasPlots
using StatsBase

include("data_wrangling/downsampling_functions.jl")
export M4downsample
include("data_wrangling/downsampling_protocols.jl")
include("data_wrangling/exclude_cells.jl")
include("data_wrangling/loader_functions.jl")
include("data_wrangling/outlier_handling.jl")
include("data_wrangling/protocol_setups.jl")
export load_process_split_multiple_folders

include("models/sciml_models.jl")
export inf_tau_no_g_model
export inf_tau_no_g_model_with_augment
export inf_tau_no_g_model_with_augment_v2
export inf_tau_no_g_model_with_augment_v3
export inf_tau_no_g_model_with_augment_v4
export inf_tau_no_g_model_with_augment_v5

include("plotting/metrics_diagnostics.jl")
export rmse
export construct_df
export construct_df_multiple
export construct_early_stopping_df
export df_cell_mtau_minf
export pooled_nt_to_dir
export split_nt_to_dir
export load_split_cfs
export add_simobs_preds_to_df
export add_ebe_columns
export do_stats_tests
export df_to_zero_ebes
export construct_df_unstacked_for_vpc
export df_to_zero_ebes_temp_version
export df_to_zero_ebes_temp_ipred_version
export prescreen_split_seed

include("plotting/aog_recipes.jl")
export rows_cells_cols_prots
export rows_types_cols_prots
export df_to_boxplot
export inf_tau_grid
export inf_tau_grid_bands
export plot_early_stopping_bands
export df_to_pairplot
export df_to_stuff_v_temp
export protocol_vpcs
export plot_all_vpcs
export cust_gof
export make_big_grid_bands
export example_boxplot_with_traces
export df_temp_to_plot
export df_temp_to_plot_ipreds
export plot_data_processing


include("models/baseline_models.jl")
export kv11_bl_model
export kv11_bl_ref_model
export kv12_bl_model
export kv12_bl_ref_model
export kv15_bl_model
export kv15_bl_ref_model
export kv31_bl_model
export kv31_bl_ref_model
export kv33_bl_model
export kv33_bl_ref_model
export kv34_bl_model
export kv34_bl_ref_model
export kv43_bl_model
export kv43_bl_ref_model


###include("data_wrangling/data_wrangling.jl")
###export load_folder, hdf5_to_CellRecordings, CellRecordings_to_stacked_subjects
###export naive_handmade_subsampling_filter, naive_handmade_minimal_filter
###export rmse
###export n_avg_filter
###export load_process_split_data
###export load_process_split_all_data
###export save_interpolations

###include("protocol_setups.jl")
###include("exclude_cells.jl")
###export all_channels_exclusion
###
###include("plot_functions.jl")
###export split_plot_stacked_preds
###export plot_act_max_on_axis
###export baseline_boxplots
###export plot_act_max_and_boxplots
######export plot_grid_cells
######export plot_o_∞
######export plot_voltage_vs_temp
######export plot_reactions_grid
######export plot_boxplots_diff_temps
######export plot_boxplots_kv11
######export plot_boxplots_bernstein
######export plot_reactions_grid_at_temp
###
###include("downsampling.jl")
###export M4downsample

end
