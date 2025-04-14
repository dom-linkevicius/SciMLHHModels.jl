function rmse(fpm::Pumas.FittedPumasModel; pop=nothing)

    if pop === nothing
        preds = predict(fpm)
        errors = map(preds) do p

            idx = .!ismissing.(p.subject.observations.I_obs)

            e = (p.subject.observations.I_obs[idx] - p.ipred.I_obs[idx]) .^ 2
            sqrt(mean(e))
        end
        return errors
    else
        preds = predict(fpm, pop)
        errors = map(preds) do p

            idx = .!ismissing.(p.subject.observations.I_obs)

            e = (p.subject.observations.I_obs[idx] - p.ipred.I_obs[idx]) .^ 2
            sqrt(mean(e))
        end
        return errors
    end
end

function rmse(pop)
    errors = map(pop) do p
        idx = .!ismissing.(p.subject.observations.I_obs)
        e = (p.subject.observations.I_obs[idx] - p.ipred.I_obs[idx]) .^ 2
        sqrt(mean(e))
    end
end

function rmse(pop::Pumas.SubjectPrediction)
    idx = .!ismissing.(pop.subject.observations.I_obs)
    e = (pop.subject.observations.I_obs[idx] - pop.ipred.I_obs[idx]) .^ 2
    sqrt(mean(e))
end

function rmse(pop::Pumas.Population, model::Pumas.PumasModel, cfs::NamedTuple; ebes=nothing)

    preds = nothing

    if ebes == nothing
        preds = predict(model, pop, cfs)
    else
        preds = predict(model, pop, cfs, [i.η for i in ebes])
    end

    errors = map(preds) do p
        e = (p.subject.observations.I_obs - p.ipred.I_obs) .^ 2
        sqrt(mean(e))
    end
    return errors
end


function rmse(data::AbstractVector, pred::AbstractVector)
    idx = .!ismissing.(data)
    e = (data[idx] - pred[idx]) .^ 2
    sqrt(mean(e))
end


function construct_df(
    pop::Pumas.AbstractPopulation,
    trace_lengths::NamedTuple,
    nt_types::NamedTuple;
)

    df = DataFrame(repeat([[]], 13),
        [:id, :t, :data, :data_type, :protocol, :ctype, :temp, :ebe, :subject, :model_type, :hyper_params, :rmse, :params])

    map(pop) do p

        id = p.id
        tt = p.time
        t_difs = tt[2:end] - tt[1:end-1]
        idxs = [1; findall(t_difs .== 9999.0); length(tt)]

        slices = map(idxs[1:end-1]) do id
            if id == 1
                [1; idxs[2]]
            else
                [id + 2, idxs[findfirst(idxs .== id)+1]]
            end
        end

        map(slices) do (i, j)

            prot_idx = findfirst(values(trace_lengths) .== (j - i))
            prot_i = keys(trace_lengths)[prot_idx]

            covs = p.covariates.u
            temp = string(covs.T)

            ctype_idx = findfirst([isequal(i[2], covs.ctype) for i in nt_types])
            ctype_i = keys(nt_types)[ctype_idx]

            t_i = tt[i:j] .- tt[i]
            d_i = p.observations.I_obs[i:j]

            push!(df, (id, t_i, d_i, :recording, prot_i, ctype_i, temp, missing, p, :data, missing, missing, missing))
        end
    end
    return df
end


function construct_df(hp_nt,
    model::Pumas.PumasModel,
    model_type::Symbol,
    pop::Pumas.AbstractPopulation,
    params::NamedTuple,
    approx,
    trace_lengths::NamedTuple,
    nt_types::NamedTuple;
)

    ebes = empirical_bayes(model, pop, params, approx)
    sims = simobs(model, pop, params, ebes)
    preds = predict(model, pop, params, ebes)

    df = DataFrame(repeat([[]], 13),
        [:id, :t, :data, :data_type, :protocol, :ctype, :temp, :ebe, :subject, :model_type, :hyper_params, :rmse, :params])

    map(zip(sims, preds, ebes)) do (s, p, e)

        id = p.subject.id
        tt = p.subject.time
        sub = p.subject
        t_difs = tt[2:end] - tt[1:end-1]
        idxs = [1; findall(t_difs .== 9999.0); length(tt)]

        slices = map(idxs[1:end-1]) do id
            if id == 1
                [1; idxs[2]]
            else
                [id + 2, idxs[findfirst(idxs .== id)+1]]
            end
        end

        map(slices) do (i, j)

            prot_idx = findfirst(values(trace_lengths) .== (j - i))
            prot_i = keys(trace_lengths)[prot_idx]

            covs = p.subject.covariates.u
            temp = string(covs.T)

            ctype_idx = findfirst([isequal(i[2], covs.ctype) for i in nt_types])
            ctype_i = keys(nt_types)[ctype_idx]

            t_i = tt[i:j] .- tt[i]
            d_i = p.subject.observations.I_obs[i:j]
            pred_i = p.ipred.I_obs[i:j]

            rmse_i = rmse(d_i, pred_i) ### first must be data

            push!(df, (id, t_i, pred_i, :prediction, prot_i, ctype_i, temp, e, sub, model_type, hp_nt, rmse_i, params))
        end
    end
    return df
end

function construct_df_multiple(hp_nt,
    model::Pumas.PumasModel,
    model_type::Symbol,
    pop::NamedTuple,
    params::NamedTuple,
    approx,
    trace_lengths::NamedTuple,
    nt_types::NamedTuple;
)
    dfs = []

    map(keys(params)) do k
        println("Processing channel type: ", k)
        df_k = construct_df(hp_nt,
            model,
            model_type,
            pop[k],
            params[k],
            approx,
            trace_lengths::NamedTuple,
            nt_types::NamedTuple)
        push!(dfs, df_k)
    end

    dfs_merged = vcat(dfs...)

    return dfs_merged
end


function construct_df(
    model::Pumas.PumasModel,
    model_type::Symbol,
    pop::Pumas.AbstractPopulation,
    approx,
    trace_lengths::NamedTuple,
    nt_types::NamedTuple;
)

    ebes = empirical_bayes(model, pop, init_params(model), approx)
    sims = simobs(model, pop, init_params(model), ebes)
    preds = predict(model, pop, init_params(model), ebes)

    df = DataFrame(repeat([[]], 13),
        [:id, :t, :data, :data_type, :protocol, :ctype, :temp, :ebe, :subject, :model_type, :hyper_params, :rmse, :params])

    map(zip(sims, preds, ebes)) do (s, p, e)

        id = p.subject.id
        tt = p.subject.time
        sub = p.subject
        t_difs = tt[2:end] - tt[1:end-1]
        idxs = [1; findall(t_difs .== 9999.0); length(tt)]

        slices = map(idxs[1:end-1]) do id
            if id == 1
                [1; idxs[2]]
            else
                [id + 2, idxs[findfirst(idxs .== id)+1]]
            end
        end

        map(slices) do (i, j)

            prot_idx = findfirst(values(trace_lengths) .== (j - i))
            prot_i = keys(trace_lengths)[prot_idx]

            covs = p.subject.covariates.u
            temp = string(covs.T)

            ctype_idx = findfirst([isequal(i[2], covs.ctype) for i in nt_types])
            ctype_i = keys(nt_types)[ctype_idx]

            t_i = tt[i:j] .- tt[i]
            d_i = p.subject.observations.I_obs[i:j]
            pred_i = p.ipred.I_obs[i:j]

            rmse_i = rmse(d_i, pred_i) ### first must be data

            push!(df, (id, t_i, pred_i, :prediction, prot_i, ctype_i, temp, e, sub, model_type, missing, rmse_i, missing))
        end
    end
    return df
end

function construct_df_multiple(
    models,
    model_type::Symbol,
    pop::NamedTuple,
    approx,
    trace_lengths::NamedTuple,
    nt_types::NamedTuple;
)
    dfs = []

    map(keys(models)) do k
        println("Processing channel type: ", k)
        df_k = construct_df(
            models[k],
            model_type,
            pop[k],
            approx,
            trace_lengths::NamedTuple,
            nt_types::NamedTuple)
        push!(dfs, df_k)
    end

    dfs_merged = vcat(dfs...)

    return dfs_merged
end

function df_cell_mtau_minf(df, model, vrange, syms; simobs_varname=:sims)

    new_df = DataFrame([i[1, :] for i in groupby(df, :id)])

    @rtransform!(new_df, :sims = simobs(model, :subject, :params, :ebe))
    @rtransform!(new_df, :preds = predict(model, :subject, :params, :ebe))

    for sym in syms
        transform!(new_df,
            simobs_varname => ByRow(s -> ismissing(s) ? missing : cat(s.icoefs[sym][1].(vrange)..., dims=1)) => sym)
    end
    insertcols!(new_df, :v => repeat([collect(vrange)], size(new_df)[1]))

    return new_df
end


function split_nt_to_dir(nt)
    return "Models_split/" *
           "lambda_" * string(nt.λ) *
           "_Nrandeff_" * string(nt.N_ref) *
           "_NLinf_" * string(nt.N_layer_inf) *
           "_NLtau_" * string(nt.N_layer_tau) *
           "_NH_" * string(nt.N_hidden)
end


function load_split_cfs(nt, best_its)

    base_folder = split_nt_to_dir(nt) * "/"

    cfs = map(keys(best_its)) do k
        deserialize(base_folder * string(k) * "/seed_" * string(best_its[k][2]) * "/" * string(best_its[k][1]) * "_its.jls")
    end

    return NamedTuple{Tuple(keys(best_its))}(cfs)
end


function construct_early_stopping_df(sym_ch::Vector{Tuple{Symbol,Int64}}, model, nt, vpop; savedf=false, ll_approx=MAP(FOCE()), suffix="")

    df = DataFrame(repeat([[],], 8), [:iteration, :ipred, :ebe, :val_rmse, :rmse_low, :rmse_high, :rmse_median, :channel])

    base_folder = split_nt_to_dir(nt) * suffix * "/"

    for (sym, seed) in sym_ch

        println("Processing cell type:", sym)

        folder = base_folder * string(sym) * "/" * "seed_" * string(seed)
        println(folder)

        all_trained = readdir(folder)
        map(all_trained) do str

            iter_int = parse(Int, split(str, "_")[1])

            cfs = deserialize(folder * "/" * str)
            val_ebes = empirical_bayes(model, vpop[sym], cfs, ll_approx)
            val_preds = predict(model, vpop[sym], cfs, val_ebes)

            val_rmse = rmse(val_preds)

            median_rmse = median(val_rmse)
            quant_025 = quantile(val_rmse, 0.025)
            quant_975 = quantile(val_rmse, 0.975)

            for i in 1:length(vpop[sym])
                push!(df, [iter_int, val_preds[i], val_ebes[i], val_rmse[i], quant_025, quant_975, median_rmse, sym])
            end
        end
    end

    if savedf
        serialize(base_folder * "es_df.jls", df)
    end

    return df
end



function pooled_nt_to_dir(nt)
    return "Models_pooled/" *
           "lambda_" * string(nt.λ) *
           "_Nrandeff_" * string(nt.N_ref) *
           "_NLinf_" * string(nt.N_layer_inf) *
           "_NLtau_" * string(nt.N_layer_tau) *
           "_NH_" * string(nt.N_hidden) *
           "_augmented_with_" *
           string(nt.aug_N_hidden) * "_NH_" *
           string(nt.aug_N_layer) * "_NL_" *
           string(nt.aug_λ)
end


function construct_early_stopping_df(model, nt, seed, vpop; savedf=false, ll_approx=MAP(FOCE()), suffix="")

    df = DataFrame(repeat([[],], 8), [:iteration, :ipred, :ebe, :val_rmse, :rmse_low, :rmse_high, :rmse_median, :channel])

    folder = pooled_nt_to_dir(nt) * suffix * "_seed_" * string(seed) * "/"

    all_trained = readdir(folder)
    all_trained = [i for i in all_trained if occursin("its", i)]
    map(all_trained) do str

        iter_int = parse(Int, split(str, "_")[1])

        cfs = deserialize(folder * "/" * str)
        val_ebes = empirical_bayes(model, vpop, cfs, ll_approx)
        val_preds = predict(model, vpop, cfs, val_ebes)

        val_rmse = rmse(val_preds)

        median_rmse = median(val_rmse)
        quant_025 = quantile(val_rmse, 0.025)
        quant_975 = quantile(val_rmse, 0.975)

        for i in 1:length(vpop)
            push!(df, [iter_int, val_preds[i], val_ebes[i], val_rmse[i], quant_025, quant_975, median_rmse, :pooled])
        end
    end

    if savedf
        serialize(folder * "/es_df.jls", df)
    end

    return df
end


function add_ebe_columns(df, names)

    new_df = DataFrame([i[1, :] for i in groupby(df, :id)])

    map(enumerate(names)) do (i, n)
        @rtransform!(new_df, $(names[i]) = :ebe.η_unaug[i])
    end
    return new_df
end


function cohen_d(x1, x2)

    x1_bar = mean(x1)
    x2_bar = mean(x2)

    n1 = length(x1)
    n2 = length(x2)

    v1 = var(x1)
    v2 = var(x2)

    s = sqrt(((n1 - 1) * v1 + (n2 - 1) * v2) / (n1 + n2 - 2))

    return abs((x1_bar - x2_bar) / s)
end



function do_stats_tests(df, the_test)

    gdfs = groupby(df, :ctype)

    test_df = DataFrame(repeat([[]], 10), [:ctype, :s1, :s2, :p, :median, :W, :n, :v1, :v2, :cohen_d])

    for g in gdfs
        u_mods = unique(g[!, :model_type])
        u_combs = combinations(u_mods, 2)

        ctype_i = g[1, :ctype]

        for cc in u_combs
            if !isequal(cc[1], cc[2])
                sub_1 = filter(:model_type => x -> isequal(x, cc[1]), g)
                sub_2 = filter(:model_type => x -> isequal(x, cc[2]), g)

                v1 = Vector{Float64}(sub_1[!, :rmse])
                v2 = Vector{Float64}(sub_2[!, :rmse])

                hyp_test = the_test(v1, v2)
                Main.hyp = hyp_test
                eff_size = cohen_d(v1, v2)

                push!(test_df, [ctype_i, cc[1], cc[2], HypothesisTests.pvalue(hyp_test), hyp_test.median, hyp_test.W, hyp_test.n, v1, v2, eff_size])
            end
        end
    end

    return test_df
end



function df_to_zero_ebes(df, temp_range, v, nt_ctype)

    gdf = DataFrame([i[1, :] for i in groupby(df, :ctype)])

    ps = gdf[1, :params]
    aug = ps[:aug_net].model
    new_df = DataFrame(repeat([[]], 7), [:ctype, :temp, :v, :m1_τ, :m2_τ, :m1_∞, :m2_∞])

    for c_i in unique(gdf[!, :ctype])
        for t_i in temp_range
            ctype_vec = nt_ctype[c_i][2]
            temp_i = (t_i - 25) / 10

            η = aug([ctype_vec; temp_i])
            m1_τ(x) = ps[:m1_τ].model([η[1:2]; x])
            m1_∞(x) = ps[:m1_∞].model([η[3:4]; x])

            m2_τ(x) = ps[:m2_τ].model([η[5:6]; x])
            m2_∞(x) = ps[:m2_∞].model([η[7:8]; x])

            ###            η = aug(ctype_vec)
            ###
            ###            m1_τ(x) = ps[:m1_τ].model([η[1:2]; temp_i; x])
            ###            m1_∞(x) = ps[:m1_∞].model([η[3:4]; temp_i; x])
            ###
            ###            m2_τ(x) = ps[:m2_τ].model([η[5:6]; temp_i; x])
            ###            m2_∞(x) = ps[:m2_∞].model([η[7:8]; temp_i; x])

            colcat(x) = collect(vcat(x...))

            push!(new_df, [c_i, t_i, collect(80v), 1 ./ colcat(m1_τ.(v)), 1 ./ colcat(m2_τ.(v)), colcat(m1_∞.(v)), colcat(m2_∞.(v))])
        end
    end

    return new_df
end




function construct_df_unstacked_for_vpc(
    pop::Pumas.AbstractPopulation,
    val_df_stacked
)

    new_df = DataFrame(repeat([[]], 6),
        [:id, :ctype, :protocol, :subject, :params, :ebe])

    gdf = DataFrame([i[1, :] for i in groupby(val_df_stacked, :id)])

    map(eachrow(gdf)) do r

        ctype_i = r.ctype
        id_i = r.id
        ebe_i = r.ebe
        p_i = r.params

        all_subs = [s for s in pop if s.id == id_i]
        all_prots = [s.covariates.u.prot for s in all_subs]

        map(zip(all_subs, all_prots)) do (sub, prot)
            push!(new_df, [id_i, ctype_i, prot, sub, p_i, ebe_i])
        end
    end
    return new_df
end


function df_to_zero_ebes_temp_version(df, temp_pairs, v_arr, nt_ctype)

    gdf = DataFrame([i[1, :] for i in groupby(df, :ctype)])

    ps = gdf[1, :params]
    aug = ps[:aug_net].model

    new_df = DataFrame(repeat([[]], 7), [:ctype, :m1_Q10, :τ1_Q10, :m2_Q10, :τ2_Q10, :v, :T_ref])

    for v in v_arr
        for c_i in unique(gdf[!, :ctype])
            ctype_vec = nt_ctype[c_i][2]

            for pair in temp_pairs
                pn = (pair .- 25) ./ 10

                η1 = aug([ctype_vec; pn[1]])
                η2 = aug([ctype_vec; pn[2]])

                τ1_t1 = first(ps[:m1_τ].model([η1[1:2]; v / 80]))
                m1_t1 = first(ps[:m1_∞].model([η1[3:4]; v / 80]))
                τ2_t1 = first(ps[:m2_τ].model([η1[5:6]; v / 80]))
                m2_t1 = first(ps[:m2_∞].model([η1[7:8]; v / 80]))

                τ1_t2 = first(ps[:m1_τ].model([η2[1:2]; v / 80]))
                m1_t2 = first(ps[:m1_∞].model([η2[3:4]; v / 80]))
                τ2_t2 = first(ps[:m2_τ].model([η2[5:6]; v / 80]))
                m2_t2 = first(ps[:m2_∞].model([η2[7:8]; v / 80]))

                ###                η1 = aug(ctype_vec)
                ###                η2 = aug(ctype_vec)
                ###
                ###                τ1_t1 = first(ps[:m1_τ].model([η1[1:2]; pn[1]; v / 80]))
                ###                m1_t1 = first(ps[:m1_∞].model([η1[3:4]; pn[1]; v / 80]))
                ###                τ2_t1 = first(ps[:m2_τ].model([η1[5:6]; pn[1]; v / 80]))
                ###                m2_t1 = first(ps[:m2_∞].model([η1[7:8]; pn[1]; v / 80]))
                ###
                ###                τ1_t2 = first(ps[:m1_τ].model([η2[1:2]; pn[2]; v / 80]))
                ###                m1_t2 = first(ps[:m1_∞].model([η2[3:4]; pn[2]; v / 80]))
                ###                τ2_t2 = first(ps[:m2_τ].model([η2[5:6]; pn[2]; v / 80]))
                ###                m2_t2 = first(ps[:m2_∞].model([η2[7:8]; pn[2]; v / 80]))

                m1_q10 = m1_t1 / m1_t2
                m2_q10 = m2_t1 / m2_t2
                τ1_q10 = (1 / τ1_t1) / (1 / τ1_t2)
                τ2_q10 = (1 / τ2_t1) / (1 / τ2_t2)

                push!(new_df, [c_i, m1_q10, τ1_q10, m2_q10, τ2_q10, v, pair[1]])

                #t_base = temp_norm[1]

                ###            for t_i in temp_norm
                ###
                ###                η = aug([ctype_vec; t_i])
                ###
                ###                m1_τ_i = first(ps[:m1_τ].model([η[1:2]; v / 80]))
                ###                m1_∞_i = first(ps[:m1_∞].model([η[3:4]; v / 80]))
                ###
                ###                m2_τ_i = first(ps[:m2_τ].model([η[5:6]; v / 80]))
                ###                m2_∞_i = first(ps[:m2_∞].model([η[7:8]; v / 80]))
                ###
                ###                ###                td = t_i - t_base
                ###                ###
                ###                ###                q10_m1 = (m1_∞_i / m1_∞_b)^(10/(td))
                ###                ###                q10_m2 = (m2_∞_i / m2_∞_b)^(10/(td))
                ###                ###                q10_t1 = (m1_τ_i / m1_τ_b)^(10/(td))
                ###                ###                q10_t2 = (m2_τ_i / m2_τ_b)^(10/(td))
                ###                ###
                ###push!(new_df, [c_i, t_i, m1_∞_i, 1 / m1_τ_i, m2_∞_i, 1 / m2_τ_i, v])
            end
        end
    end

    return new_df
end



function df_to_zero_ebes_temp_ipred_version(df, nsamples, temp_pairs, v_arr, nt_ctype)

    ps = df[1, :params]
    aug = ps[:aug_net].model

    new_df = DataFrame(repeat([[]], 7), [:ctype, :m1_Q10, :τ1_Q10, :m2_Q10, :τ2_Q10, :v, :T_ref])

    for df_i in groupby(df, :ctype)
        for n in 1:nsamples
            ctype_vec = nt_ctype[df_i[1, :ctype]][2]
            c_n = rand(1:size(df_i)[1])
            ebes_unaug = df_i[c_n, :ebe].η_unaug
            ctype_n = df_i[c_n, :ctype]

            for pair in temp_pairs
                for v in v_arr
                    pn = (pair .- 25) ./ 10

                    η1 = aug([ctype_vec; pn[1]]) + ebes_unaug
                    η2 = aug([ctype_vec; pn[2]]) + ebes_unaug

                    τ1_t1 = first(ps[:m1_τ].model([η1[1:2]; v / 80]))
                    m1_t1 = first(ps[:m1_∞].model([η1[3:4]; v / 80]))
                    τ2_t1 = first(ps[:m2_τ].model([η1[5:6]; v / 80]))
                    m2_t1 = first(ps[:m2_∞].model([η1[7:8]; v / 80]))

                    τ1_t2 = first(ps[:m1_τ].model([η2[1:2]; v / 80]))
                    m1_t2 = first(ps[:m1_∞].model([η2[3:4]; v / 80]))
                    τ2_t2 = first(ps[:m2_τ].model([η2[5:6]; v / 80]))
                    m2_t2 = first(ps[:m2_∞].model([η2[7:8]; v / 80]))

                    m1_q10 = m1_t1 / m1_t2
                    m2_q10 = m2_t1 / m2_t2
                    τ1_q10 = (1 / τ1_t1) / (1 / τ1_t2)
                    τ2_q10 = (1 / τ2_t1) / (1 / τ2_t2)

                    push!(new_df, [ctype_n, m1_q10, τ1_q10, m2_q10, τ2_q10, v, pair[1]])
                end
            end
        end
    end

    return new_df
end


function prescreen_split_seed(sym_ch, model, nt, suffix, vpop, seed, iteration; savedf=true, ll_approx=FOCE())

    df = DataFrame(repeat([[],], 6), [:ctype, :val_rmse, :q025_rmse, :q975_rmse, :median_rmse, :seed])
    base_folder = split_nt_to_dir(nt) * suffix
    println(base_folder)

    for sym in sym_ch

        println("Processing cell type:", sym)

        folder = base_folder * "/" * string(sym) * "/seed_" * string(seed)

        cfs = deserialize(folder * "/" * string(iteration) * "_its.jls")
        val_ebes = empirical_bayes(model, vpop[sym], cfs, ll_approx)
        val_preds = predict(model, vpop[sym], cfs, val_ebes)

        val_rmse = rmse(val_preds)

        quant_025 = quantile(val_rmse, 0.025)
        quant_975 = quantile(val_rmse, 0.975)
        median_rmse = median(val_rmse)

        push!(df, [sym, val_rmse, quant_025, quant_975, median_rmse, seed])
    end

    if savedf
        serialize(base_folder * "/screen_seed_" * string(seed) * ".jls", df)
    end

    return df
end