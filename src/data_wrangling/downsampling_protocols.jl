function icr(r1, r2, n)
    Int.(ceil.(LinRange(r1, r2, n)))
end


function act_downsampler(
    i,
    t;
    set_baseline_i = false,
    normalize_i = false,
    act_norm = nothing,
    denoiser = x -> x,
    downsampler = (t, s) -> (t, s),
    downsampler_bins = nothing,
    exclude_negatives = false,
)

    if set_baseline_i
        i = i .- mean(i[1:385])
    end

    i[1000:5991] = denoiser(i[1000:5991])

    if normalize_i && act_norm !== nothing
        i = i / act_norm
    end

    if exclude_negatives
        i = Vector{Union{Float64,Missing}}(i)
        idxs = i .< -0.01
        i[idxs] .= missing
    end

    sub1 = i[icr(1, 385, 3)]
    t1 = t[icr(1, 385, 3)]
    sub2 = i[icr(400, 490, 3)]
    t2 = t[icr(400, 490, 3)]
    sub3 = i[icr(500, 980, 3)]
    t3 = t[icr(500, 980, 3)]

    sub4 = []
    t4 = []

    ###    sub5 = i[1000:5991]
    ###    t5   = t[1000:5991]
    t5, sub5 = downsampler(t[1000:5991], i[1000:5991], downsampler_bins[:Activation])

    t6 = t[icr(6100, 6990, 3)]
    sub6 = i[icr(6100, 6990, 3)]


    i_new = [sub1; sub2; sub3; sub4; sub5; sub6]
    t_new = [t1; t2; t3; t4; t5; t6]

    return i_new, t_new
end


function dea_downsampler(
    i,
    t;
    set_baseline_i = false,
    rescale = false,
    max_act = nothing,
    normalize_i = false,
    act_norm = nothing,
    denoiser = x -> x,
    downsampler = (t, s) -> (t, s),
    downsampler_bins = nothing,
    exclude_negatives = false,
)

    if set_baseline_i
        i = i .- mean(i[1:385])
    end

    i[1000:3991] = denoiser(i[1000:3991])
    i[4100:5991] = denoiser(i[4100:5991])

    if rescale && max_act !== nothing
        max_dea = maximum(i[1000:3991])
        ratio = max_act / max_dea
        i = i * ratio
    end

    if normalize_i && act_norm !== nothing
        i = i / act_norm
    end

    if exclude_negatives
        i = Vector{Union{Float64,Missing}}(i)
        idxs = i .< -0.01
        i[idxs] .= missing
    end

    sub1 = i[icr(1, 385, 3)]
    t1 = t[icr(1, 385, 3)]
    sub2 = i[icr(400, 490, 3)]
    t2 = t[icr(400, 490, 3)]
    sub3 = i[icr(500, 980, 3)]
    t3 = t[icr(500, 980, 3)]

    ###    sub5 = i[1000:3991]
    ###    t5   = t[1000:3991]
    t5, sub5 = downsampler(t[1000:3991], i[1000:3991], downsampler_bins[:Deactivation][1])

    ###    sub6 = i[4100:5991]
    ###    t6   = t[4100:5991]
    t6, sub6 = downsampler(t[4100:5991], i[4100:5991], downsampler_bins[:Deactivation][2])

    sub7 = i[icr(6100, 6990, 3)]
    t7 = t[icr(6100, 6990, 3)]

    i_new = [sub1; sub2; sub3; sub5; sub6; sub7]
    t_new = [t1; t2; t3; t5; t6; t7]

    return i_new, t_new
end


function ina_downsampler(
    i,
    t;
    set_baseline_i = false,
    rescale = false,
    max_act = nothing,
    normalize_i = false,
    act_norm = nothing,
    denoiser = x -> x,
    downsampler = (t, s) -> (t, s),
    downsampler_bins = nothing,
    exclude_negatives = false,
)

    if set_baseline_i
        i = i .- mean(i[1:385])
    end

    i[1000:15990] = denoiser(i[1000:15990])
    i[16100:16981] = denoiser(i[16100:16981])

    if rescale && max_act !== nothing
        max_ina = maximum(i[1000:15990])
        ratio = max_act / max_ina
        i = i * ratio
    end

    if normalize_i && act_norm !== nothing
        i = i / act_norm
    end

    if exclude_negatives
        i = Vector{Union{Float64,Missing}}(i)
        idxs = i .< -0.01
        i[idxs] .= missing
    end

    sub1 = i[icr(1, 385, 3)]
    t1 = t[icr(1, 385, 3)]
    sub2 = i[icr(400, 490, 3)]
    t2 = t[icr(400, 490, 3)]
    sub3 = i[icr(500, 980, 3)]
    t3 = t[icr(500, 980, 3)]

    t5, sub5 = downsampler(t[1000:15990], i[1000:15990], downsampler_bins[:Inactivation][1])

    t6, sub6 =
        downsampler(t[16100:16981], i[16100:16981], downsampler_bins[:Inactivation][2])

    sub7 = i[icr(17100, 17490, 3)]
    t7 = t[icr(17100, 17490, 3)]

    i_new = [sub1; sub2; sub3; sub5; sub6; sub7]
    t_new = [t1; t2; t3; t5; t6; t7]

    return i_new, t_new
end


function rec_downsampler(
    i,
    t;
    set_baseline_i = false,
    rescale = false,
    max_act = nothing,
    normalize_i = false,
    act_norm = nothing,
    denoiser = x -> x,
    downsampler = (t, s) -> (t, s),
    downsampler_bins = nothing,
    exclude_negatives = false,
)

    li = length(i)

    if set_baseline_i
        i = i .- mean(i[1:385])
    end

    i[1000:15990] = denoiser(i[1000:15990])
    i[(li-2995):(li-1000)] = denoiser(i[(li-2995):(li-1000)])

    if rescale && max_act !== nothing
        max_rec = maximum(i[1000:15990])
        ratio = max_act / max_rec
        i = i * ratio
    end

    if normalize_i && act_norm !== nothing
        i = i / act_norm
    end

    if exclude_negatives
        i = Vector{Union{Float64,Missing}}(i)
        idxs = i .< -0.01
        i[idxs] .= missing
    end

    sub1 = i[icr(1, 385, 3)]
    t1 = t[icr(1, 385, 3)]
    sub2 = i[icr(400, 490, 3)]
    t2 = t[icr(400, 490, 3)]
    sub3 = i[icr(500, 980, 3)]
    t3 = t[icr(500, 980, 3)]

    ###    sub4 = i[1000:15990]
    ###    t4   = t[1000:15990]
    t4, sub4 = downsampler(t[1000:15990], i[1000:15990], downsampler_bins[:Recovery][1])

    sub5 = i[icr(16100, li - 3020, 3)]
    t5 = t[icr(16100, li - 3020, 3)]

    ###    sub6 = i[(li-2995):(li-1000)]
    ###    t6   = t[(li-2995):(li-1000)]
    t6, sub6 = downsampler(
        t[(li-2995):(li-1000)],
        i[(li-2995):(li-1000)],
        downsampler_bins[:Recovery][2],
    )

    sub7 = i[icr(li - 900, li, 3)]
    t7 = t[icr(li - 900, li, 3)]

    i_new = [sub1; sub2; sub3; sub4; sub5; sub6; sub7]
    t_new = [t1; t2; t3; t4; t5; t6; t7]

    return i_new, t_new
end