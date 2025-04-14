struct CellRecordings
    cell_id::String
    cell_type::Vector{Float64}
    temp::Int
    i::NamedTuple
    t::NamedTuple
    rec_50::Any
end


function load_folder(folder_name)

    fnames = readdir(folder_name)

    hdf5_files = map(fnames) do f
        hdf5_file = HDF5.h5open(folder_name * "/" * f, "r")
        hdf5_read = HDF5.read(hdf5_file)
        HDF5.close(hdf5_file)
        hdf5_read
    end

    return hdf5_files, fnames

end


function hdf5_to_CellRecordings(
    hdf5_data,
    fnames,
    channel_float;
    exclude_cells=[],
    verbose=false,
    exclude_outliers=true,
    outlier_cutoff=1.0,
)


    act_symbols = (
        :act_m90,
        :act_m80,
        :act_m70,
        :act_m60,
        :act_m50,
        :act_m40,
        :act_m30,
        :act_m20,
        :act_m10,
        :act_0,
        :act_p10,
        :act_p20,
        :act_p30,
        :act_p40,
        :act_p50,
        :act_p60,
        :act_p70,
        :act_p80,
    )
    dea_symbols = (
        :dea_m80,
        :dea_m70,
        :dea_m60,
        :dea_m50,
        :dea_m40,
        :dea_m30,
        :dea_m20,
        :dea_m10,
        :dea_0,
        :dea_p10,
        :dea_p20,
        :dea_p30,
    )
    ina_symbols = (
        :ina_m40,
        :ina_m30,
        :ina_m20,
        :ina_m10,
        :ina_0,
        :ina_p10,
        :ina_p20,
        :ina_p30,
        :ina_p40,
        :ina_p50,
        :ina_p60,
        :ina_p70,
    )
    rec_symbols = (
        :rec_50,
        :rec_200,
        :rec_350,
        :rec_500,
        :rec_650,
        :rec_800,
        :rec_950,
        :rec_1100,
        :rec_1250,
        :rec_1400,
        :rec_1550,
        :rec_1700,
        :rec_1850,
        :rec_2000,
        :rec_2150,
        :rec_2300,
    )

    recordings = map(zip(hdf5_data, fnames)) do (h, n)

        id, temp = split(n, "_")[[1, 3]]
        if verbose
            println("Cell id: ", id)
        end

        if id in exclude_cells
            missing
        else

            i_all_nt = []
            t_all_nt = []

            cell_prots = keys(h["acquisition"]["timeseries"])

            if "Activation" in cell_prots
                i_act_nt = NamedTuple(
                    zip(
                        act_symbols,
                        Vector.(
                            eachrow(
                                h["acquisition"]["timeseries"]["Activation"]["repetitions"]["repetition2"]["data"],
                            )
                        ),
                    ),
                )
                t_act = repeat(
                    [collect(LinRange(0, 700, length(first(i_act_nt))))],
                    length(i_act_nt),
                )
                t_act_nt = NamedTuple{act_symbols}(t_act)
                push!(i_all_nt, i_act_nt)
                push!(t_all_nt, t_act_nt)
            end

            if "Deactivation" in cell_prots
                i_dea_nt = NamedTuple(
                    zip(
                        dea_symbols,
                        Vector.(
                            eachrow(
                                h["acquisition"]["timeseries"]["Deactivation"]["repetitions"]["repetition1"]["data"],
                            )
                        ),
                    ),
                )
                t_dea = repeat(
                    [collect(LinRange(0, 700, length(first(i_dea_nt))))],
                    length(i_dea_nt),
                )
                t_dea_nt = NamedTuple{keys(i_dea_nt)}(t_dea)
                if exclude_outliers
                    f_dea_k = exclude_outliers_deactivation(i_act_nt, i_dea_nt, outlier_cutoff)
                    i_dea_nt = NamedTuple{f_dea_k}(i_dea_nt)
                    t_dea_nt = NamedTuple{f_dea_k}(t_dea_nt)
                end
                push!(i_all_nt, i_dea_nt)
                push!(t_all_nt, t_dea_nt)
            end

            if "Inactivation" in cell_prots
                i_ina_nt = NamedTuple(
                    zip(
                        ina_symbols,
                        Vector.(
                            eachrow(
                                h["acquisition"]["timeseries"]["Inactivation"]["repetitions"]["repetition1"]["data"],
                            )
                        ),
                    ),
                )
                t_ina = repeat(
                    [collect(LinRange(0, 1750, length(first(i_ina_nt))))],
                    length(i_ina_nt),
                )
                t_ina_nt = NamedTuple{keys(i_ina_nt)}(t_ina)
                if exclude_outliers
                    f_ina_k = exclude_outliers_inactivation(i_act_nt, i_ina_nt, outlier_cutoff)
                    i_ina_nt = NamedTuple{f_ina_k}(i_ina_nt)
                    t_ina_nt = NamedTuple{f_ina_k}(t_ina_nt)
                end
                push!(i_all_nt, i_ina_nt)
                push!(t_all_nt, t_ina_nt)
            end


            rec_50 = nothing
            if "Recovery" in cell_prots
                t_rec = []
                syms_k = Vector{Symbol}()
                vecs_k = []
                rep_i_keys = [
                    i for i in keys(
                        h["acquisition"]["timeseries"]["Recovery"]["repetitions"]["repetition1"]["data"],
                    )
                ]

                i_rec = map(rep_i_keys) do data_key
                    k_mul = parse(Int, data_key[5:end]) - 1
                    sym_k = Symbol("rec_" * string((k_mul * 150 + 50)))
                    vec_k =
                        h["acquisition"]["timeseries"]["Recovery"]["repetitions"]["repetition1"]["data"][data_key]["data"][:]

                    if sym_k == :rec_50
                        rec_50 = vec_k
                    end

                    push!(syms_k, sym_k)
                    push!(vecs_k, vec_k)
                    if length(
                        h["acquisition"]["timeseries"]["Recovery"]["repetitions"]["repetition1"]["data"]["data1"]["data"][:],
                    ) == 19240
                        push!(
                            t_rec,
                            collect(
                                LinRange(
                                    0,
                                    100 + 1500 + 25 + 100 * k_mul + 200 + 100,
                                    length(vec_k),
                                ),
                            ),
                        )
                    elseif length(
                        h["acquisition"]["timeseries"]["Recovery"]["repetitions"]["repetition1"]["data"]["data1"]["data"][:],
                    ) == 19490
                        push!(
                            t_rec,
                            collect(
                                LinRange(
                                    0,
                                    100 + 1500 + 50 + 150 * k_mul + 200 + 100,
                                    length(vec_k),
                                ),
                            ),
                        )
                    end

                end
                i_rec_nt = NamedTuple(zip(syms_k, vecs_k))
                t_rec_nt = NamedTuple{keys(i_rec_nt)}(t_rec)
                if exclude_outliers
                    f_rec_k = exclude_outliers_recovery(i_act_nt, i_rec_nt, outlier_cutoff)
                    i_rec_nt = NamedTuple{f_rec_k}(i_rec_nt)
                    t_rec_nt = NamedTuple{f_rec_k}(t_rec_nt)
                end
                push!(i_all_nt, i_rec_nt)
                push!(t_all_nt, t_rec_nt)
            end

            i_nt = merge(i_all_nt...)
            t_nt = merge(t_all_nt...)

            c = CellRecordings(
                id,
                channel_float,
                parse(Int, temp[1:end-4]),
                i_nt,
                t_nt,
                rec_50,
            )
        end
    end
    return collect(skipmissing(recordings))
end


function load_process_split_multiple_folders(
    data_dir,
    nt_ctypes,
    rng_seed,
    denoiser,
    downsampler;
    stack=true,
    verbose=false,
    exclude_outliers=false,
    exclude_negatives=true,
    outlier_cutoff=0.05,
    training=0.6,
    validation=0.2,
    test=0.2,
    protocols=[
        :Activation,
        ##:Deactivation,
        ##:Inactivation,
        ##:Recovery,
    ],
    downsampler_bins=(
        Activation=20,
        Deactivation=21,
        Inactivation=22,
        Recovery=23,
    ),
)

    all_dat = map(nt_ctypes) do (dir, fl, sym)
        println("Loading in channel " * dir)
        load_process_split_folder(
            data_dir * dir,
            fl,
            rng_seed,
            denoiser,
            downsampler;
            stack=stack,
            exclude_cells=SciMLHHModels.all_channels_exclusion[sym],
            verbose=verbose,
            exclude_outliers=exclude_outliers,
            exclude_negatives=exclude_negatives,
            outlier_cutoff=outlier_cutoff,
            protocols=protocols,
            downsampler_bins=downsampler_bins,
            training=training,
            validation=validation,
            test=test,
        )
    end
    return all_dat
end


function load_process_split_folder(
    dir,
    channel_float,
    rng_seed,
    denoiser,
    downsampler;
    stack=true,
    exclude_cells=[],
    verbose=false,
    exclude_outliers=false,
    exclude_negatives=true,
    outlier_cutoff=0.05,
    training=0.6,
    validation=0.2,
    test=0.2,
    protocols=[
        :Activation,
        ##:Deactivation,
        ##:Recovery,
    ],
    downsampler_bins=(
        Activation=20,
        Deactivation=21,
        Inactivation=22,
        Recovery=23,
    ),
)

    hdf5_data, fnames = load_folder(dir)
    cell_recordings = hdf5_to_CellRecordings(
        hdf5_data,
        fnames,
        channel_float;
        exclude_cells=exclude_cells,
        verbose=verbose,
        exclude_outliers=exclude_outliers,
        outlier_cutoff=outlier_cutoff,
    )
    full_pop = CellRecordings_to_stacked_subjects(
        cell_recordings,
        protocols;
        stack=stack,
        filtering=naive_handmade_subsampling_filter,
        normalize_i=true,
        set_baseline_i=true,
        rescale_dea=true,
        rescale_ina=true,
        rescale_rec=true,
        denoiser=denoiser,
        downsampler=downsampler,
        downsampler_bins=downsampler_bins,
        exclude_negatives=exclude_negatives,
    )

    full_pop = shuffle(StableRNG(rng_seed), full_pop)

    all_15 = [i for i in full_pop if i.covariates.u.T == 15]
    all_25 = [i for i in full_pop if i.covariates.u.T == 25]
    all_35 = [i for i in full_pop if i.covariates.u.T == 35]

    ns_15 = Int.(floor.([training; validation; test] * length(all_15)))
    ns_25 = Int.(floor.([training; validation; test] * length(all_25)))
    ns_35 = Int.(floor.([training; validation; test] * length(all_35)))

    training = shuffle(
        StableRNG(rng_seed),
        [
            all_15[1:ns_15[1]]
            all_25[1:ns_25[1]]
            all_35[1:ns_35[1]]
        ],
    )
    validation = shuffle(
        StableRNG(rng_seed),
        [
            all_15[(ns_15[1]+1):sum(ns_15[1:2])]
            all_25[(ns_25[1]+1):sum(ns_25[1:2])]
            all_35[(ns_35[1]+1):sum(ns_35[1:2])]
        ],
    )
    test = shuffle(
        StableRNG(rng_seed),
        [
            all_15[(sum(ns_15[1:2])+1):end]
            all_25[(sum(ns_25[1:2])+1):end]
            all_35[(sum(ns_35[1:2])+1):end]
        ],
    )

    return (; training_data=training, validation_data=validation, test_data=test)
end


function CellRecordings_to_stacked_subjects(
    recordings::Vector{CellRecordings},
    protocols;
    stack=true,
    rng=StableRNG(2),
    filtering=nonfilter,
    dosages=dosage_regs,
    kwargs...,
)

    pop = Vector{Any}()

    map(recordings) do cell_i

        T = cell_i.temp
        cvec = cell_i.cell_type

        i_stacked = Vector{Union{Float64,Missing}}()
        t_stacked = Vector{Float64}()
        d_stacked = Vector{Any}()

        prot_keys = [k for k in keys(cell_i.i) if String(k)[1:3] in String.(protocols)]
        shuffle!(rng, prot_keys)

        if stack
            map(prot_keys) do p

                i, t = filtering(cell_i, p; kwargs...)

                if length(i_stacked) == 0
                    append!(i_stacked, i)
                    append!(t_stacked, t)
                    append!(d_stacked, dosages(0, p; cell=cell_i))
                else
                    append!(i_stacked, [i_stacked[end]; i])
                    append!(t_stacked, [t_stacked[end] .+ 9999; t .+ (t_stacked[end] + 10000)])
                    append!(d_stacked, dosages(t_stacked[end] - t[end], p; cell=cell_i))
                end
            end
            if length(d_stacked) != 0
                sub_i = Subject(;
                    id=cell_i.cell_id,
                    events=DosageRegimen([d_stacked...]),
                    covariates=(; T=T, ctype=cvec),
                    observations=(; I_obs=i_stacked),
                    time=t_stacked,
                )
                push!(pop, sub_i)
            end
        else
            map(prot_keys) do p

                i, t = filtering(cell_i, p; kwargs...)

                i = Vector{Union{Float64,Missing}}(i)
                t = Vector{Float64}(t)

                sub_i = Subject(;
                    id=cell_i.cell_id,
                    events=DosageRegimen(dosages(0, p; cell=cell_i)),
                    covariates=(; T=T, ctype=cvec, prot=p),
                    observations=(; I_obs=i),
                    time=t,
                )

                push!(pop, sub_i)
            end
        end


    end
    return [pop...]
end



function naive_handmade_subsampling_filter(
    cell,
    key;
    normalize_i=false,
    set_baseline_i=false,
    rescale_dea=false,
    rescale_ina=false,
    rescale_rec=false,
    exclude_negatives=false,
    denoiser=x -> x,
    downsampler=(t, s, n) -> (t, s, n),
    downsampler_bins=(
        Activation=20,
        Deactivation=21,
        Inactivation=22,
        Recovery=23,
    ),
)

    i = cell.i[key]
    t = cell.t[key]

    i_norm = cell.i.act_p80
    i_norm = i_norm .- mean(i_norm[1:385])
    i_norm[1000:5991] = denoiser(i_norm[1000:5991])
    act_norm = maximum(i_norm[1000:5991])

    if occursin("act", string(key))
        i_new, t_new = act_downsampler(
            i,
            t,
            set_baseline_i=set_baseline_i,
            normalize_i=normalize_i,
            act_norm=act_norm,
            denoiser=denoiser,
            downsampler=downsampler,
            downsampler_bins=downsampler_bins,
            exclude_negatives=exclude_negatives,
        )
        return i_new, t_new

    elseif occursin("dea", string(key))

        i_act = cell.i.act_p70
        if normalize_i
            i_act = i_act .- mean(i_act[1:385])
        end

        max_act = maximum(i_act[1000:5991])

        i_new, t_new = dea_downsampler(
            i,
            t,
            set_baseline_i=set_baseline_i,
            rescale=rescale_dea,
            max_act=max_act,
            normalize_i=normalize_i,
            act_norm=act_norm,
            denoiser=denoiser,
            downsampler=downsampler,
            downsampler_bins=downsampler_bins,
            exclude_negatives=exclude_negatives,
        )
        return i_new, t_new

    elseif occursin("ina", string(key))

        act_key = Symbol("act_" * split(string(key), "_")[2])
        i_act = cell.i[act_key]
        if normalize_i
            i_act = i_act .- mean(i_act[1:385])
        end
        max_act = maximum(i_act[1000:5991])

        i_new, t_new = ina_downsampler(
            i,
            t,
            set_baseline_i=set_baseline_i,
            rescale=rescale_ina,
            max_act=max_act,
            normalize_i=normalize_i,
            act_norm=act_norm,
            denoiser=denoiser,
            downsampler=downsampler,
            downsampler_bins=downsampler_bins,
            exclude_negatives=exclude_negatives,
        )
        return i_new, t_new

    elseif occursin("rec", string(key))

        i_act = cell.i.act_p50
        if normalize_i
            i_act = i_act .- mean(i_act[1:385])
        end
        max_act = maximum(i_act[1000:5991])
        i_new, t_new = rec_downsampler(
            i,
            t,
            set_baseline_i=set_baseline_i,
            rescale=rescale_rec,
            max_act=max_act,
            normalize_i=normalize_i,
            act_norm=act_norm,
            denoiser=denoiser,
            downsampler=downsampler,
            downsampler_bins=downsampler_bins,
            exclude_negatives=exclude_negatives,
        )
        return i_new, t_new
    end
end