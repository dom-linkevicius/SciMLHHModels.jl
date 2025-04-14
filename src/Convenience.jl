function plot_cells_prots(n, fpm, model, pop_ind)

    plot_list = []

    for i = n:n#length(fpm.data)
        idx = fpm.data[i].id
        pop_i = [p for p in pop_ind if p.id == idx]

        obs = predict(
            model,
            pop_i,
            coef(fpm),
            [fpm.vvrandeffsorth[i] for _ = 1:length(pop_i)];
            obstimes = 0.0:1.0:2000,
        )

        all_prots = [p.covariates.u.prot for p in pop_i]

        for prot in sort(unique(all_prots))

            pp = Plots.plot(title = idx * " " * prot)

            prot_idx = findall(all_prots .== prot)
            prot_max_time = maximum([p.time[end] for p in pop_i[prot_idx]])

            for j in prot_idx
                Plots.plot!(
                    pp,
                    pop_i[j].time,
                    pop_i[j].observations.I,
                    label = false,
                    linewidth = 3,
                    alpha = 0.7,
                    color = "black",
                )
                tt = obs[j].time
                oo = obs[j].ipred.I
                Plots.plot!(
                    pp,
                    tt[tt.<prot_max_time],
                    oo[tt.<prot_max_time],
                    label = false,
                    linewidth = 3,
                    alpha = 0.7,
                    color = "red",
                )
            end
            push!(plot_list, pp)
        end
    end
    ###Plots.plot(plot_list..., layout=(length(fpm.data), 3), size=(1600, 1100))
    Plots.plot(plot_list..., layout = (1, 3), size = (1600, 1100))

end


function plot_diagnostics_inf_tau(fpm)

    p_m_∞ = Plots.plot(title = "m_∞")
    p_m_τ = Plots.plot(title = "m_τ")
    p_h_∞ = Plots.plot(title = "h_∞")
    p_h_τ = Plots.plot(title = "h_τ")

    coefs = coef(fpm)
    ebes = empirical_bayes(fpm)
    pop = fpm.data
    vv = -80:0.1:80

    label_ctr = zeros(3)
    for i = 1:length(pop)
        sub = pop[i]
        pre = fpm.model.pre(coefs, ebes[i], sub)
        temp = sub.covariates.u.tvT

        if temp == 15.0
            lcol = "blue"
        elseif temp == 25.0
            lcol = "black"
        elseif temp == 35.0
            lcol = "red"
        end

        m_∞(x) = pre.ret.iNN_m_∞(x / 80)[1]
        m_τ(x) = pre.ret.iNN_m_τ(x / 80)[1]

        h_∞(x) = pre.ret.iNN_h_∞(x / 80)[1]
        h_τ(x) = pre.ret.iNN_h_τ(x / 80)[1]


        label = false
        if 0 in label_ctr
            if temp == 15.0 && label_ctr[1] == 0
                label = "15oC"
                label_ctr[1] = 1
            elseif temp == 25.0 && label_ctr[2] == 0
                label = "25oC"
                label_ctr[2] = 1
            elseif temp == 35.0 && label_ctr[3] == 0
                label = "35oC"
                label_ctr[3] = 1
            end
        end

        Plots.plot!(
            p_m_∞,
            vv,
            m_∞.(vv),
            label = label,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            p_m_τ,
            vv,
            m_τ.(vv),
            label = label,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            p_h_∞,
            vv,
            h_∞.(vv),
            label = label,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            p_h_τ,
            vv,
            h_τ.(vv),
            label = label,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
    end

    Plots.plot(p_m_∞, p_m_τ, p_h_∞, p_h_τ, layout = (1, 4), size = (1600, 1100))
end


function plot_diagnostics_simple(fpm)

    p_m_∞ = Plots.plot(title = "m_∞")
    p_m_τ = Plots.plot(title = "m_τ")
    p_h_∞ = Plots.plot(title = "h_∞")
    p_h_τ = Plots.plot(title = "h_τ")

    α_m_plot = Plots.plot(title = "α_m")
    β_m_plot = Plots.plot(title = "β_m")

    α_h_plot = Plots.plot(title = "α_h")
    β_h_plot = Plots.plot(title = "β_h")

    coefs = coef(fpm)
    ebes = empirical_bayes(fpm)
    pop = fpm.data
    vv = -80:0.1:80

    for i = 1:length(pop)
        sub = pop[i]
        pre = fpm.model.pre(coefs, ebes[i], sub)
        temp = sub.covariates.u.tvT

        if temp == 15.0
            lcol = "blue"
        elseif temp == 25.0
            lcol = "black"
        elseif temp == 35.0
            lcol = "red"
        end

        a_m = pre.ret.α_m
        b_m = pre.ret.β_m
        a_h = pre.ret.α_h
        b_h = pre.ret.β_m

        m_∞(x) = a_m(x / 80)[1] / (a_m(x / 80)[1] + b_m(x / 80)[1])
        m_τ(x) = 1 / (a_m(x / 80)[1] + b_m(x / 80)[1])

        h_∞(x) = a_h(x / 80)[1] / (a_h(x / 80)[1] + b_h(x / 80)[1])
        h_τ(x) = 1 / (a_h(x / 80)[1] + b_h(x / 80)[1])

        Plots.plot!(
            α_m_plot,
            vv,
            reduce(vcat, a_m.(vv ./ 80)),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            β_m_plot,
            vv,
            reduce(vcat, b_m.(vv ./ 80)),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )

        Plots.plot!(
            α_h_plot,
            vv,
            reduce(vcat, a_h.(vv ./ 80)),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            β_h_plot,
            vv,
            reduce(vcat, a_h.(vv ./ 80)),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )

        Plots.plot!(
            p_m_∞,
            vv,
            m_∞.(vv),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            p_m_τ,
            vv,
            m_τ.(vv),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            p_h_∞,
            vv,
            h_∞.(vv),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            p_h_τ,
            vv,
            h_τ.(vv),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
    end

    Plots.plot(
        α_m_plot,
        β_m_plot,
        α_h_plot,
        β_h_plot,
        p_m_∞,
        p_m_τ,
        p_h_∞,
        p_h_τ,
        layout = (2, 4),
        size = (1600, 1100),
    )
end


function plot_diagnostics_mixed(fpm)

    p_m_∞ = Plots.plot(title = "m_∞")
    p_m_τ = Plots.plot(title = "m_τ")
    p_h_∞ = Plots.plot(title = "h_∞")
    p_h_τ = Plots.plot(title = "h_τ")

    coefs = coef(fpm)
    ebes = empirical_bayes(fpm)
    pop = fpm.data
    vv = -100:0.01:100

    for i = 1:length(pop)
        sub = pop[i]
        pre = fpm.model.pre(coefs, ebes[i], sub)

        temp = sub.covariates.u.tvT

        if temp == 15.0
            lcol = "blue"
        elseif temp == 25.0
            lcol = "black"
        elseif temp == 35.0
            lcol = "red"
        end

        vh_m_∞ = pre.ret.vh_m_∞
        k_m_∞ = pre.ret.k_m_∞

        m_∞(x) = 1 / (1 + exp((x / 80.0 - vh_m_∞) / -k_m_∞))
        m_τ(x) = 1 / pre.ret.iNN_m_τ(x)[1]

        h_∞(x) = pre.ret.iNN_h_∞(x)[1]
        h_τ(x) = 1 / pre.ret.iNN_h_τ(x)[1]

        Plots.plot!(
            p_m_∞,
            vv,
            m_∞.(vv),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            p_m_τ,
            vv,
            m_τ.(vv),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            p_h_∞,
            vv,
            h_∞.(vv),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
        Plots.plot!(
            p_h_τ,
            vv,
            h_τ.(vv),
            label = sub.id,
            linewidth = 3,
            alpha = 0.7,
            color = lcol,
        )
    end

    Plots.plot(p_m_∞, p_m_τ, p_h_∞, p_h_τ, layout = (1, 4), size = (1600, 1100))
end
function serializer(fpm, stringname)
    serialize(stringname * "_fpm.jls", fpm)
    serialize(stringname * "_coef.jls", coef(fpm))
    serialize(stringname * "_ebe.jls", empirical_bayes(fpm))
end

function deserializer(stringname)
    fpm = deserialize(stringname * "_fpm.jls")
    coefs = deserialize(stringname * "_coef.jls")
    ebes = deserialize(stringname * "_ebe.jls")
    return fpm, coefs, ebes
end

function subtract_last_pt(pop)
    new_pop = []
    for p in pop
        new_p = Subject(;
            id = p.id,
            events = p.events[1:end-1],
            covariates = p.covariates.u,
            observations = (; I = p.observations.I[1:end-1]),
            time = p.time[1:end-1],
        )
        push!(new_pop, new_p)
    end
    return [new_pop...]
end


function plot_temp(hdf5_obj::AbstractArray)

    p_arr = []
    for i in hdf5_obj
        log = i["general"]["experiment"]["nanioncsv_log"]
        arr = map(log) do j
            if occursin("HeadTemp", j)
                spl = split(j, ",")
            end
        end

        arr = [k for k in arr if k !== nothing]
        t = [Time(k[2]) for k in arr]
        temp = [parse(Float64, k[3]) for k in arr]

        p_i = Plots.scatter(
            t,
            temp,
            label = false,
            xtickfontsize = 6,
            ytickfontsize = 6,
            ylabel = "Temp. (oC)",
            xlabel = "Time (HH:MM:SS)",
            title = string(i["general"]["cell_id"][1]),
        )

        push!(p_arr, p_i)
    end

    p = Plots.plot(p_arr...)
end



function plot_gates(model, pop, fpm)

    p_arr = []
    sims = []

    params = coef(fpm)
    ebes = empirical_bayes(fpm)

    training_ids = map(x -> x.id, fpm.data)

    for sub in pop
        ebes_idx = findfirst(training_ids .== sub.id)
        sim = simobs(model, sub, params, ebes[ebes_idx])
        push!(sims, sim)
    end

    ks = setdiff(keys(sims[1].observations), [:I, :pen1])

    for sub in sims
        ###p = Plots.plot(ylims=[-0.1, 1.1])
        p = Plots.plot()
        for k in ks
            Plots.plot!(sub.time, sub.observations[k], label = false, linewidth = 3)
        end
        push!(p_arr, p)
    end

    Plots.plot(p_arr...)
end


function plot_grouped_from_fpm(fpm; idx_to_plot = :all)

    preds = predict(fpm)

    idxs = sort(unique([pr.subject.id for pr in preds]))
    prots = unique([pr.subject.covariates.u.prot for pr in preds])

    if idx_to_plot == :all
        idxs = idxs
    else
        idxs = idxs[idx_to_plot]
    end

    plot_arr = []
    for id in idxs
        for prot in prots
            plot_i = Plots.plot(title = id * " " * prot)
            preds_i = [
                p for
                p in preds if p.subject.id == id && p.subject.covariates.u.prot == prot
            ]
            for pr in preds_i
                Plots.plot!(
                    pr.subject.time,
                    pr.ipred.I,
                    color = "red",
                    label = false,
                    linewidth = 2,
                )
                Plots.plot!(
                    pr.subject.time,
                    pr.subject.observations.I,
                    color = "black",
                    label = false,
                    linewidth = 2,
                )
            end
            push!(plot_arr, plot_i)
        end
    end

    Plots.plot(plot_arr..., size = (1600, 1100))
end

function plot_grouped_from_fpm(fpm, data; idx_to_plot = :all, model = nothing)

    if model === nothing
        preds = predict(
            fpm.model,
            data,
            coef(fpm),
            empirical_bayes(fpm);
            diffeq_options = (; alg = Rodas5P()),
        )
    else
        preds = predict(model, data, coef(fpm); diffeq_options = (; alg = Rodas5P()))
    end

    idxs = sort(unique([pr.subject.id for pr in preds]))
    prots = unique([pr.subject.covariates.u.prot for pr in preds])

    if idx_to_plot == :all
        idxs = idxs
    else
        idxs = idxs[idx_to_plot]
    end

    plot_arr = []
    for id in idxs
        for prot in prots
            plot_i = Plots.plot(title = id * " " * prot, ylim = [-0.1, 1.1])
            preds_i = [
                p for
                p in preds if p.subject.id == id && p.subject.covariates.u.prot == prot
            ]
            for pr in preds_i
                Plots.plot!(
                    pr.subject.time,
                    pr.subject.observations.I,
                    color = "black",
                    label = false,
                    linewidth = 2,
                    alpha = 0.5,
                )
            end
            for pr in preds_i
                Plots.plot!(
                    pr.subject.time,
                    pr.ipred.I,
                    color = "red",
                    label = false,
                    linewidth = 3,
                    alpha = 0.5,
                )
            end
            push!(plot_arr, plot_i)
        end
    end

    Plots.plot(plot_arr..., size = (1600, 1100))
end
