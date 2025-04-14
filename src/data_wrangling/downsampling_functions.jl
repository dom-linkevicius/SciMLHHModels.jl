


function M4downsample(t, s, nbins)

    if length(t) !== length(s)
        error("Length of time and signal arrays is not equal")
    end

    bins = Int.(floor.(LinRange(1, length(t), nbins)))
    edges = [(bins[i], bins[i+1] - 1) for i = 1:(length(bins)-1)]

    t_down = Vector{eltype(t)}()
    s_down = Vector{eltype(s)}()

    map(edges) do (i, j)
        t_i = t[i:j]
        s_i = s[i:j]

        max_idx = argmax(s_i[2:end-1])
        min_idx = argmin(s_i[2:end-1])

        ss_i = [s_i[1]; s_i[min_idx]; s_i[max_idx]; s_i[end]] + rand(4) * 1e-3
        ts_i = [t_i[1]; t_i[min_idx]; t_i[max_idx]; t_i[end]] + rand(4) * 1e-3

        sort_idx = sortperm(ts_i)

        append!(t_down, ts_i[sort_idx])
        append!(s_down, ss_i[sort_idx])
    end

    return t_down, s_down
end
