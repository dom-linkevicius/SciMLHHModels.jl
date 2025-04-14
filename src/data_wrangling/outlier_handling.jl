function exclude_outliers_deactivation(i_act_nt, i_dea_nt, outlier_cutoff)

    act70 = i_act_nt.act_p70
    act70 = act70 .- mean(act70[1:385])
    amax = maximum(act70[1000:5991])
    act70 = act70[1000:3991]

    ks = map(keys(i_dea_nt)) do k
        p = i_dea_nt[k]
        p_j = p[1000:3991] .- mean(p[1:385])
        pmax = maximum(p[1000:3991])
        ratio = amax / pmax
        p_j = p_j * ratio

        MAPE = mean(abs.((act70 - p_j) ./ act70))
        MAPE < outlier_cutoff ? k : missing
    end

    return Tuple(skipmissing(ks))
end


function exclude_outliers_inactivation(i_act_nt, i_ina_nt, outlier_cutoff)

    act80 = i_act_nt.act_p80
    act80 = act80 .- mean(act80[1:385])
    amax = maximum(act80[1000:5991])

    ks = map(keys(i_ina_nt)) do k

        p_ina = i_ina_nt[k]
        k_act = Symbol("act_" * string(k)[5:end])
        p_act = i_act_nt[k_act]

        p_ina = p_ina[1000:5991] .- mean(p_ina[1:385])
        p_act = p_act[1000:5991] .- mean(p_act[1:385])

        ina_max = maximum(p_ina)
        act_max = maximum(p_act)

        ina_ratio = amax / ina_max
        act_ratio = amax / act_max

        p_ina = p_ina * ina_ratio
        p_act = p_act * act_ratio

        MAPE = mean(abs.((p_act - p_ina) ./ p_act))
        MAPE < outlier_cutoff ? k : missing
    end

    return Tuple(skipmissing(ks))
end


function exclude_outliers_recovery(i_act_nt, i_rec_nt, outlier_cutoff)

    act50 = i_act_nt.act_p50
    act50 = act50 .- mean(act50[1:385])
    amax = maximum(act50[1000:5991])
    act50 = act50[1000:5991]

    last_vals = map(i_rec_nt) do p
        p[15990]
    end

    med = median(collect(last_vals))
    sd = std(collect(last_vals))

    ks = map(keys(i_rec_nt)) do k
        p = i_rec_nt[k]
        p_j = p[1000:5991] .- mean(p[1:385])
        pmax = maximum(p[1000:3991])
        ratio = amax / pmax
        p_j = p_j * ratio

        MAPE = mean(abs.((act50 - p_j) ./ act50))
        ((MAPE < outlier_cutoff) && (abs(p[15990] - med) / sd < 1)) ? k : missing
    end

    return Tuple(skipmissing(ks))
end