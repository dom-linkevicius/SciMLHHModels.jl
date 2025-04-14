act_difs_nt = NamedTuple{(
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
)}(
    collect(-10:10:160),
)
function act_dosage_regs(t, key; difs = act_difs_nt, cell = nothing)

    s1 = DosageRegimen(-10.0, time = t + 40.0)
    s2 = DosageRegimen(10.0, time = t + 50.0)

    d = difs[key]

    if d !== 0

        e1 = DosageRegimen(d, time = t + 100.0)
        e2 = DosageRegimen(-d, time = t + 600.0)

        dosage = [s1, s2, e1, e2]

    else
        dosage = [s1, s2]
    end

    return dosage
end


dea_difs_nt = NamedTuple{(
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
)}(
    collect(-150:10:-40),
)
function dea_dosage_regs(t, key; difs = dea_difs_nt, cell = nothing)

    s1 = DosageRegimen(-10.0, time = t + 40.0)
    s2 = DosageRegimen(10.0, time = t + 50.0)

    d = difs[key]

    if d !== -150

        e1 = DosageRegimen(150, time = t + 100.0)
        e2 = DosageRegimen(d, time = t + 400.0)
        e3 = DosageRegimen(-(150 + d), time = t + 600.0)
        dosage = [s1, s2, e1, e2, e3]

    else
        e1 = DosageRegimen(150, time = t + 100.0)
        e2 = DosageRegimen(d, time = t + 400.0)
        dosage = [s1, s2, e1, e2]
    end

    return dosage
end


ina_difs_nt = NamedTuple{(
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
)}(
    collect(40:10:150),
)
function ina_dosage_regs(t, key; difs = ina_difs_nt, cell = nothing)

    s1 = DosageRegimen(-10.0, time = t + 40.0)
    s2 = DosageRegimen(10.0, time = t + 50.0)

    d = difs[key]

    if d !== 110

        e1 = DosageRegimen(d, time = t + 100.0)
        e2 = DosageRegimen(110 - d, time = t + 1600.0)
        e3 = DosageRegimen(-110, time = t + 1700.0)
        dosage = [s1, s2, e1, e2, e3]

    else
        e1 = DosageRegimen(110, time = t + 100.0)
        e2 = DosageRegimen(-110, time = t + 1700.0)
        dosage = [s1, s2, e1, e2]
    end

    return dosage
end


rec_times_nt1 = NamedTuple{(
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
)}(
    collect(50:150:2300),
)
rec_times_nt2 = NamedTuple{(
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
)}(
    collect(25:100:1525),
)
function rec_dosage_regs(
    t,
    key;
    times1 = rec_times_nt1,
    times2 = rec_times_nt2,
    cell = nothing,
)

    s1 = DosageRegimen(-10.0, time = t + 40.0)
    s2 = DosageRegimen(10.0, time = t + 50.0)

    rkey = [k for k in keys(cell.i) if string(k)[1:3] == "rec"][1]

    if length(cell.rec_50) == 19490
        pause_time = times1[key]
    elseif length(cell.rec_50) == 19240
        pause_time = times2[key]
    end

    e1 = DosageRegimen(130, time = t + 100.0)
    e2 = DosageRegimen(-130, time = t + 1600.0)
    e3 = DosageRegimen(130, time = t + 1600 + pause_time)
    e4 = DosageRegimen(-130, time = t + 1600 + pause_time + 200)
    dosage = [s1, s2, e1, e2, e3, e4]

    return dosage
end

function dosage_regs(t, key; cell = nothing)

    key_trunc = Symbol(String(key)[1:3])

    prots = (
        act = act_dosage_regs,
        dea = dea_dosage_regs,
        ina = ina_dosage_regs,
        rec = rec_dosage_regs,
    )

    return prots[key_trunc](t, key; cell = cell)
end