inf_tau_no_g_model(nt) = @eval @model begin
    @param begin

        m1_τ ∈ MLPDomain(2 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, softplus, true); backend=:staticflux, reg=L1($nt.λ))
        m1_∞ ∈ MLPDomain(2 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        m2_τ ∈ MLPDomain(2 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, softplus, true); backend=:staticflux, reg=L1($nt.λ))
        m2_∞ ∈ MLPDomain(2 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        Ω ∈ PDiagDomain($nt.N_ref * 4)
        σ ∈ RealDomain(; lower=1e-10, init=4)
    end

    @covariates begin
        T
        ctype
    end

    @random begin
        η ~ MvNormal(Ω)
    end

    @pre begin

        n_T = (T - 15) / 10

        im1_τ = fix(m1_τ, η[1:$nt.N_ref], n_T)
        im1_∞ = fix(m1_∞, η[1*$nt.N_ref+1:2*$nt.N_ref], n_T)

        im2_τ = fix(m2_τ, η[2*$nt.N_ref+1:3*$nt.N_ref], n_T)
        im2_∞ = fix(m2_∞, η[3*$nt.N_ref+1:4*$nt.N_ref], n_T)

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m1 = im1_∞(-1)[1]
        m2 = im2_∞(-1)[1]
    end

    @vars begin
        Vn = V / 80
    end

    @dynamics begin
        V' = 0.0
        m1' = (im1_∞(Vn)[1] - m1) * im1_τ(Vn)[1]
        m2' = (im2_∞(Vn)[1] - m2) * im2_τ(Vn)[1]
    end

    @derived begin
        m_x := @. m1 * m2

        I := @. 1 / Ṽ * m_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end


inf_tau_no_g_model_with_augment_v2(nt) = @eval @model begin
    @param begin

        m1_τ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, softplus, true); backend=:staticflux, reg=L1($nt.λ))
        m1_∞ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        m2_τ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, softplus, true); backend=:staticflux, reg=L1($nt.λ))
        m2_∞ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        aug_net ∈ MLPDomain(22, $(repeat([nt.aug_N_hidden], nt.aug_N_layer)...), ($nt.N_ref * 4, identity, true); backend=:staticflux, reg=L1($nt.aug_λ))

        Ω ∈ PDiagDomain($nt.N_ref * 4)
        σ ∈ RealDomain(; lower=1e-10, init=4)
    end

    @covariates begin
        T
        ctype
    end

    @random begin
        η_temp ~ Normal(0, 1)
        η_unaug ~ MvNormal(Ω)
    end

    @pre begin
        η_aug = aug_net(ctype, (T + η_temp - 15) / 10.0)
        η = η_unaug + η_aug
        im1_τ = fix(m1_τ, η[1:$nt.N_ref])
        im1_∞ = fix(m1_∞, η[1*$nt.N_ref+1:2*$nt.N_ref])

        im2_τ = fix(m2_τ, η[2*$nt.N_ref+1:3*$nt.N_ref])
        im2_∞ = fix(m2_∞, η[3*$nt.N_ref+1:4*$nt.N_ref])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m1 = im1_∞(-1)[1]
        m2 = im2_∞(-1)[1]
    end

    @vars begin
        Vn = V / 80
    end

    @dynamics begin
        V' = 0.0
        m1' = (im1_∞(Vn)[1] - m1) * im1_τ(Vn)[1]
        m2' = (im2_∞(Vn)[1] - m2) * im2_τ(Vn)[1]
    end

    @derived begin
        m_x := @. m1 * m2

        I := @. 1 / Ṽ * m_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end



inf_tau_no_g_model_with_augment_v3(nt) = @eval @model begin
    @param begin

        m1_τ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, softplus, true); backend=:staticflux, reg=L1($nt.λ))
        m1_∞ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        m2_τ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, softplus, true); backend=:staticflux, reg=L1($nt.λ))
        m2_∞ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        aug_net ∈ MLPDomain(22, $(repeat([nt.aug_N_hidden], nt.aug_N_layer)...), ($nt.N_ref * 4, identity, true); backend=:staticflux, reg=L1($nt.aug_λ))

        Ω ∈ PDiagDomain($nt.N_ref * 4)
        σ ∈ RealDomain(; lower=1e-10, init=4)
    end

    @covariates begin
        T
        ctype
    end

    @random begin
        η_temp ~ Normal(0, 1)
        η_unaug ~ MvNormal(Ω)
    end

    @pre begin
        η_aug = aug_net(ctype, (T + η_temp - 15) / 10.0)
        η = η_unaug + η_aug
        im1_τ = first ∘ fix(m1_τ, η[1:$nt.N_ref])
        im1_∞ = first ∘ fix(m1_∞, η[1*$nt.N_ref+1:2*$nt.N_ref])

        im2_τ = first ∘ fix(m2_τ, η[2*$nt.N_ref+1:3*$nt.N_ref])
        im2_∞ = first ∘ fix(m2_∞, η[3*$nt.N_ref+1:4*$nt.N_ref])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m1 = im1_∞(-1)
        m2 = im2_∞(-1)
    end

    @vars begin
        Vn = V / 80
    end

    @dynamics begin
        V' = 0.0
        m1' = (im1_∞(Vn) - m1) / (im1_τ(Vn) + 1.0) ### difference is here
        m2' = (im2_∞(Vn) - m2) / (im2_τ(Vn) + 1.0) ### difference is here
    end

    @derived begin
        m_x := @. m1 * m2

        I := @. 1 / Ṽ * m_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end

inf_tau_no_g_model_with_augment_v4(nt) = @eval @model begin
    @param begin

        m1_τ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ)) ### difference is here
        m1_∞ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        m2_τ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ)) ### difference is here
        m2_∞ ∈ MLPDomain(1 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        aug_net ∈ MLPDomain(22, $(repeat([nt.aug_N_hidden], nt.aug_N_layer)...), ($nt.N_ref * 4, identity, true); backend=:staticflux, reg=L1($nt.aug_λ))

        Ω ∈ PDiagDomain($nt.N_ref * 4)
        σ ∈ RealDomain(; lower=1e-10, init=4)
    end

    @covariates begin
        T
        ctype
    end

    @random begin
        η_temp ~ Normal(0, 1)
        η_unaug ~ MvNormal(Ω)
    end

    @pre begin
        η_aug = aug_net(ctype, (T + η_temp - 15) / 10.0)
        η = η_unaug + η_aug
        im1_τ = first ∘ fix(m1_τ, η[1:$nt.N_ref])
        im1_∞ = first ∘ fix(m1_∞, η[1*$nt.N_ref+1:2*$nt.N_ref])

        im2_τ = first ∘ fix(m2_τ, η[2*$nt.N_ref+1:3*$nt.N_ref])
        im2_∞ = first ∘ fix(m2_∞, η[3*$nt.N_ref+1:4*$nt.N_ref])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m1 = im1_∞(-1)
        m2 = im2_∞(-1)
    end

    @vars begin
        Vn = V / 80
    end

    @dynamics begin
        V' = 0.0
        m1' = (im1_∞(Vn) - m1) * im1_τ(Vn)
        m2' = (im2_∞(Vn) - m2) * im2_τ(Vn)
    end

    @derived begin
        m_x := @. m1 * m2

        I := @. 1 / Ṽ * m_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end


inf_tau_no_g_model_with_augment_v5(nt) = @eval @model begin
    @param begin

        m1_τ ∈ MLPDomain(2 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, softplus, true); backend=:staticflux, reg=L1($nt.λ))
        m1_∞ ∈ MLPDomain(2 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        m2_τ ∈ MLPDomain(2 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_tau)...), (1, softplus, true); backend=:staticflux, reg=L1($nt.λ))
        m2_∞ ∈ MLPDomain(2 + $nt.N_ref, $(repeat([nt.N_hidden], nt.N_layer_inf)...), (1, sigmoid, true); backend=:staticflux, reg=L1($nt.λ))

        aug_net ∈ MLPDomain(21, $(repeat([nt.aug_N_hidden], nt.aug_N_layer)...), ($nt.N_ref * 4, identity, true); backend=:staticflux, reg=L1($nt.aug_λ))

        Ω ∈ PDiagDomain($nt.N_ref * 4)
        σ ∈ RealDomain(; lower=1e-10, init=4)
    end

    @covariates begin
        T
        ctype
    end

    @random begin
        η_temp ~ Normal(0, 1)
        η_unaug ~ MvNormal(Ω)
    end

    @pre begin
        η_aug = aug_net(ctype)
        η = η_unaug + η_aug
        norm_temp = (T + η_temp - 15) / 10.0

        im1_τ = fix(m1_τ, η[1:$nt.N_ref], norm_temp)
        im1_∞ = fix(m1_∞, η[1*$nt.N_ref+1:2*$nt.N_ref], norm_temp)

        im2_τ = fix(m2_τ, η[2*$nt.N_ref+1:3*$nt.N_ref], norm_temp)
        im2_∞ = fix(m2_∞, η[3*$nt.N_ref+1:4*$nt.N_ref], norm_temp)

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m1 = im1_∞(-1)[1]
        m2 = im2_∞(-1)[1]
    end

    @vars begin
        Vn = V / 80
    end

    @dynamics begin
        V' = 0.0
        m1' = (im1_∞(Vn)[1] - m1) * im1_τ(Vn)[1]
        m2' = (im2_∞(Vn)[1] - m2) * im2_τ(Vn)[1]
    end

    @derived begin
        m_x := @. m1 * m2

        I := @. 1 / Ṽ * m_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end