using SciMLHHModels
using DeepPumas
using StableRNGs
using Serialization

### training fraction 0.6
### validation fraction 0.2
### test fraction 0.2
data_all = deserialize("Data_processed/all_data.jls");
exclude_ctypes = [:kv71; :kv73]

training_data =
    map(keys(data_all)) do k
        if !in(k, exclude_ctypes)
            return data_all[k].training_data
        end
    end

training_data = NamedTuple{Tuple(setdiff(keys(data_all), exclude_ctypes))}([i for i in training_data if i !== nothing]);

hp_nt = (;
    λ=1e-4,
    N_ref=2,
    N_layer_inf=2,
    N_layer_tau=2,
    N_hidden=5,
)

model = inf_tau_no_g_model(
    hp_nt
);


n_folds = 20
n_iterations = 15
training_save_dir = "Models_split/"


train_types = [
    ###:kv11, ### training successful already
    ###:kv12, ### training successful already
    ###:kv13, ### training successful already
    ###:kv14, ### training successful already
    ###:kv15, ### training successful already
    ###:kv16, ### training successful already
    ###:kv18, ### training successful already
    :kv21,
    ###:kv22,
    ###:kv31, ### training successful already
    ###:kv32, ### training successful already
    ###:kv33, ### training successful already
    ###:kv34, ### training successful already
    ###:kv41, ### training successful already
    ###:kv42, ### training successful already
    ###:kv43, ### training successful already
    ###:kv101, ### training successful already
    ###:kv102, ### training successful already
    ###:kv121, ### training successful already
    ###:kv123, ### training successful already
]

#first_batch = train_types[1:4]
#second_batch = train_types[5:end]

#remainder_batch = [:kv21, :kv22]

rng_seed = 16;
map(train_types) do ctype
    ###map(second_batch) do ctype
    ###map(remainder_batch) do ctype
    let fpm = nothing
        map(1:n_folds) do i

            tdir = "lambda_" * string(hp_nt.λ) *
                   "_Nrandeff_" * string(hp_nt.N_ref) *
                   "_NLinf_" * string(hp_nt.N_layer_inf) *
                   "_NLtau_" * string(hp_nt.N_layer_tau) *
                   "_NH_" * string(hp_nt.N_hidden)
            cdir = string(ctype) * "/seed_" * string(rng_seed)

            if !in(tdir, readdir(training_save_dir))
                mkdir(training_save_dir * tdir)
            end
            if !in("seed_" * string(rng_seed), readdir(training_save_dir * "/" * tdir * "/" * string(ctype)))
                mkdir(training_save_dir * tdir * "/" * cdir)
            end

            if fpm === nothing
                fpm = fit(
                    model,
                    training_data[ctype],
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

            serialize(training_save_dir * tdir * "/" * cdir * "/" *
                      string(i * n_iterations) * "_its" *
                      ".jls", coef(fpm))

        end
    end
end;