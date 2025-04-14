function split_plot_stacked_preds(
    pop::Pumas.AbstractPopulation,
    trace_lengths::NamedTuple;
    resolution = (600, 300),
    limits = nothing,
    hidedecorations = true,
)

    f = CairoMakie.Figure(resolution = resolution)

    map(1:length(pop)) do i
        p = pop[i]

        max_p = maximum(p.observations.I_obs)

        if limits === nothing
            ax_limits = (nothing, nothing, -0.15, 1.1)
        else
            ax_limits = limits
        end

        ax_act = CairoMakie.Axis(f[i, 1], title = p.id * " Activation", limits = ax_limits)
        ax_dea =
            CairoMakie.Axis(f[i, 2], title = p.id * " Deactivation", limits = ax_limits)
        ax_ina =
            CairoMakie.Axis(f[i, 3], title = p.id * " Inactivation", limits = ax_limits)
        ax_rec = CairoMakie.Axis(
            f[i, 4],
            title = p.id * " Recovery",
            limits = (-100, 4300, -0.15, 1.1),
        )

        lines!(ax_act, [0; 700], [-0.01; -0.01], color = :red)
        lines!(ax_dea, [0; 700], [-0.01; -0.01], color = :red)
        lines!(ax_ina, [0; 1750], [-0.01; -0.01], color = :red)
        lines!(ax_rec, [0; 4300], [-0.01; -0.01], color = :red)


        if hidedecorations
            hidedecorations!(ax_act)
            hidedecorations!(ax_dea)
            hidedecorations!(ax_ina)
            hidedecorations!(ax_rec)
        end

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

        slice_lengths = [i[2] - i[1] for i in slices]
        ###println(unique(slice_lengths))

        slices_act = slices[findall(slice_lengths .== trace_lengths.Activation)]
        map(slices_act) do (i, j)
            t_i = tt[i:j]
            t_i = t_i .- t_i[1]
            idx = p.observations.I_obs[i:j] .!== missing
            data = Vector{Float64}(p.observations.I_obs[i:j][idx])
            CairoMakie.lines!(ax_act, t_i[idx], data, label = "Data", color = (:black, 0.7))
        end

        slices_dea = slices[findall(slice_lengths .== trace_lengths.Deactivation)]
        map(slices_dea) do (i, j)
            t_i = tt[i:j]
            t_i = t_i .- t_i[1]
            idx = p.observations.I_obs[i:j] .!== missing
            data = Vector{Float64}(p.observations.I_obs[i:j][idx])
            CairoMakie.lines!(ax_dea, t_i[idx], data, label = "Data", color = (:black, 0.7))
        end

        slices_ina = slices[findall(slice_lengths .== trace_lengths.Inactivation)]
        map(slices_ina) do (i, j)
            t_i = tt[i:j]
            t_i = t_i .- t_i[1]
            idx = p.observations.I_obs[i:j] .!== missing
            data = Vector{Float64}(p.observations.I_obs[i:j][idx])
            CairoMakie.lines!(ax_ina, t_i[idx], data, label = "Data", color = (:black, 0.7))
        end


        slices_rec = slices[findall(
            slice_lengths .!== trace_lengths.Activation .&&
            slice_lengths .!== trace_lengths.Deactivation .&&
            slice_lengths .!== trace_lengths.Inactivation,
        )]
        map(slices_rec) do (i, j)
            t_i = tt[i:j]
            t_i = t_i .- t_i[1]
            idx = p.observations.I_obs[i:j] .!== missing
            data = Vector{Float64}(p.observations.I_obs[i:j][idx])
            CairoMakie.lines!(ax_rec, t_i[idx], data, label = "Data", color = (:black, 0.7))
        end
    end

    ###    Label(f[:, 0], L"\frac{I}{I_{max}}", rotation = pi/2)
    ###    Label(f[length(preds)+1, :], "Time")

    return f
end



function split_plot_stacked_preds(
    preds,
    trace_lengths::NamedTuple,
    ;
    resolution = (600, 300),
    color = :red,
    limits = nothing,
    hidedecorations = true,
)

    f = CairoMakie.Figure(resolution = resolution)

    map(1:length(preds)) do i
        p = preds[i]

        max_p = maximum(p.subject.observations.I_obs)

        if limits === nothing
            ax_limits = (nothing, nothing, -0.15, 1.1)
        else
            ax_limits = limits
        end

        ax_act = CairoMakie.Axis(
            f[i, 1],
            title = p.subject.id * " Activation",
            limits = ax_limits,
        )
        ax_dea = CairoMakie.Axis(
            f[i, 2],
            title = p.subject.id * " Deactivation",
            limits = ax_limits,
        )
        ax_ina = CairoMakie.Axis(
            f[i, 3],
            title = p.subject.id * " Inactivation",
            limits = ax_limits,
        )
        ax_rec = CairoMakie.Axis(
            f[i, 4],
            title = p.subject.id * " Recovery",
            limits = (-100, 4300, -0.15, 1.1),
        )

        lines!(ax_act, [0; 700], [-0.01; -0.01], color = :red)
        lines!(ax_dea, [0; 700], [-0.01; -0.01], color = :red)
        lines!(ax_ina, [0; 1750], [-0.01; -0.01], color = :red)
        lines!(ax_rec, [0; 4300], [-0.01; -0.01], color = :red)

        if hidedecorations
            hidedecorations!(ax_act)
            hidedecorations!(ax_dea)
            hidedecorations!(ax_ina)
            hidedecorations!(ax_rec)
        end

        tt = p.subject.time
        t_difs = tt[2:end] - tt[1:end-1]
        idxs = [1; findall(t_difs .== 9999.0); length(tt)]

        slices = map(idxs[1:end-1]) do id
            if id == 1
                [1; idxs[2]]
            else
                [id + 2, idxs[findfirst(idxs .== id)+1]]
            end
        end

        slice_lengths = [i[2] - i[1] for i in slices]

        println(unique(slice_lengths))

        slices_act = slices[findall(slice_lengths .== trace_lengths.Activation)]
        map(slices_act) do (i, j)
            t_i = tt[i:j]
            t_i = t_i .- t_i[1]
            idx = p.subject.observations.I_obs[i:j] .!== missing
            data_subj = Vector{Float64}(p.subject.observations.I_obs[i:j][idx])
            data_ipred = Vector{Float64}(p.ipred.I_obs[i:j][idx])
            CairoMakie.lines!(
                ax_act,
                t_i[idx],
                data_subj,
                label = "Data",
                color = (:black, 0.7),
            )
            CairoMakie.lines!(
                ax_act,
                t_i[idx],
                data_ipred,
                label = "Fit",
                color = (color, 0.7),
            )
        end

        slices_dea = slices[findall(slice_lengths .== trace_lengths.Deactivation)]
        map(slices_dea) do (i, j)
            t_i = tt[i:j]
            t_i = t_i .- t_i[1]
            idx = p.subject.observations.I_obs[i:j] .!== missing
            data_subj = Vector{Float64}(p.subject.observations.I_obs[i:j][idx])
            data_ipred = Vector{Float64}(p.ipred.I_obs[i:j][idx])
            CairoMakie.lines!(
                ax_dea,
                t_i[idx],
                data_subj,
                label = "Data",
                color = (:black, 0.7),
            )
            CairoMakie.lines!(
                ax_dea,
                t_i[idx],
                data_ipred,
                label = "Fit",
                color = (color, 0.7),
            )
        end

        slices_ina = slices[findall(slice_lengths .== trace_lengths.Inactivation)]
        map(slices_ina) do (i, j)
            t_i = tt[i:j]
            t_i = t_i .- t_i[1]
            idx = p.subject.observations.I_obs[i:j] .!== missing
            data_subj = Vector{Float64}(p.subject.observations.I_obs[i:j][idx])
            data_ipred = Vector{Float64}(p.ipred.I_obs[i:j][idx])
            CairoMakie.lines!(
                ax_ina,
                t_i[idx],
                data_subj,
                label = "Data",
                color = (:black, 0.7),
            )
            CairoMakie.lines!(
                ax_ina,
                t_i[idx],
                data_ipred,
                label = "Fit",
                color = (color, 0.7),
            )
        end

        slices_rec = slices[findall(
            slice_lengths .!== trace_lengths.Activation .&&
            slice_lengths .!== trace_lengths.Deactivation .&&
            slice_lengths .!== trace_lengths.Inactivation,
        )]
        map(slices_rec) do (i, j)
            t_i = tt[i:j]
            t_i = t_i .- t_i[1]
            idx = p.subject.observations.I_obs[i:j] .!== missing
            data_subj = Vector{Float64}(p.subject.observations.I_obs[i:j][idx])
            data_ipred = Vector{Float64}(p.ipred.I_obs[i:j][idx])
            CairoMakie.lines!(
                ax_rec,
                t_i[idx],
                data_subj,
                label = "Data",
                color = (:black, 0.7),
            )
            CairoMakie.lines!(
                ax_rec,
                t_i[idx],
                data_ipred,
                label = "Fit",
                color = (color, 0.7),
            )
        end
    end

    ###    Label(f[:, 0], L"\frac{I}{I_{max}}", rotation = pi/2)
    ###    Label(f[length(preds)+1, :], "Time")

    return f
end



function plot_act_max_on_axis(
    ax,
    preds;
    downsampler_bins = (
        Activation = 327,
        Deactivation = 803,
        Inactivation = 1609,
        Recovery = 2126,
    ),
    plotting = :data,
    alpha = 0.2,
)
    map(preds) do p
        tt = p.subject.time
        t_difs = tt[2:end] - tt[1:end-1]
        idxs = [1; findall(t_difs .== 9999.0); length(tt)]

        slices = map(idxs[1:end-1]) do id
            if id == 1
                [1; idxs[2]]
            else
                [id + 2, idxs[findfirst(idxs .== id)+1]]
            end
        end

        slices = [s for s in slices if s[2] - s[1] == downsampler_bins[:Activation]]

        data = p.subject.observations.I_obs

        max_k = argmax([maximum(data[k[1]:k[2]]) for k in slices])

        i = slices[max_k][1]
        j = slices[max_k][2]

        t = p.subject.time[i:j]
        t = t .- t[1]

        i_data = p.subject.observations.I_obs[i:j]
        i_pred = p.ipred.I_obs[i:j]

        idx = (t .> 90.0) .&& (t .< 700)

        if plotting == :data
            lines!(
                ax,
                t[idx],
                i_data[idx],
                color = (:black, alpha),
                linewidth = 2,
                label = "Data",
            )
        elseif plotting == :model
            lines!(
                ax,
                t[idx],
                i_pred[idx],
                color = (:red, alpha),
                linewidth = 1.5,
                label = "Model",
            )
        end
    end
end
function plot_act_max_and_boxplots(
    preds_nt,
    rmse_nt,
    list_of_names,
    names_dict;
    downsampler_bins = (
        Activation = 327,
        Deactivation = 803,
        Inactivation = 1609,
        Recovery = 2126,
    ),
    ncol = 2,
    bp_rows = 2,
    fig_w = 700,
    fig_h = 700,
    alpha = 0.2,
)

    f = Figure(resolution = (fig_w, fig_h))
    bp_x = Vector{Float64}()
    bp_y = Vector{Float64}()

    for y = 1:length(list_of_names)

        ctype = list_of_names[y]

        j = Int(floor((y - 1) / ncol)) + 1
        k = (y + 1) % ncol

        preds = preds_nt[Symbol(ctype)]
        preds_15 = [i for i in preds if i.subject.covariates.u.T == 15]
        preds_25 = [i for i in preds if i.subject.covariates.u.T == 25]
        preds_35 = [i for i in preds if i.subject.covariates.u.T == 35]

        ax_15 = Axis(f[j+bp_rows, 1+k*4], limits = (nothing, nothing, -0.2, 1.2))
        ax_25 = Axis(f[j+bp_rows, 2+k*4], limits = (nothing, nothing, -0.2, 1.2))
        ax_35 = Axis(f[j+bp_rows, 3+k*4], limits = (nothing, nothing, -0.2, 1.2))
        plot_act_max_on_axis(
            ax_15,
            preds_15;
            downsampler_bins = downsampler_bins,
            plotting = :data,
            alpha = alpha,
        )
        plot_act_max_on_axis(
            ax_15,
            preds_15;
            downsampler_bins = downsampler_bins,
            plotting = :model,
            alpha = alpha,
        )
        plot_act_max_on_axis(
            ax_25,
            preds_25;
            downsampler_bins = downsampler_bins,
            plotting = :data,
            alpha = alpha,
        )
        plot_act_max_on_axis(
            ax_25,
            preds_25;
            downsampler_bins = downsampler_bins,
            plotting = :model,
            alpha = alpha,
        )
        plot_act_max_on_axis(
            ax_35,
            preds_35;
            downsampler_bins = downsampler_bins,
            plotting = :data,
            alpha = alpha,
        )
        plot_act_max_on_axis(
            ax_35,
            preds_35;
            downsampler_bins = downsampler_bins,
            plotting = :model,
            alpha = alpha,
        )

        Label(f[j+bp_rows, 4+k*4], names_dict[ctype])

        if y == 1
            Legend(
                f[bp_rows, 1:4*ncol],
                ax_15,
                unique = true,
                titleposition = :top,
                framevisible = false,
                labelsize = 16,
                nbanks = 2,
                labeljustification = :center,
            )
        end

        if j == 1
            ax_15.title = "15°C"
            ax_25.title = "25°C"
            ax_35.title = "35°C"
            hidedecorations!(ax_15, grid = false)
            hidedecorations!(ax_25, grid = false)
            hidedecorations!(ax_35, grid = false)
        end

        if j !== length(preds_nt)
            hidedecorations!(ax_15, grid = false)
            hidedecorations!(ax_25, grid = false)
            hidedecorations!(ax_35, grid = false)
        end

        if j == length(preds_nt)
            hidedecorations!(ax_15, grid = false)
            hidedecorations!(ax_25, grid = false)
            hidedecorations!(ax_35, grid = false)
        end

        append!(bp_x, repeat([y], length(preds)))
        append!(bp_y, rmse_nt[Symbol(ctype)])
    end

    ax_boxplot = Axis(
        f[1:bp_rows-1, :],
        xticks = (unique(bp_x), [names_dict[i] for i in list_of_names]),
        xlabel = "Channel type",
        title = "Validation RMSE",
        xticklabelrotation = pi / 4,
    )
    boxplot!(ax_boxplot, bp_x, bp_y, show_notch = false, color = (:black, 0.5))

    Label(f[bp_rows+1:end, 0], "I / Imax", rotation = pi / 2)
    Label(f[end+1, :], "Time (ms)")

    for col = 1:3
        colsize!(f.layout, col, Relative(1 / 8))
    end
    for col = 5:7
        colsize!(f.layout, col, Relative(1 / 8))
    end
    colsize!(f.layout, 4, Relative(1 / 9))
    colsize!(f.layout, 8, Relative(1 / 9))
    colgap!(f.layout, 1, -20)

    for row = 1:(bp_rows-1)
        rowsize!(f.layout, row, Relative(1 / 4))
    end

    for row = (bp_rows+1):12
        rowsize!(f.layout, row, Relative(1 / 13))
    end

    for i = (bp_rows+1):11
        rowgap!(f.layout, i, 5)
    end

    return f
end


function plot_boxplots_kv11(
    rmse_nt,
    preds_nt,
    list_of_names,
    names_dict;
    fig_w = 700,
    fig_h = 700,
)

    f = Figure(resolution = (fig_w, fig_h))
    bp_x = Vector{Float64}()
    bp_y = Vector{Float64}()

    for (i, name) in collect(enumerate(list_of_names))

        ctype = list_of_names[i]

        append!(bp_x, repeat([i], length(rmse_nt[Symbol(ctype)])))
        append!(bp_y, rmse_nt[Symbol(ctype)])
    end

    ax_bp = Axis(
        f[1, 1],
        xticks = (unique(bp_x), [names_dict[i] for i in list_of_names]),
        title = "Kv1.1 model comparison",
        xticklabelrotation = pi / 18,
        titlesize = 14,
        xticklabelsize = 10,
        yticklabelsize = 10,
        xgridvisible = false,
        limits = (nothing, nothing, 0.00, nothing),
        yticks = 0.0:0.025:0.10,
    )
    boxplot!(ax_bp, bp_x, bp_y, show_notch = false, color = (:black, 0.5))

    Label(f[:, 0], "Validation RMSE", rotation = pi / 2, font = :bold, fontsize = 12)
    Label(f[2, 1], "Model type", font = :bold, fontsize = 12)



    ax_tr_rj = Axis(
        f[1, 2],
        title = "Rajnish et al.",
        xticklabelrotation = pi / 18,
        titlesize = 14,
        ylabel = "I/Imax",
    )
    ax_tr_rj_re = Axis(
        f[1, 3],
        title = "Rajnish et al. + NLME",
        xticklabelrotation = pi / 18,
        titlesize = 14,
        xlabel = "Time",
    )
    ax_tr_sc =
        Axis(f[1, 4], title = "Our DeepNLME", xticklabelrotation = pi / 18, titlesize = 14)
    hidedecorations!(ax_tr_rj, label = false)
    hidedecorations!(ax_tr_rj_re, label = false)
    hidedecorations!(ax_tr_sc)

    hidespines!(ax_tr_rj)
    hidespines!(ax_tr_rj_re)
    hidespines!(ax_tr_sc)

    idx = 24
    sub_idx = 1:328
    t = preds_nt.rajnish_kv11[idx].subject.time

    t_difs = t[2:end] - t[1:end-1]
    idxs = [1; findall(t_difs .== 9999.0); length(t)]

    slices = map(idxs[1:end-1]) do id
        if id == 1
            [1; idxs[2]]
        else
            [id + 2, idxs[findfirst(idxs .== id)+1]]
        end
    end

    slice_lengths = [i[2] - i[1] for i in slices]
    slices_prot = slices[findall(slice_lengths .== 327)]

    d = preds_nt.rajnish_kv11[idx].subject.observations.I_obs

    rj = preds_nt.rajnish_kv11[idx].ipred.I_obs
    rj_re = preds_nt.rajnish_randeffs_kv11[idx].ipred.I_obs
    sc = preds_nt.sciml_kv11[idx].ipred.I_obs

    for sl in slices_prot[1:2:length(slices_prot)]

        t_sl = t[sl[1]:sl[2]] .- t[sl[1]]

        lines!(ax_tr_rj, t_sl, d[sl[1]:sl[2]], label = "Data", color = (:black, 0.7))
        lines!(ax_tr_rj_re, t_sl, d[sl[1]:sl[2]], label = "Data", color = (:black, 0.7))
        lines!(ax_tr_sc, t_sl, d[sl[1]:sl[2]], label = "Data", color = (:black, 0.7))

        lines!(ax_tr_rj, t_sl, rj[sl[1]:sl[2]], label = "Model fit", color = (:red, 0.7)) #color=(RGBf(102/256, 194/256, 165/256), 0.7))
        lines!(
            ax_tr_rj_re,
            t_sl,
            rj_re[sl[1]:sl[2]],
            label = "Model fit",
            color = (:red, 0.7),
        ) #color=(RGBf(252/256, 141/256, 098/256), 0.7))
        lines!(ax_tr_sc, t_sl, sc[sl[1]:sl[2]], label = "Model fit", color = (:red, 0.7)) #color=(RGBf(141/256, 160/256, 203/256), 0.7))
    end

    Legend(f[2, 2:4], ax_tr_rj, unique = true, framevisible = false, nbanks = 2)

    colsize!(f.layout, 1, Relative(0.33))

    rowsize!(f.layout, 1, Relative(1.0))
    rowgap!(f.layout, 1, 1)

    return f, bp_x, bp_y
end


function plot_boxplots_diff_temps(
    preds_nt,
    rmse_nt,
    list_of_names,
    names_dict;
    fig_w = 700,
    fig_h = 700,
    cat_cols = (c15 = :blue, c25 = :black, c35 = :red),
)

    f = Figure(resolution = (fig_w, fig_h))
    bp_x = Vector{Float64}()
    bp_y = Vector{Float64}()

    bp_x_15 = Vector{Float64}()
    bp_y_15 = Vector{Float64}()

    bp_x_25 = Vector{Float64}()
    bp_y_25 = Vector{Float64}()

    bp_x_35 = Vector{Float64}()
    bp_y_35 = Vector{Float64}()

    for y = 1:length(list_of_names)

        ctype = list_of_names[y]

        preds = preds_nt[Symbol(ctype)]

        idx_15 = [i for i = 1:length(preds) if preds[i].subject.covariates.u.T == 15]
        idx_25 = [i for i = 1:length(preds) if preds[i].subject.covariates.u.T == 25]
        idx_35 = [i for i = 1:length(preds) if preds[i].subject.covariates.u.T == 35]

        append!(bp_x, repeat([y], length(preds)))
        append!(bp_y, rmse_nt[Symbol(ctype)])

        append!(bp_x_15, repeat([y], length(idx_15)))
        append!(bp_y_15, rmse_nt[Symbol(ctype)][idx_15])

        append!(bp_x_25, repeat([y], length(idx_25)))
        append!(bp_y_25, rmse_nt[Symbol(ctype)][idx_25])

        append!(bp_x_35, repeat([y], length(idx_35)))
        append!(bp_y_35, rmse_nt[Symbol(ctype)][idx_35])
    end

    ax_bp1 = Axis(
        f[1, :],
        #xticks=(unique(bp_x), [names_dict[i] for i in list_of_names]),
        xticklabelsvisible = false,
        title = "All temperatures",
        xticklabelrotation = pi / 4,
        limits = (nothing, nothing, 0.00, 0.16),
    )
    boxplot!(ax_bp1, bp_x, bp_y, show_notch = false, color = (:black, 0.5))


    ax_bp2 = Axis(
        f[2, :],
        #xticks=(unique(bp_x_15), [names_dict[i] for i in list_of_names]),
        xticklabelsvisible = false,
        title = "15°C only",
        xticklabelrotation = pi / 4,
        limits = (nothing, nothing, 0.00, 0.16),
    )
    boxplot!(ax_bp2, bp_x_15, bp_y_15, show_notch = false, color = (cat_cols[:c15], 0.5))


    ax_bp3 = Axis(
        f[3, :],
        #xticks=(unique(bp_x_25), [names_dict[i] for i in list_of_names]),
        xticklabelsvisible = false,
        title = "25°C only",
        xticklabelrotation = pi / 4,
        limits = (nothing, nothing, 0.00, 0.16),
    )
    boxplot!(ax_bp3, bp_x_25, bp_y_25, show_notch = false, color = (cat_cols[:c25], 0.5))


    ax_bp4 = Axis(
        f[4, :],
        xticks = (unique(bp_x_35), [names_dict[i] for i in list_of_names]),
        title = "35°C only",
        xticklabelrotation = pi / 4,
        limits = (nothing, nothing, 0.00, 0.16),
    )
    boxplot!(ax_bp4, bp_x_35, bp_y_35, show_notch = false, color = (cat_cols[:c35], 0.5))


    Label(f[:, 0], "Validation RMSE", rotation = pi / 2, font = :bold)
    Label(f[5, :], "Channel type", font = :bold)

    return f
end

function plot_all_on_axis(
    ax,
    p;
    downsampler_bins = downsampler_bins,
    protocol = :Activation,
    plotting = :data,
    col = (:red, 0.2),
    lw_data = 2,
    lw_model = 2,
)
    tt = p.subject.time
    t_difs = tt[2:end] - tt[1:end-1]
    idxs = [1; findall(t_difs .== 9999.0); length(tt)]

    slices = map(idxs[1:end-1]) do id
        if id == 1
            [1; idxs[2]]
        else
            [id + 2, idxs[findfirst(idxs .== id)+1]]
        end
    end

    slice_lengths = [i[2] - i[1] for i in slices]

    if protocol == :Activation
        slices_prot = slices[findall(slice_lengths .== downsampler_bins[:Activation])]
    elseif protocol == :Deactivation
        slices_prot = slices[findall(slice_lengths .== downsampler_bins[:Deactivation])]
    elseif protocol == :Inactivation
        slices_prot = slices[findall(slice_lengths .== downsampler_bins[:Inactivation])]
    elseif protocol == :Recovery
        slices_prot = slices[findall(slice_lengths .== downsampler_bins[:Recovery])]
    else
        throw("undefined protocol")
    end

    for sl in slices_prot

        i = sl[1]
        j = sl[2]

        t = p.subject.time[i:j]
        t = t .- t[1]

        i_data = p.subject.observations.I_obs[i:j]
        i_pred = p.ipred.I_obs[i:j]

        ###idx = (t .> 90.0) .&&  (t .< 700)

        if plotting == :data
            lines!(ax, t, i_data, color = col, linewidth = lw_data, label = "Data")
        elseif plotting == :model
            lines!(ax, t, i_pred, color = col, linewidth = lw_model, label = "Model")
        end
    end
end
function plot_grid_cells(
    preds_nt,
    name,
    names_dict;
    downsampler_bins = (
        Activation = 80,
        Deactivation = 100,
        Inactivation = 180,
        Recovery = 30,
    ),
    protocol = :Activation,
    fig_w = 700,
    fig_h = 700,
    alpha_data = 0.3,
    alpha_col = 0.3,
    cat_cols = (c15 = :red, c25 = :green, c35 = :blue),
    lw_data = 2,
    lw_model = 2,
)

    preds = preds_nt[name]
    preds_temps = [p.subject.covariates.u.T for p in preds]
    preds = preds[sortperm(preds_temps)]

    n = Int(ceil(sqrt(length(preds))))

    f = Figure(resolution = (fig_w, fig_h))

    for k = 1:length(preds)

        p_i = preds[k]
        t_i = Symbol("c" * string(p_i.subject.covariates.u.T))

        i = div(k - 1, n)
        i = i == 0 ? 1 : i + 1
        j = k % n
        j = j !== 0 ? j : n

        ax = Axis(f[i, j], title = p_i.subject.id, limits = (nothing, nothing, -0.2, 1.2))
        hidedecorations!(ax, grid = false)
        plot_all_on_axis(
            ax,
            p_i;
            downsampler_bins = downsampler_bins,
            protocol = protocol,
            plotting = :data,
            col = (:black, alpha_data),
            lw_data = lw_data,
            lw_model = lw_model,
        )
        plot_all_on_axis(
            ax,
            p_i;
            downsampler_bins = downsampler_bins,
            protocol = protocol,
            plotting = :model,
            col = (cat_cols[t_i], alpha_col),
            lw_data = lw_data,
            lw_model = lw_model,
        )
    end

    e15 = LineElement(color = cat_cols.c15, linestyle = :solid, linewidth = 5)
    e25 = LineElement(color = cat_cols.c25, linestyle = :solid, linewidth = 5)
    e35 = LineElement(color = cat_cols.c35, linestyle = :solid, linewidth = 5)
    eee = LineElement(color = :white, linestyle = :solid, linewidth = 5)
    ddd = LineElement(color = :black, linestyle = :solid, linewidth = 5)

    Legend(
        f[n+1, :],
        [ddd, eee, e15, e25, e35],
        ["Data", "Individual fits at:", "15°C", "25°C", "35°C"],
        nbanks = 5,
        framevisible = false,
    )

    for i = 1:n
        rowsize!(f.layout, i, Relative(0.9 / n))
    end

    rowsize!(f.layout, n + 1, Relative(0.01))

    for i = 1:(n-2)
        println(i)
        rowgap!(f.layout, i, 5)
    end

    Label(f[0, :], names_dict[String(name)] * " " * String(protocol), font = :bold)
    ###Label(f[0, :], names_dict[String(name)] * " Validation ipreds", font=:bold)
    Label(f[:, 0], "I / Imax", rotation = pi / 2)
    Label(f[end+1, :], "Time (ms)")

    return f
end

function plot_o_∞_on_axis(
    ax,
    sims;
    alpha = 0.8,
    ribbon_alpha = 0.3,
    colors = (c15 = :red, c25 = :green, c35 = :blue),
)
    xx = -90:0.1:90

    arr15 = []
    arr25 = []
    arr35 = []

    map(sims) do s_i

        temp = s_i.subject.covariates.u.T
        c_i = Symbol("c" * string(temp))

        a1 = [i[1] for i in s_i.icoefs.iα₁[1].(xx / 80)]
        a2 = [i[1] for i in s_i.icoefs.iα₂[1].(xx / 80)]

        b1 = [i[1] for i in s_i.icoefs.iβ₁[1].(xx / 80)]
        b2 = [i[1] for i in s_i.icoefs.iβ₂[1].(xx / 80)]

        o = @. a1 * a2 / (a1 * b2 + a2 * b1 + a1 * a2)

        if temp == 15
            push!(arr15, o)
        elseif temp == 25
            push!(arr25, o)
        elseif temp == 35
            push!(arr35, o)
        end
    end

    q025_15 = quantile.(eachrow(hcat(arr15...)), 0.025)
    q975_15 = quantile.(eachrow(hcat(arr15...)), 0.975)
    median_15 = median.(eachrow(hcat(arr15...)))

    q025_25 = quantile.(eachrow(hcat(arr25...)), 0.025)
    q975_25 = quantile.(eachrow(hcat(arr25...)), 0.975)
    median_25 = median.(eachrow(hcat(arr25...)))

    q025_35 = quantile.(eachrow(hcat(arr35...)), 0.025)
    q975_35 = quantile.(eachrow(hcat(arr35...)), 0.975)
    median_35 = median.(eachrow(hcat(arr35...)))

    lines!(ax, xx, median_15, color = (colors.c15, alpha), linewidth = 2, label = "15°C")
    band!(
        ax,
        xx,
        q025_15,
        q975_15,
        color = (colors.c15, ribbon_alpha),
        label = "15°C 95% CI",
    )

    lines!(ax, xx, median_25, color = (colors.c25, alpha), linewidth = 2, label = "25°C")
    band!(
        ax,
        xx,
        q025_25,
        q975_25,
        color = (colors.c25, ribbon_alpha),
        label = "25°C 95% CI",
    )

    lines!(ax, xx, median_35, color = (colors.c35, alpha), linewidth = 2, label = "35°C")
    band!(
        ax,
        xx,
        q025_35,
        q975_35,
        color = (colors.c35, ribbon_alpha),
        label = "35°C 95% CI",
    )

end
function plot_o_∞(
    sims_nt,
    names_dict;
    fig_w = 700,
    fig_h = 700,
    alpha = 0.7,
    ribbon_alpha = 0.3,
    cat_cols = (c15 = :red, c25 = :green, c35 = :blue),
)

    n = Int(ceil(sqrt(length(sims_nt))))

    f = Figure(size = (fig_w, fig_h))

    for k = 1:length(sims_nt)

        k_i = keys(sims_nt)[k]
        sims_k = sims_nt[k_i]

        i = div(k - 1, n)
        i = i == 0 ? 1 : i + 1
        j = k % n
        j = j !== 0 ? j : n

        ax = Axis(
            f[i+1, j],
            title = names_dict[String(k_i)],
            limits = (-90, 90, -0.2, 1.2),
            xticklabelrotation = pi / 2,
        )
        plot_o_∞_on_axis(
            ax,
            sims_k;
            alpha = alpha,
            ribbon_alpha = ribbon_alpha,
            colors = cat_cols,
        )

        if j !== 1 && i < (div(length(sims_nt), n) + 1)
            hidedecorations!(ax, grid = false)
        elseif j == 1 && i < (div(length(sims_nt), n) + 1)
            hidexdecorations!(ax, grid = false)
        elseif j > 1 && i == (div(length(sims_nt), n) + 1)
            hideydecorations!(ax, grid = false)
        end

        if k == 1
            Legend(
                f[1, 1:n],
                ax,
                unique = true,
                titleposition = :top,
                framevisible = false,
                labelsize = 16,
                nbanks = 6,
                labeljustification = :center,
            )
        end
    end

    Label(f[0, :], "Open fraction at t=∞", font = :bold)
    Label(f[2:end, 0], "Fraction", rotation = pi / 2)
    Label(f[n+1, :], "Voltage (mV)")

    for col = 1:n
        colsize!(f.layout, col, Relative(1 / n * 0.9))
    end
    for row = 2:(n+1)
        rowsize!(f.layout, row, Relative(1 / n * 0.9))
    end

    ###    for col in 5:7
    ###        colsize!(f.layout, col, Relative(1/8))
    ###    end
    ###    colsize!(f.layout, 4, Relative(1/9))
    ###    colsize!(f.layout, 8, Relative(1/9))
    ###    colgap!(f.layout, 1, -20)
    ###    
    ###    for row in 1:(bp_rows-1)
    ###        ###rowsize!(f.layout, row, Relative(1/10))
    ###        rowsize!(f.layout, row, Relative(1/4))
    ###    end
    ###    
    ###    ###for row in 4:14
    ###    for row in 3:5
    ###        rowsize!(f.layout, Int(row), Relative(1/4))
    ###    end

    ###    rowgap!(f.layout, bp_rows-1, 10)
    ###    rowgap!(f.layout, bp_rows, 5)
    ###    ###for i in 4:13
    ###    for i in 3:5
    ###        rowgap!(f.layout, i, -20)
    ###    end
    ######    rowgap!(f.layout, 14, 10)
    ###    rowgap!(f.layout, 5, 10)   

    return f
end



function plot_voltage_vs_temp_on_axis(ax, cfs, vrange, trange)

    a1(v, T) = cfs.α₁(v / 80, (T - 25) / 10, 0.0)[1]
    a2(v, T) = cfs.α₂(v / 80, (T - 25) / 10, 0.0)[1]

    b1(v, T) = cfs.β₁(v / 80, (T - 25) / 10, 0.0)[1]
    b2(v, T) = cfs.β₂(v / 80, (T - 25) / 10, 0.0)[1]

    o(v, T) =
        a1(v, T) * a2(v, T) /
        (a1(v, T) * b2(v, T) + a2(v, T) * b1(v, T) + a1(v, T) * a2(v, T))

    o_mat = Iterators.product(vrange, trange)
    o_mat = map(o_mat) do (v, T)
        o(v, T)
    end

    hm = heatmap!(ax, vrange, trange, o_mat, colorrange = (0, 1))
    return hm
end
function plot_voltage_vs_temp(
    list_of_names,
    names_dict,
    vrange,
    trange,
    models_dir;
    fig_w = 700,
    fig_h = 700,
)

    n = Int(ceil(sqrt(length(list_of_names))))
    f = Figure(resolution = (fig_w, fig_h))

    for k = 1:length(list_of_names)

        name_k = list_of_names[k]
        cfs_k = deserialize(models_dir * "sciml_" * name_k * "_coefs.jls")

        i = div(k - 1, n)
        i = i == 0 ? 1 : i + 1
        j = k % n
        j = j !== 0 ? j : n

        ax = Axis(
            f[i, j],
            title = names_dict[String(name_k)],
            limits = (-90, 90, 12.5, 37.5),
            xticklabelrotation = pi / 2,
        )
        hm = plot_voltage_vs_temp_on_axis(ax, cfs_k, vrange, trange)


        if j !== 1 && i < (div(length(list_of_names), n))
            hidedecorations!(ax, grid = false)
        elseif j == 1 && i < (div(length(list_of_names), n))
            hidexdecorations!(ax, grid = false)
        elseif j > 1 && i == (div(length(list_of_names), n))
            hideydecorations!(ax, grid = false)
        end
        ###    
        ###            Legend(f[1, 1:2], ax, unique=true,
        ###            titleposition=:top, framevisible=false, labelsize=16, nbanks=6, 
        ###            labeljustification=:center
        ###        )
    end

    Colorbar(f[:, n+2], colorrange = (0, 1))
    Label(f[:, n+1], "Open fraction at t=∞", rotation = pi / 2, fontsize = 16)
    Label(f[:, 0], "Temperature (°C)", rotation = pi / 2, fontsize = 16)
    Label(f[n+0, :], "Voltage (mV)", fontsize = 16)
    ###
    ###    for col in 1:n
    ###        colsize!(f.layout, col, Relative(1/n*0.9))
    ###    end
    ###    for row in 2:(n+1)
    ###        rowsize!(f.layout, row, Relative(1/n*0.9))
    ###    end

    ###    for col in 5:7
    ###        colsize!(f.layout, col, Relative(1/8))
    ###    end
    ###    colsize!(f.layout, 4, Relative(1/9))
    ###    colsize!(f.layout, 8, Relative(1/9))
    ###    colgap!(f.layout, 1, -20)
    ###    
    ###    for row in 1:(bp_rows-1)
    ###        ###rowsize!(f.layout, row, Relative(1/10))
    ###        rowsize!(f.layout, row, Relative(1/4))
    ###    end
    ###    
    ###    ###for row in 4:14
    ###    for row in 3:5
    ###        rowsize!(f.layout, Int(row), Relative(1/4))
    ###    end

    ###    rowgap!(f.layout, bp_rows-1, 10)
    ###    rowgap!(f.layout, bp_rows, 5)
    ###    ###for i in 4:13
    ###    for i in 3:5
    ###        rowgap!(f.layout, i, -20)
    ###    end
    ######    rowgap!(f.layout, 14, 10)
    ###    rowgap!(f.layout, 5, 10)   

    return f
end


function plot_reaction_rates_on_axis(
    ax,
    sims;
    alpha = 0.8,
    ribbon_alpha = 0.3,
    colors = (a1 = :red, a2 = :green, b1 = :blue, b2 = :yellow),
)
    xx = -90:0.1:90

    arr_a1 = []
    arr_a2 = []
    arr_b1 = []
    arr_b2 = []

    map(sims) do s_i

        temp = s_i.subject.covariates.u.T
        c_i = Symbol("c" * string(temp))

        a1 = [i[1] for i in s_i.icoefs.iα₁[1].(xx / 80)]
        a2 = [i[1] for i in s_i.icoefs.iα₂[1].(xx / 80)]

        b1 = [i[1] for i in s_i.icoefs.iβ₁[1].(xx / 80)]
        b2 = [i[1] for i in s_i.icoefs.iβ₂[1].(xx / 80)]

        if temp == 15
            push!(arr_a1, a1)
            push!(arr_a2, a2)
            push!(arr_b1, b1)
            push!(arr_b2, b2)
        elseif temp == 25
            push!(arr_a1, a1)
            push!(arr_a2, a2)
            push!(arr_b1, b1)
            push!(arr_b2, b2)
        elseif temp == 35
            push!(arr_a1, a1)
            push!(arr_a2, a2)
            push!(arr_b1, b1)
            push!(arr_b2, b2)
        end
    end

    q025_a1 = quantile.(eachrow(hcat(arr_a1...)), 0.025)
    q975_a1 = quantile.(eachrow(hcat(arr_a1...)), 0.975)
    median_a1 = median.(eachrow(hcat(arr_a1...)))

    q025_a2 = quantile.(eachrow(hcat(arr_a2...)), 0.025)
    q975_a2 = quantile.(eachrow(hcat(arr_a2...)), 0.975)
    median_a2 = median.(eachrow(hcat(arr_a2...)))

    q025_b1 = quantile.(eachrow(hcat(arr_b1...)), 0.025)
    q975_b1 = quantile.(eachrow(hcat(arr_b1...)), 0.975)
    median_b1 = median.(eachrow(hcat(arr_b1...)))

    q025_b2 = quantile.(eachrow(hcat(arr_b2...)), 0.025)
    q975_b2 = quantile.(eachrow(hcat(arr_b2...)), 0.975)
    median_b2 = median.(eachrow(hcat(arr_b2...)))

    lines!(ax, xx, median_a1, color = (colors.a1, alpha), linewidth = 2, label = "α₁")
    band!(ax, xx, q025_a1, q975_a1, color = (colors.a1, ribbon_alpha), label = "α₁ 95% CI")

    lines!(
        ax,
        xx,
        median_a2,
        color = (colors.a2, alpha),
        linewidth = 2,
        linestyle = :dash,
        label = "α₂",
    )
    band!(ax, xx, q025_a2, q975_a2, color = (colors.a2, ribbon_alpha), label = "α₂ 95% CI")

    lines!(ax, xx, median_b1, color = (colors.b1, alpha), linewidth = 2, label = "β₁")
    band!(ax, xx, q025_b1, q975_b1, color = (colors.b1, ribbon_alpha), label = "β₁ 95% CI")

    lines!(
        ax,
        xx,
        median_b2,
        color = (colors.b2, alpha),
        linewidth = 2,
        linestyle = :dash,
        label = "β₂",
    )
    band!(ax, xx, q025_b2, q975_b2, color = (colors.b2, ribbon_alpha), label = "β₂ 95% CI")
end
function plot_reactions_grid(
    sims_nt,
    names_dict;
    fig_w = 700,
    fig_h = 700,
    alpha = 0.7,
    ribbon_alpha = 0.3,
    cat_cols = (a1 = :red, a2 = :green, b1 = :blue, b2 = :blue),
)

    n = Int(ceil(sqrt(length(sims_nt))))

    f = Figure(resolution = (fig_w, fig_h))

    for k = 1:length(sims_nt)

        k_i = keys(sims_nt)[k]
        sims_k = sims_nt[k_i]

        i = div(k - 1, n)
        i = i == 0 ? 1 : i + 1
        j = k % n
        j = j !== 0 ? j : n

        ax = Axis(
            f[i+1, j],
            title = names_dict[String(k_i)],
            limits = (-90, 90, nothing, nothing),
            xticklabelrotation = pi / 2,
        )
        plot_reaction_rates_on_axis(
            ax,
            sims_k;
            alpha = alpha,
            ribbon_alpha = ribbon_alpha,
            colors = cat_cols,
        )

        if j !== 1 && i < (div(length(sims_nt), n) + 1)
            ###hidedecorations!(ax, grid=false)
            hidexdecorations!(ax, grid = false)
        elseif j == 1 && i < (div(length(sims_nt), n) + 1)
            hidexdecorations!(ax, grid = false)
        elseif j > 1 && i == (div(length(sims_nt), n) + 1)
            hideydecorations!(ax, grid = false)
        end

        if k == 1
            Legend(
                f[1, 1:n],
                ax,
                unique = true,
                titleposition = :top,
                framevisible = false,
                labelsize = 16,
                nbanks = 6,
                labeljustification = :center,
            )
        end
    end

    Label(f[0, :], "Reaction rates", font = :bold)
    Label(f[2:end, 0], "Reaction rate (ms⁻¹)", rotation = pi / 2)
    Label(f[n+1, :], "Voltage (mV)")

    for col = 1:n
        colsize!(f.layout, col, Relative(1 / n * 0.9))
    end
    for row = 2:(n+1)
        rowsize!(f.layout, row, Relative(1 / n * 0.9))
    end

    return f
end


function plot_reaction_rates_on_2_axes(
    f,
    k,
    sims;
    alpha = 0.8,
    ribbon_alpha = 0.3,
    colors = (a1 = :red, a2 = :green, b1 = :blue, b2 = :yellow),
)
    xx = -90:0.1:90

    arr_a1 = []
    arr_a2 = []
    arr_b1 = []
    arr_b2 = []

    map(sims) do s_i
        a1 = [i[1] for i in s_i.icoefs.iα₁[1].(xx / 80)]
        a2 = [i[1] for i in s_i.icoefs.iα₂[1].(xx / 80)]

        b1 = [i[1] for i in s_i.icoefs.iβ₁[1].(xx / 80)]
        b2 = [i[1] for i in s_i.icoefs.iβ₂[1].(xx / 80)]

        push!(arr_a1, a1)
        push!(arr_a2, a2)
        push!(arr_b1, b1)
        push!(arr_b2, b2)
    end

    q025_a1 = quantile.(eachrow(hcat(arr_a1...)), 0.025)
    q975_a1 = quantile.(eachrow(hcat(arr_a1...)), 0.975)
    median_a1 = median.(eachrow(hcat(arr_a1...)))

    q025_a2 = quantile.(eachrow(hcat(arr_a2...)), 0.025)
    q975_a2 = quantile.(eachrow(hcat(arr_a2...)), 0.975)
    median_a2 = median.(eachrow(hcat(arr_a2...)))

    q025_b1 = quantile.(eachrow(hcat(arr_b1...)), 0.025)
    q975_b1 = quantile.(eachrow(hcat(arr_b1...)), 0.975)
    median_b1 = median.(eachrow(hcat(arr_b1...)))

    q025_b2 = quantile.(eachrow(hcat(arr_b2...)), 0.025)
    q975_b2 = quantile.(eachrow(hcat(arr_b2...)), 0.975)
    median_b2 = median.(eachrow(hcat(arr_b2...)))

    max_y = maximum(vcat(q975_a1, q975_a2, q975_b1, q975_b2))

    ax1 = Axis(
        f[k, 1],
        limits = (-90, 90, -max_y * 0.2, max_y * 1.1),
        xticklabelrotation = pi / 2,
    )
    lines!(ax1, xx, median_a1, color = (colors.a, alpha), linewidth = 2, label = "α₁")
    band!(ax1, xx, q025_a1, q975_a1, color = (colors.a, ribbon_alpha), label = "α₁ 95% CI")

    lines!(ax1, xx, median_b1, color = (colors.b, alpha), linewidth = 2, label = "β₁")
    band!(ax1, xx, q025_b1, q975_b1, color = (colors.b, ribbon_alpha), label = "β₁ 95% CI")


    ax2 = Axis(
        f[k, 2],
        limits = (-90, 90, -max_y * 0.2, max_y * 1.1),
        xticklabelrotation = pi / 2,
    )
    lines!(ax2, xx, median_a2, color = (colors.a, alpha), linewidth = 2, label = "α₂")
    band!(ax2, xx, q025_a2, q975_a2, color = (colors.a, ribbon_alpha), label = "α₂ 95% CI")

    lines!(ax2, xx, median_b2, color = (colors.b, alpha), linewidth = 2, label = "β₂")
    band!(ax2, xx, q025_b2, q975_b2, color = (colors.b, ribbon_alpha), label = "β₂ 95% CI")

    return ax1, ax2
end
function plot_reactions_grid_at_temp(
    sims_nt,
    list_of_names,
    names_dict,
    temp;
    fig_w = 700,
    fig_h = 700,
    alpha = 0.7,
    ribbon_alpha = 0.3,
    cat_cols = (a1 = :red, a2 = :green, b1 = :blue, b2 = :blue),
)

    f = Figure(resolution = (fig_w, fig_h))

    for (k, name) in enumerate(list_of_names)

        k_i = keys(sims_nt)[k]
        sims_k = [s for s in sims_nt[k_i] if s.subject.covariates.u.T == temp]

        ax1, ax2 = plot_reaction_rates_on_2_axes(
            f,
            k + 2,
            sims_k;
            colors = cat_cols,
            alpha = alpha,
            ribbon_alpha = ribbon_alpha,
        )
        Label(f[k+2, 3], names_dict[name])

        if k !== length(list_of_names)
            hidexdecorations!(ax1, grid = false)
            hideydecorations!(ax1, grid = false)#, ticks=false, ticklabels=false)

            hidexdecorations!(ax2, grid = false)
            hideydecorations!(ax2, grid = false)
        else
            hidexdecorations!(ax1, grid = false)#, ticks=false, ticklabels=false)
            hideydecorations!(ax1, grid = false)# , ticks=false, ticklabels=false)

            hidexdecorations!(ax2, grid = false)#, ticks=false, ticklabels=false)
            hideydecorations!(ax2, grid = false)
        end
    end

    Label(f[2, 1], "Closed state 1")
    Label(f[2, 2], "Closed state 2")
    Label(f[0, :], "Reaction rates at " * string(temp) * "°C", font = :bold)
    Label(f[2:end, 0], "Reaction rate (ms⁻¹)", rotation = pi / 2)
    Label(f[length(list_of_names)+3, :], "Voltage (mV)")

    Legend(
        f[1, 1:3],
        [
            PolyElement(color = (cat_cols[:a], alpha))
            PolyElement(color = (cat_cols[:a], ribbon_alpha))
            PolyElement(color = (cat_cols[:b], alpha))
            PolyElement(color = (cat_cols[:b], ribbon_alpha))
        ],
        [
            "Fwd. rate α(V)"
            "Fwd. rate 95% CI"
            "Bwd. rate β(V)"
            "Bwd. rate 95% CI"
        ],
        framevisible = false,
        nbanks = 4,
    )

    for col = 1:2
        colsize!(f.layout, col, Relative(0.45))
    end
    for row = 2:(length(list_of_names)+1)
        rowsize!(f.layout, row, Relative(1 / length(list_of_names) * 0.9))
    end


    return f
end

#######################
### BERNSTEIN PLOTS ###
#######################


function plot_boxplots_bernstein(
    preds_nt,
    rmse_nt,
    list_of_names,
    names_dict;
    fig_w = 700,
    fig_h = 700,
)

    f = Figure(resolution = (fig_w, fig_h))
    bp_x = Vector{Float64}()
    bp_y = Vector{Float64}()

    for y = 1:length(list_of_names)

        ctype = list_of_names[y]

        preds = preds_nt[Symbol(ctype)]

        append!(bp_x, repeat([y], length(preds)))
        append!(bp_y, rmse_nt[Symbol(ctype)])
    end

    ax_bp1 = Axis(
        f[1, :],
        xticks = (unique(bp_x), [names_dict[i] for i in list_of_names]),
        xticklabelrotation = pi / 4,
        title = "DeepNLME Kv model validation performance",
        limits = (nothing, nothing, 0.00, nothing),
        xgridvisible = false,
    )
    boxplot!(ax_bp1, bp_x, bp_y, show_notch = false, color = (:black, 0.5))

    Label(f[:, 0], "Validation RMSE", rotation = pi / 2, font = :bold)
    Label(f[2, :], "Channel type", font = :bold)

    rowsize!(f.layout, 1, Relative(0.95))
    rowgap!(f.layout, 1, 1)

    return f
end
