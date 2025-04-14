using SciMLHHModels
using CairoMakie
using StatsBase
using Serialization
using HypothesisTests
using DataFrames
using CSV
using Peaks

function get_n_spikes(arr, t)
    d = findmaxima(collect(skipmissing(arr)))
    return sum(d.heights .> 0) / (t / 1000)
end

nrn_07_sciml = DataFrame(CSV.File("nrn_results/07_results_sciml.csv"));
nrn_07_hh = DataFrame(CSV.File("nrn_results/07_results_hh.csv"));

sciml_ou = map(names(nrn_07_sciml)[3:end]) do n
    parse(Float64, split(n, "_")[2])
end
sciml_n = map(eachcol(nrn_07_sciml)[3:end]) do c
    get_n_spikes(c, nrn_07_sciml.t[end])
end

hh_ou = map(names(nrn_07_hh)[3:end]) do n
    parse(Float64, split(n, "_")[2])
end
hh_n = map(eachcol(nrn_07_hh)[3:end]) do c
    get_n_spikes(c, nrn_07_hh.t[end])
end

ou_sciml = unique(sciml_ou)
medians_sciml = Vector{Float64}()
q025_sciml = Vector{Float64}()
q975_sciml = Vector{Float64}()
foreach(ou_sciml) do o
    idxs = sciml_ou .== o
    push!(medians_sciml, median(sciml_n[idxs]))
    push!(q025_sciml, quantile(sciml_n[idxs], 0.025))
    push!(q975_sciml, quantile(sciml_n[idxs], 0.975))
end

ou_hh = unique(hh_ou)
medians_hh = Vector{Float64}()
q025_hh = Vector{Float64}()
q975_hh = Vector{Float64}()
foreach(ou_hh) do ou
    idxs = hh_ou .== ou
    push!(medians_hh, median(hh_n[idxs]))
    push!(q025_hh, quantile(hh_n[idxs], 0.025))
    push!(q975_hh, quantile(hh_n[idxs], 0.975))
end


f = Figure(size = (800, 250));
ax =
    Axis(f[2, 1], ylabel = "Spontaneous firing (Hz)", xlabel = "Noise standard deviation σ");

lines!(
    ax,
    ou_sciml,
    medians_sciml,
    color = :black,
    label = "Sampled combinations of SciML channels",
)
band!(ax, ou_sciml, q025_sciml, q975_sciml, color = (:black, 0.2), label = "95% CI")

lines!(ax, ou_hh, medians_hh, color = :red, label = "Masoli et al. (2015)")
band!(ax, ou_hh, q025_hh, q975_hh, color = (:red, 0.2), label = "95% CI")

Legend(f[1, 1], ax, framevisible = false, nbanks = 4)
Label(
    f[0, :],
    "Spontaneous activity under Ornstein-Uhlenbeck noise",
    font = :bold,
    fontsize = 16,
)

rowsize!(f.layout, 2, Relative(0.95))
colsize!(f.layout, 1, Relative(0.95))

save("Plots/nrn_results.png", f)

###df_nt = (;
###    s01 = nrn_07_sciml[1:end-1, [i for i in names(nrn_07_sciml) if occursin("0.1", i)]],
###    s02 = nrn_07_sciml[1:end-1, [i for i in names(nrn_07_sciml) if occursin("0.2", i)]],
######    i01_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("0.1", i)]],
######    i02_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("0.2", i)]],
######    i05_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("0.5", i)]],
######    i10_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("1.0", i)]],
######    i15_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("1.5", i)]],
######    i22_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("2.2", i)]],
###);
###
###df_nt_hh = (;
###    s01 = nrn_07_hh[1:end-1, [i for i in names(nrn_07_hh) if occursin("0.1", i)]],
###    s02 = nrn_07_hh[1:end-1, [i for i in names(nrn_07_hh) if occursin("0.2", i)]],
###    s03 = nrn_07_hh[1:end-1, [i for i in names(nrn_07_hh) if occursin("0.3", i)]],
###    s04 = nrn_07_hh[1:end-1, [i for i in names(nrn_07_hh) if occursin("0.4", i)]],
###    s05 = nrn_07_hh[1:end-1, [i for i in names(nrn_07_hh) if occursin("0.5", i)]],
###);


###t = nrn_07_sciml[1:end-1,:t];
###idx = t .> 350 #.&& t .< 221;
###t_ = deepcopy(t[idx]);
###t_ = t_ .- t_[1];
###
###lims=(nothing, nothing, -80, 40)
###f = Figure(size=(700, 700))
###
###for (k, sym) in enumerate(keys(df_nt))
###    for (i, col) in enumerate(eachcol(df_nt[sym]))
###        ax_i = Axis(f[i, k])
###        hidedecorations!(ax_i)
###        hidespines!(ax_i)
###        lines!(ax_i, t_, col[idx], color=(:black, 1.0))
###    end
###end;
###
###for (k, sym) in enumerate(keys(df_nt_hh))
###    for (i, col) in enumerate(eachcol(df_nt_hh[sym]))
###        ax_i = Axis(f[6+i, k])
###        hidedecorations!(ax_i)
###        hidespines!(ax_i)
###        lines!(ax_i, t_, col[idx], color=(:black, 1.0))
###    end
###end;
###
###Label(f[:,0], "Voltage at soma", rotation=pi/2);
###Label(f[0,1], "σ=0.1")
###Label(f[0,2], "σ=0.2")
###Label(f[0,3], "σ=0.3")
###Label(f[0,4], "σ=0.4")
###Label(f[0,5], "σ=0.5")
###Label(f[8,:], "Time");
###
###Label(f[1,6], "Channel \n Draw 1");
###Label(f[2,6], "Channel \n Draw 2");
###Label(f[3,6], "Channel \n Draw 3");
###Label(f[4,6], "Channel \n Draw 4");
###Label(f[5,6], "Channel \n Draw 5");
###Label(f[6,6], "Channel \n Draw 6");
###Label(f[7,6], "Masoli et al. \n channels");

###colsize!(fig.layout, 1, Relative(0.41))
###colsize!(fig.layout, 2, Relative(0.41))
###
###foreach(1:5) do i
###    rowsize!(fig.layout, i, Relative(0.16))
###end
###
###save("Plots/nrn_03.png", fig)



###nrn_03_sciml = DataFrame(CSV.File("nrn_results/03_results_sciml.csv"));
###nrn_03_hh    = DataFrame(CSV.File("nrn_results/03_results_classical.csv"));
###
###df_nt = (;
###    i01 = nrn_03_sciml[1:end-1, [i for i in names(nrn_03_sciml) if occursin("0.1", i)]],
###    i02 = nrn_03_sciml[1:end-1, [i for i in names(nrn_03_sciml) if occursin("0.2", i)]],
###    i05 = nrn_03_sciml[1:end-1, [i for i in names(nrn_03_sciml) if occursin("0.5", i)]],
###    i10 = nrn_03_sciml[1:end-1, [i for i in names(nrn_03_sciml) if occursin("1.0", i)]],
###    i15 = nrn_03_sciml[1:end-1, [i for i in names(nrn_03_sciml) if occursin("1.5", i)]],
###    i22 = nrn_03_sciml[1:end-1, [i for i in names(nrn_03_sciml) if occursin("2.2", i)]],
###    i01_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("0.1", i)]],
###    i02_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("0.2", i)]],
###    i05_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("0.5", i)]],
###    i10_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("1.0", i)]],
###    i15_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("1.5", i)]],
###    i22_hh = nrn_03_hh[1:end-1, [i for i in names(nrn_03_hh) if occursin("2.2", i)]],
###);
###
###t = nrn_03_sciml[1:end-1,:t];
###idx = t .> 150 #.&& t .< 221;
###t_ = deepcopy(t[idx]);
###t_ = t_ .- t_[1];
###
###med_nt = map(df_nt) do i
###    median.(eachrow(i))[idx];
###end;
###q025_nt = map(df_nt) do i
###    quantile.(eachrow(i), 0.025)[idx];
###end;
###q975_nt = map(df_nt) do i
###    quantile.(eachrow(i), 0.975)[idx];
###end;
###
###lims=(nothing, nothing, -80, 40)
###fig = Figure(size=(700, 700))
###ax_nt = (
###    Axis(fig[1,1], limits=lims),
###    Axis(fig[2,1], limits=lims),
###    Axis(fig[3,1], limits=lims),
###    Axis(fig[4,1], limits=lims),
###    Axis(fig[5,1], limits=lims),
###    Axis(fig[6,1], limits=lims),
###    Axis(fig[1,2], limits=lims),
###    Axis(fig[2,2], limits=lims),
###    Axis(fig[3,2], limits=lims),
###    Axis(fig[4,2], limits=lims),
###    Axis(fig[5,2], limits=lims),
###    Axis(fig[6,2], limits=lims),
###);
###ax_nt = NamedTuple{keys(df_nt)}(ax_nt);
###
###foreach(ax_nt) do i
###    hidedecorations!(i)
###    hidespines!(i)
###end
###
###foreach(keys(med_nt)) do sym
###    foreach(eachcol(df_nt[sym])) do i 
###        if occursin("hh", string(sym))
###            lines!(ax_nt[sym],t_, i[idx], color=(:black, 1.0))
###        else
###            lines!(ax_nt[sym],t_, i[idx], color=(:black, 0.1))
###        end
###    end
######    lines!(ax_nt[sym],t_, med_nt[sym], color=(:black, 1))
######    band!(ax_nt[sym], t_, q025_nt[sym], q975_nt[1], color=(:black, 0.5))
###end;
###
###Label(fig[:,0], "Voltage at soma", rotation=pi/2);
###Label(fig[7,:], "Time");
###Label(fig[0,1], "SciML channels")
###Label(fig[0,2], "Masoli et al. channels")
###Label(fig[0,3], "Injected current")
###
###Label(fig[1,3], "0.1nA");
###Label(fig[2,3], "0.2nA");
###Label(fig[3,3], "0.5nA");
###Label(fig[4,3], "1.0nA");
###Label(fig[5,3], "1.5nA");
###Label(fig[6,3], "2.2nA");
###
###colsize!(fig.layout, 1, Relative(0.41))
###colsize!(fig.layout, 2, Relative(0.41))
###
###foreach(1:5) do i
###    rowsize!(fig.layout, i, Relative(0.16))
###end
###
###save("Plots/nrn_03.png", fig)
