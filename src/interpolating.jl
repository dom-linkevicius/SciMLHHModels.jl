function save_interpolations(vrange, sims, savestring)

    df = DataFrame(; Voltage = vrange)

    map(sims) do s
        T_i = string(s.subject.covariates.u.T)
        id_i = s.subject.id

        df[!, id_i*"_"*T_i*"_a1"] = [i[1] for i in s.icoefs.iα₁[1].(vrange)]
        df[!, id_i*"_"*T_i*"_a2"] = [i[1] for i in s.icoefs.iα₂[1].(vrange)]
        df[!, id_i*"_"*T_i*"_b1"] = [i[1] for i in s.icoefs.iβ₁[1].(vrange)]
        df[!, id_i*"_"*T_i*"_b2"] = [i[1] for i in s.icoefs.iβ₂[1].(vrange)]
    end

    XLSX.writetable(savestring, df)

    return df
end