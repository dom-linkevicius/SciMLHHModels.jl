using SciMLHHModels
using DeepPumas
using Pumas
using StableRNGs
using Serialization

### training fraction 0.6
### validation fraction 0.2
### test fraction 0.2
data_all = deserialize("Data_processed/all_data.jls");

exclude_ctypes = [:kv71; :kv73]
gen_ctypes = [:kv18, :kv42, :kv123]

n_pooled_cells = 7
training_data = vcat(
    map(keys(data_all)) do k
        println("Key: ", k)
        if !in(k, [exclude_ctypes; gen_ctypes])
            d = data_all[k].training_data
            temps = [i.covariates.u.T for i in d]
            id15 = findall(temps .== 15)[1:n_pooled_cells]
            id25 = findall(temps .== 25)[1:n_pooled_cells]
            id35 = findall(temps .== 35)[1:n_pooled_cells]
            return [d[id15]; d[id25]; d[id35]]
            ###return data_all[k].training_data###[1:8]
        end
        return Vector{Pumas.Subject}()
    end...,
)


hp_nt = (;
    λ=1e-4,
    aug_λ=1e-4,
    #   λ=1e-3,
    #   aug_λ=1e-2,
    N_ref=2,
    N_layer_inf=2,
    N_layer_tau=2,
    N_hidden=5,
    aug_N_hidden=10,
    aug_N_layer=1,
)


model = inf_tau_no_g_model_with_augment_v2(
    hp_nt
);


n_folds = 20
n_iterations = 15
training_save_dir = "Models_pooled/"
suffix = "_model_v2_7_cells_no_kv18_kv42_kv123"


rng_seed = 2;
let fpm = nothing
    map(1:n_folds) do i

        tdir = "lambda_" * string(hp_nt.λ) *
               "_Nrandeff_" * string(hp_nt.N_ref) *
               "_NLinf_" * string(hp_nt.N_layer_inf) *
               "_NLtau_" * string(hp_nt.N_layer_tau) *
               "_NH_" * string(hp_nt.N_hidden) *
               "_augmented_with_" * string(hp_nt.aug_N_hidden) * "_NH" *
               "_" * string(hp_nt.aug_N_layer) * "_NL" *
               "_" * string(hp_nt.aug_λ) * suffix * "_seed_" * string(rng_seed)

        if !in(tdir, readdir(training_save_dir))
            mkdir(training_save_dir * "/" * tdir)
        end

        if fpm === nothing
            fpm = fit(
                model,
                training_data,
                sample_params(model, rng=StableRNG(rng_seed)),
                JointMAP(),
                optim_options=(;
                    iterations=n_iterations,
                    store_trace=true,
                    allow_f_increases=true,
                ),
                constantcoef=(:Ω,)
            )
        else
            fpm = fit(fpm)
        end

        serialize(training_save_dir * tdir * "/"
                  * string(i * n_iterations) * "_its" *
                  ".jls", coef(fpm))

    end
end;


best_its_pooled = 270
cfs_pooled = deserialize(pooled_nt_to_dir(hp_nt) * suffix * "_seed_" * string(rng_seed) * "/" * string(best_its_pooled) * "_its.jls");

training_data_full = vcat(
    map(keys(data_all)) do k
        if !in(k, [exclude_ctypes; gen_ctypes])
            return data_all[k].training_data###[1:8]
        end
        return Vector{Pumas.Subject}()
    end...,
)

##################
### FIT ONLY Ω ###
##################
fpm = fit(
    model,
    training_data_full,
    cfs_pooled,
    MAP(FOCE()),
    optim_options=(;
        iterations=10,
        store_trace=true,
        allow_f_increases=true,
    ),
    constantcoef=(:m1_τ, :m1_∞, :m2_τ, :m2_∞, :aug_net, :σ)
)
tdir = "lambda_" * string(hp_nt.λ) *
       "_Nrandeff_" * string(hp_nt.N_ref) *
       "_NLinf_" * string(hp_nt.N_layer_inf) *
       "_NLtau_" * string(hp_nt.N_layer_tau) *
       "_NH_" * string(hp_nt.N_hidden) *
       "_augmented_with_" * string(hp_nt.aug_N_hidden) * "_NH" *
       "_" * string(hp_nt.aug_N_layer) * "_NL" *
       "_" * string(hp_nt.aug_λ) * suffix *
       "_seed_" * string(rng_seed)
serialize(training_save_dir * tdir * "/" *
          "best_after_foce" *
          ".jls", coef(fpm))


#########################
### FIT Ω AND AUG_NET ###
#########################
fpm = fit(
    model,
    training_data_full,
    cfs_pooled,
    MAP(FOCE()),
    optim_options=(;
        iterations=10,
        store_trace=true,
        allow_f_increases=true,
    ),
    constantcoef=(:m1_τ, :m1_∞, :m2_τ, :m2_∞, :σ)
)
tdir = "lambda_" * string(hp_nt.λ) *
       "_Nrandeff_" * string(hp_nt.N_ref) *
       "_NLinf_" * string(hp_nt.N_layer_inf) *
       "_NLtau_" * string(hp_nt.N_layer_tau) *
       "_NH_" * string(hp_nt.N_hidden) *
       "_augmented_with_" * string(hp_nt.aug_N_hidden) * "_NH" *
       "_" * string(hp_nt.aug_N_layer) * "_NL" *
       "_" * string(hp_nt.aug_λ) * suffix *
       "_seed_" * string(rng_seed)
serialize(training_save_dir * tdir * "/" *
          "best_after_foce_aug_net" *
          ".jls", coef(fpm))