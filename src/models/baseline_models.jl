kv11_bl_model = @model begin ### From Rajnish et al. paper
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, init=1) ### assumptions that should be reasonable
        Ω ∈ RealDomain(; lower=1e-10, init=2) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ Normal(0, Ω)
    end

    @pre begin
        temp = T + η

        h_∞Q10 = 0.032 * temp - 0.365
        h_τQ10 = 2.7^((temp - 25.0) / 10.0)

        vBreak = -46.7
        amp1 = 52.7
        amp2 = 15.98

        vh1 = -49.87
        vh2 = -41.64

        slope1 = 5.0
        slope2 = 24.99

        offset = 0.9

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        h = 0.0
    end

    @vars begin
        h_∞ = (1 - h_∞Q10) + h_∞Q10 / (1 + exp((V + 31.0) / 5.256))
        h_τ = (86.86 + 408.78 / (1 + exp((V + 13.6) / 7.46))) / h_τQ10

        m_∞ = 1 / (1 + exp((V + 14.16) / -10.15))
        m_τQ10 = (7.54 * exp(-V / 379.7) * exp(-temp / 35.66))^((temp - 25.0) / 10.0)

        sigswitch = 1.0 / (1 + exp((V - vBreak) / 3.0))

        sig1 = sigswitch * amp1 / (1 + exp((V - vh1) / -slope1))
        sig2 = (1 - sigswitch) * offset + (amp2 - offset) / (1 + exp((V - vh2) / slope2))

        mTauFunc = sig1 + sig2

        m_τ = mTauFunc / m_τQ10
    end

    @dynamics begin
        V' = 0.0
        m' = (m_∞ - m) / m_τ
        h' = (h_∞ - h) / h_τ
    end

    @derived begin
        mm := @. max(m, 1e-5)
        hh := @. max(h, 1e-5)
        o_x := @. mm * hh

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end
kv11_bl_ref_model = @model begin
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, init=1) ### assumptions that should be reasonable
        Ω ∈ PDiagDomain(21) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ MvNormal(2 * Ω)
    end

    @pre begin
        temp = T + η[1]

        h_∞Q10 = 0.032 * temp - 0.365
        h_τQ10 = 2.7^((temp - 25.0) / 10.0)

        vBreak = -46.7 * exp(η[2])
        amp1 = 52.7 * exp(η[3])
        amp2 = 15.98 * exp(η[4])

        vh1 = -49.87 * exp(η[5])
        vh2 = -41.64 * exp(η[6])

        slope1 = 5.0 * exp(η[7])
        slope2 = 24.99 * exp(η[8])

        offset = 0.90 * exp(η[9])

        h_∞_p1 = -31.0 * exp(η[10])
        h_∞_p2 = 5.256 * exp(η[11])

        h_τ_p1 = 86.86 * exp(η[12])
        h_τ_p2 = 408.78 * exp(η[13])
        h_τ_p3 = -13.6 * exp(η[14])
        h_τ_p4 = 7.46 * exp(η[15])

        m_∞_p1 = -14.16 * exp(η[16])
        m_∞_p2 = -10.15 * exp(η[17])

        m_τ_p1 = 7.54 * exp(η[18])
        m_τ_p2 = 379.7 * exp(η[19])
        m_τ_p3 = 35.66 * exp(η[20])

        sigswitch_p1 = 3.0 * exp(η[21])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        h = 0.0
    end

    @vars begin
        h_∞ = (1 - h_∞Q10) + h_∞Q10 / (1 + exp((V - h_∞_p1) / h_∞_p2))
        h_τ = (h_τ_p1 + h_τ_p2 / (1 + exp((V - h_τ_p3) / h_τ_p4))) / h_τQ10

        m_∞ = 1 / (1 + exp((V - m_∞_p1) / m_∞_p2))
        m_τQ10 =
            (m_τ_p1 * exp(-V / m_τ_p2) * exp(-temp / m_τ_p3))^((temp - 25.0) / 10.0)

        sigswitch = 1.0 / (1 + exp((V - vBreak) / sigswitch_p1))

        sig1 = sigswitch * amp1 / (1 + exp((V - vh1) / -slope1))
        sig2 =
            (1 - sigswitch) * offset + (amp2 - offset) / (1 + exp((V - vh2) / slope2))

        mTauFunc = sig1 + sig2

        m_τ = mTauFunc / m_τQ10
    end

    @dynamics begin
        V' = 0.0
        m' = (m_∞ - m) / m_τ
        h' = (h_∞ - h) / h_τ
    end

    @derived begin
        mm := @. max(m, 1e-5)
        hh := @. max(h, 1e-5)
        o_x := @. mm * hh

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end



kv12_bl_model = @model begin ### From Shen et al. (2003) 10.1152/jn.00414.2003 
    ### but their description in the paper is not full/unclear so looked up more
    ### models from the same lab so model ref is https://modeldb.science/97860
    @options begin
        checklinear = false
    end
    @param begin
        tvp ∈ RealDomain(lower=0.0, upper=1.0, init=0.004)
        Ω ∈ RealDomain(; lower=1e-10, init=2) ### assumptions that should be reasonable
        σ ∈ RealDomain(; lower=1e-10, upper=1)
    end

    @covariates begin
        T
    end

    @random begin
        η ~ Normal(0, Ω)
    end

    @pre begin
        temp = T + η
        q10 = 3.0^((temp - 22.0) / 10.0)

        vhm = -27
        vhh = -33.477
        vcm = -16
        vch = 21.5
        Cth = 548.67
        vhth = -0.956
        ath = 29.013
        bth = 100
        th0 = 779
        tm0 = 3.4
        Ctm = 89.2
        vhtm = -34.3
        vctm = 30.1
        p = tvp

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        h = 0.0
    end

    @vars begin
        m_∞ = 1 / (1 + exp((V - vhm) / vcm))
        m_τ = (1 / q10) * (tm0 + Ctm * exp(-((V - vhtm) / vctm)^2))

        h_∞ = (1 - p) / (1 + exp((V - vhh) / vch)) + p
        h_τ = (1 / q10) * ((Cth / (exp((V - vhth) / ath) + exp(-(V - vhth) / bth))) + th0)
    end

    @dynamics begin
        V' = 0.0
        m' = (m_∞ - m) / m_τ
        h' = (h_∞ - h) / h_τ
    end

    @derived begin
        mm := @. max(m, 1e-5)
        hh := @. max(h, 1e-5)

        o_x := @. mm^2 * hh

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end
kv12_bl_ref_model = @model begin ### From Shen et al. (2003) 10.1152/jn.00414.2003 
    ### but their description in the paper is not full/unclear so looked up more
    ### models from the same lab so model ref is https://modeldb.science/97860
    @options begin
        checklinear = false
    end

    @param begin
        tvp ∈ RealDomain(lower=0.0, upper=1.0, init=0.004)
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ PDiagDomain(15) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ MvNormal(2Ω)
    end

    @pre begin

        q10 = 3.0^((T + η[1] - 22.0) / 10.0)

        vhm = -27 * exp(η[2])
        vhh = -33.477 * exp(η[3])
        vcm = -16 * exp(η[4])
        vch = 21.5 * exp(η[5])
        Cth = 548.67 * exp(η[6])
        vhth = -0.956 * exp(η[7])
        ath = 29.013 * exp(η[8])
        bth = 100 * exp(η[9])
        th0 = 779 * exp(η[10])
        tm0 = 3.4 * exp(η[11])
        Ctm = 89.2 * exp(η[12])
        vhtm = -34.3 * exp(η[13])
        vctm = 30.1 * exp(η[14])
        p = tvp * exp(η[15])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        h = 0.0
    end

    @vars begin
        m_∞ = 1 / (1 + exp((V - vhm) / vcm))
        m_τ = (1 / q10) * (tm0 + Ctm * exp(-((V - vhtm) / vctm)^2))

        h_∞ = (1 - p) / (1 + exp((V - vhh) / vch)) + p
        h_τ = (1 / q10) * ((Cth / (exp((V - vhth) / ath) + exp(-(V - vhth) / bth))) + th0)
    end

    @dynamics begin
        V' = 0.0
        m' = (m_∞ - m) / m_τ
        h' = (h_∞ - h) / h_τ
    end

    @derived begin
        mm := @. max(m, 1e-5)
        hh := @. max(h, 1e-5)

        o_x := @. mm^2 * hh

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end



kv15_bl_model = @model begin ### From Solinas et al. (2015) they say it's tuned to Feng et al. (1998)
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ RealDomain(; lower=1e-10, init=2) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ Normal(0, Ω)
    end

    @pre begin
        temp = T + η

        q10 = 2.2^((temp - 37.0) / 10.0)
        Tauact = 1
        Tauinactf = 1
        Tauinacts = 1

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        n = 0.0
        u = 0.0
    end

    @vars begin
        a_m = q10 * 0.65 / (exp(-(V + 10) / 8.5) + exp(-(V - 30) / 59))
        b_m = q10 * 0.65 / (2.5 + exp((V + 82) / 17))
        c_m = 1 / (1 + exp(-(V + 30.3) / 9.6))
        m_τ = 1 / (a_m + b_m) / 3 * Tauact
        m_∞ = c_m

        a_n = 0.001 * q10 / (2.4 + 10.9 * exp(-(V + 90) / 78))
        b_n = q10 * 0.001 * exp((V - 168) / 16)
        c_n = 0.25 + 1 / (1.35 + exp((V + 7) / 14))
        n_τ = 1 / (a_n + b_n) / 3 * Tauinactf
        n_∞ = c_n

        c_u = 0.1 + 1 / (1.1 + exp((V + 7) / 14))
        u_τ = 6800 * Tauinacts
        u_∞ = c_u
    end

    @dynamics begin
        V' = 0.0
        m' = (m_∞ - m) / m_τ
        n' = (n_∞ - n) / n_τ
        u' = (u_∞ - u) / u_τ
    end

    @derived begin
        mm := @. max(m, 1e-5)
        nn := @. max(n, 1e-5)
        uu := @. max(u, 1e-5)

        o_x := @. mm^3 * nn * uu

        I := @. 1 / Ṽ * (0.1 + 1 / (1 + exp(-(V - 15) / 13))) * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end
kv15_bl_ref_model = @model begin ### From Solinas et al. (2015) they say it's tuned to Feng et al. (1998)
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ PDiagDomain(31)
    end

    @covariates begin
        T
    end

    @random begin
        η ~ MvNormal(Ω)
    end

    @pre begin
        temp = T + η[1]

        q10 = 2.2^((temp - 37.0) / 10.0)
        Tauact = 1 * exp(η[2])
        Tauinactf = 1 * exp(η[3])
        Tauinacts = 1 * exp(η[4])

        a_m_p1 = 0.65 * exp(η[5])
        a_m_p2 = 10 * exp(η[6])
        a_m_p3 = 8.5 * exp(η[7])
        a_m_p4 = 30 * exp(η[8])
        a_m_p5 = 59 * exp(η[9])

        b_m_p1 = 0.65 * exp(η[10])
        b_m_p2 = 2.5 * exp(η[11])
        b_m_p3 = 82 * exp(η[12])
        b_m_p4 = 17 * exp(η[13])

        c_m_p1 = 30.3 * exp(η[14])
        c_m_p2 = 9.6 * exp(η[15])

        a_n_p1 = 0.001 * exp(η[16])
        a_n_p2 = 2.4 * exp(η[17])
        a_n_p3 = 10.9 * exp(η[18])
        a_n_p4 = 90 * exp(η[19])
        a_n_p5 = 78 * exp(η[20])

        b_n_p1 = 0.001 * exp(η[21])
        b_n_p2 = 168 * exp(η[22])
        b_n_p3 = 16 * exp(η[23])

        c_n_p1 = 0.25 * exp(η[24])
        c_n_p2 = 1.35 * exp(η[25])
        c_n_p3 = 7 * exp(η[26])
        c_n_p4 = 14 * exp(η[27])

        c_u_p1 = 0.1 * exp(η[28])
        c_u_p2 = 1.1 * exp(η[29])
        c_u_p3 = 7 * exp(η[30])
        c_u_p4 = 14 * exp(η[31])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        n = 0.0
        u = 0.0
    end

    @vars begin
        a_m = q10 * a_m_p1 / (exp(-(V + a_m_p2) / a_m_p3) + exp(-(V - a_m_p4) / a_m_p5))
        b_m = q10 * b_m_p1 / (b_m_p2 + exp((V + b_m_p3) / b_m_p4))
        c_m = 1 / (1 + exp(-(V + c_m_p1) / c_m_p2))
        m_τ = 1 / (a_m + b_m) / 3 * Tauact
        m_∞ = c_m

        a_n = a_n_p1 * q10 / (a_n_p2 + a_n_p3 * exp(-(V + a_n_p4) / a_n_p5))
        b_n = q10 * b_n_p1 * exp((V - b_n_p2) / b_n_p3)
        c_n = c_n_p1 + 1 / (c_n_p2 + exp((V + c_n_p3) / c_n_p4))
        n_τ = 1 / (a_n + b_n) / 3 * Tauinactf
        n_∞ = c_n

        c_u = c_u_p1 + 1 / (c_u_p2 + exp((V + c_u_p3) / c_u_p4))
        u_τ = 6800 * Tauinacts
        u_∞ = c_u
    end

    @dynamics begin
        V' = 0.0
        m' = (m_∞ - m) / m_τ
        n' = (n_∞ - n) / n_τ
        u' = (u_∞ - u) / u_τ
    end

    @derived begin
        mm := @. max(m, 1e-5)
        nn := @. max(n, 1e-5)
        uu := @. max(u, 1e-5)

        o_x := @. mm^3 * nn * uu

        I := @. 1 / Ṽ * (0.1 + 1 / (1 + exp(-(V - 15) / 13))) * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end



kv31_bl_model = @model begin ### from Wang et al. https://doi.org/10.1111/j.1469-7793.1998.183bo.x 
    ### they have two models, high threshold and low threshold, this is HT model
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ RealDomain(; lower=1e-10, init=2) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ Normal(Ω)
    end

    @pre begin
        q10 = 3.0^((T + η - 22.0) / 10.0)

        gamma = 0.1

        kan = 0.2719
        ean = 0.04
        kbn = 0.1974
        ebn = 0

        kap = 0.00713
        eap = -0.1942
        kbp = 0.0935
        ebp = 0.0058

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        n = 0.0
        p = 0.0
    end

    @vars begin
        an = kan * exp(ean * V) * q10
        bn = kbn * exp(ebn * V) * q10

        ap = kap * exp(eap * V) * q10
        bp = kbp * exp(ebp * V) * q10

        ninf = an / (an + bn)
        ntau = 1 / (an + bn)
        pinf = ap / (ap + bp)
        ptau = 1 / (ap + bp)
    end

    @dynamics begin
        V' = 0.0
        n' = (ninf - n) / ntau
        p' = (pinf - p) / ptau
    end

    @derived begin
        o_x := @. n^3 * (1 - gamma + gamma * p)

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end
kv31_bl_ref_model = @model begin ### from Wang et al. https://doi.org/10.1111/j.1469-7793.1998.183bo.x 
    ### they have two models, high threshold and low threshold, this is HT model
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ PDiagDomain(9) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ MvNormal(Ω)
    end

    @pre begin
        q10 = 3.0^((T + η[1] - 22.0) / 10.0)

        gamma = 0.1 * exp(η[2])

        kan = 0.2719 * exp(η[3])
        ean = 0.04 * exp(η[4])
        kbn = 0.1974 * exp(η[5])
        ebn = 0

        kap = 0.00713 * exp(η[6])
        eap = -0.1942 * exp(η[7])
        kbp = 0.0935 * exp(η[8])
        ebp = 0.0058 * exp(η[9])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        n = 0.0
        p = 0.0
    end

    @vars begin
        an = kan * exp(ean * V) * q10
        bn = kbn * exp(ebn * V) * q10

        ap = kap * exp(eap * V) * q10
        bp = kbp * exp(ebp * V) * q10

        ninf = an / (an + bn)
        ntau = 1 / (an + bn)
        pinf = ap / (ap + bp)
        ptau = 1 / (ap + bp)
    end

    @dynamics begin
        V' = 0.0
        n' = (ninf - n) / ntau
        p' = (pinf - p) / ptau
    end

    @derived begin
        o_x := @. n^3 * (1 - gamma + gamma * p)

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end



kv33_bl_model = @model begin ### kv3.3 model from https://modeldb.science/231818?tab=1
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ RealDomain(; lower=1e-10, init=2) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ Normal(Ω)
    end

    @pre begin
        q10 = 3.0^((T + η - 22.0) / 10.0)

        Rinact = 0.1

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        h = 0.0
    end

    @vars begin
        am = 7.344 / (1 + exp(-0.0807 * (V - 61.6)))
        bm = 0.611 / (1 + exp(0.08625 * (V + 33)))
        mTau = 1 / (am + bm)
        mInf = am * mTau


        hInf = Rinact + (1 - Rinact) / (1 + exp(((V - (-29.7)) / (25))))

        ah = 0.0066 / (1 + exp(((V - (10)) / (-6))))
        bh = 0.01 / (1 + exp(((V - (-20)) / (8))))
        hTau = 1 / (ah + bh)
    end

    @dynamics begin
        V' = 0.0
        m' = (mInf - m) / mTau
        h' = (hInf - h) / hTau
    end

    @derived begin
        o_x := @. m^4 * h

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end
kv33_bl_ref_model = @model begin ### kv3.3 model from https://modeldb.science/231818?tab=1
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ PDiagDomain(16) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ MvNormal(Ω)
    end

    @pre begin
        q10 = 3.0^((T + η[1] - 22.0) / 10.0)

        Rinact = 0.1 * exp(η[2])

        p1 = 7.344 * exp(η[3])
        p2 = -0.0807 * exp(η[4])
        p3 = -61.6 + η[5]
        p4 = 0.611 * exp(η[6])
        p5 = 0.08625 * exp(η[7])
        p6 = 33.0 * exp(η[8])
        p7 = 29.7 + η[9]
        p8 = 25.0 * exp(η[10])
        p9 = 0.0066 * exp(η[11])
        p10 = 10.0 * exp(η[12])
        p11 = -6.0 * exp(η[13])
        p12 = 0.01 * exp(η[14])
        p13 = -20.0 * exp(η[15])
        p14 = 8.0 * exp(η[16])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        h = 0.0
    end

    @vars begin
        am = p1 / (1 + exp(p2 * (V + p3)))
        bm = p4 / (1 + exp(p5 * (V + p6)))
        mTau = 1 / (am + bm) * 1 / q10
        mInf = am * mTau


        hInf = Rinact + (1 - Rinact) / (1 + exp(((V + p7) / p8)))

        ah = p9 / (1 + exp(((V - p10) / p11)))
        bh = p12 / (1 + exp(((V - p13) / p14)))
        hTau = 1 / (ah + bh) * 1 / q10
    end

    @dynamics begin
        V' = 0.0
        m' = (mInf - m) / mTau
        h' = (hInf - h) / hTau
    end

    @derived begin
        o_x := @. m^4 * h

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end



kv34_bl_model = @model begin ### kv3.4 model from https://modeldb.science/231818?tab=1
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ RealDomain(; lower=1e-10, init=2) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ Normal(Ω)
    end

    @pre begin
        q10 = 3.0^((T + η - 22.0) / 10.0)

        vshift = 0.0
        vshifttau1 = 0.0
        vshifttau2 = 0.0
        Rinact = 0.1
        kmg = 16.0
        scale_a = 4.0
        ksl = 0.5
        ak = -9.7
        ad = 14.0
        p1 = 1 / 16
        p2 = 0.1
        p3 = -38.0
        p4 = 1 / 16
        p5 = -0.1
        p6 = 45.0
        p7 = -29.7
        p8 = 12.2
        p9 = 250.0
        p10 = -10.0
        p11 = 17.0
        p12 = 8.0

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        h = 0.0
    end

    @vars begin
        mInf = 1 / (1 + exp(((V - (ad + vshift)) / (ak))))

        am = scale_a * p1 * exp(p2 * ksl * (V + p3))
        bm = scale_a * p4 * exp(p5 * ksl * (V + p6))
        mTau = 1 / (am + bm) * 1 / q10

        hInf = Rinact + (1 - Rinact) / (1 + exp(((V - p7) / p8)))
        hTau = (p9 / (1 + exp(((V - p10) / p11))) + p12) * 1 / q10
    end

    @dynamics begin
        V' = 0.0
        m' = (mInf - m) / mTau
        h' = (hInf - h) / hTau
    end

    @derived begin
        o_x := @. m * h

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end
kv34_bl_ref_model = @model begin ### kv3.4 model from https://modeldb.science/231818?tab=1
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ PDiagDomain(19) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ MvNormal(Ω)
    end

    @pre begin
        q10 = 3.0^((T + η[1] - 22.0) / 10.0)

        Rinact = 0.1 * exp(η[2])
        kmg = 16.0 * exp(η[3])
        scale_a = 4.0 * exp(η[4])
        ksl = 0.5 * exp(η[5])
        ak = -9.7 * exp(η[6])
        ad = 14.0 * exp(η[7])
        p1 = 1 / 16 * exp(η[8])
        p2 = 0.1 * exp(η[9])
        p3 = -38.0 * exp(η[10])
        p4 = 1 / 16 * exp(η[11])
        p5 = -0.1 * exp(η[12])
        p6 = 45.0 * exp(η[13])
        p7 = -29.7 * exp(η[14])
        p8 = 12.2 * exp(η[15])
        p9 = 250.0 * exp(η[16])
        p10 = -10.0 * exp(η[17])
        p11 = 17.0 * exp(η[18])
        p12 = 8.0 * exp(η[19])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        m = 0.0
        h = 0.0
    end

    @vars begin
        mInf = 1 / (1 + exp(((V - ad) / ak)))

        am = scale_a * p1 * exp(p2 * ksl * (V + p3))
        bm = scale_a * p4 * exp(p5 * ksl * (V + p6))
        mTau = 1 / (am + bm) * 1 / q10

        hInf = Rinact + (1 - Rinact) / (1 + exp(((V - p7) / p8)))
        hTau = (p9 / (1 + exp(((V - p10) / p11))) + p12) * 1 / q10
    end

    @dynamics begin
        V' = 0.0
        m' = (mInf - m) / mTau
        h' = (hInf - h) / hTau
    end

    @derived begin
        o_x := @. m * h

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end



kv43_bl_model = @model begin ### kv4.3 model from https://modeldb.science/231818?tab=1
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ RealDomain(; lower=1e-10, init=2) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ Normal(Ω)
    end

    @pre begin
        q10 = 3.0^((T + η - 22.0) / 10.0)

        can = 0.15743
        cvan = 57
        ckan = -32.19976
        cbn = 0.15743
        cvbn = 57
        ckbn = 37.51346

        cah = 0.01342
        cvah = 60
        ckah = -7.86476
        cbh = 0.04477
        cvbh = 54
        ckbh = 11.3615

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        n = 0.0
        h = 0.0
    end

    @vars begin
        alphan = can * exp(-(V + cvan) / ckan)
        betan = cbn * exp(-(V + cvbn) / ckbn)
        ninf = alphan / (alphan + betan)
        taun = 1 / (q10 * (alphan + betan))
        alphah = cah / (1 + exp(-(V + cvah) / ckah))
        betah = cbh / (1 + exp(-(V + cvbh) / ckbh))
        hinf = alphah / (alphah + betah)
        tauh = 1 / (q10 * (alphah + betah))
    end

    @dynamics begin
        V' = 0.0
        n' = (ninf - n) / taun
        h' = (hinf - h) / tauh
    end

    @derived begin
        o_x := @. n^4 * h

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end
kv43_bl_ref_model = @model begin ### kv4.3 model from https://modeldb.science/231818?tab=1
    @options begin
        checklinear = false
    end
    @param begin
        σ ∈ RealDomain(; lower=1e-10, upper=1)
        Ω ∈ PDiagDomain(13) ### assumptions that should be reasonable
    end

    @covariates begin
        T
    end

    @random begin
        η ~ MvNormal(Ω)
    end

    @pre begin
        q10 = 3.0^((T + η[1] - 22.0) / 10.0)

        can = 0.15743 * exp(η[2])
        cvan = 57 * exp(η[3])
        ckan = -32.19976 * exp(η[4])
        cbn = 0.15743 * exp(η[5])
        cvbn = 57 * exp(η[6])
        ckbn = 37.51346 * exp(η[7])

        cah = 0.01342 * exp(η[8])
        cvah = 60 * exp(η[9])
        ckah = -7.86476 * exp(η[10])
        cbh = 0.04477 * exp(η[11])
        cvbh = 54 * exp(η[12])
        ckbh = 11.3615 * exp(η[13])

        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4 / 151) * 1e3
        Ṽ = 80 - E_ion
    end

    @init begin
        V = -80.0
        n = 0.0
        h = 0.0
    end

    @vars begin
        alphan = can * exp(-(V + cvan) / ckan)
        betan = cbn * exp(-(V + cvbn) / ckbn)
        ninf = alphan / (alphan + betan)
        taun = 1 / (q10 * (alphan + betan))
        alphah = cah / (1 + exp(-(V + cvah) / ckah))
        betah = cbh / (1 + exp(-(V + cvbh) / ckbh))
        hinf = alphah / (alphah + betah)
        tauh = 1 / (q10 * (alphah + betah))
    end

    @dynamics begin
        V' = 0.0
        n' = (ninf - n) / taun
        h' = (hinf - h) / tauh
    end

    @derived begin
        o_x := @. n^4 * h

        I := @. 1 / Ṽ * o_x * (V - E_ion)
        I_obs ~ @. Normal(I, σ)
    end
end

######### MODEL GRAVERYARD OF POOR PERFORMERS
######kv33_bl_model = @model begin ### From Solinas et al who say the model structure is from Akemann et al. 2009
######    ### and changed the parameters to be Kv3.3 based on Martina et al. 2007 
######    ### (who don't actually specify that in their experimental paper, only Kv3 family)
######    ### This is a really bad model for Kv3.3 from Rajnish et al.
######    @param begin
######        σ ∈ RealDomain(; lower = 1e-10, upper = 1)
######        Ω ∈ Constrained(Normal(0, 1), lower = 1e-10)
######    end
######
######    @covariates begin
######        T
######        E_rev
######    end
######
######    @random begin
######        η ~ Normal(0, Ω)
######    end
######
######    @pre begin
######        temp = T + η
######
######        qt = 2.7^((temp - 22) / 10)
######
######        ca = 0.22
######        cva = 16
######        cka = -26.5
######        cb = 0.22
######        cvb = 16
######        ckb = 26.5
######
######        E_ion = E_rev
######        Ṽ = 80 - E_ion
######    end
######
######    @init begin
######        V = -80.0
######        n = 0.0
######    end
######
######    @vars begin
######        alpha = qt * ca * exp(-(V + cva) / cka)
######        beta = qt * cb * exp(-(V + cvb) / ckb)
######    end
######
######    @dynamics begin
######        V' = 0.0
######        n' = alpha * (1 - n) - beta * n
######    end
######
######    @derived begin
######        nn := @. max(n, 1e-5)
######        o_x := @. nn^4
######
######        I := @. 1 / Ṽ * o_x * (V - E_ion)
######        I_obs ~ @. Normal(I, σ)
######    end
######end
######kv33_bl_ref_model = @model begin ### From Solinas et al who say the model structure is from Akemann et al. 2009
######    ### and changed the parameters to be Kv3.3 based on Martina et al. 2007 
######    ### (who don't actually specify that in their experimental paper, only Kv3 family)
######    ### This is a really bad model for Kv3.3 from Rajnish et al.
######    @param begin
######        σ ∈ RealDomain(; lower = 1e-10, upper = 1)
######        Ω ∈ Constrained(Normal(0, 1), lower = 1e-10)
######    end
######
######    @covariates begin
######        T
######        E_rev
######    end
######
######    @random begin
######        η1 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η2 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η3 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η4 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η5 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η6 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η7 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######    end
######
######    @pre begin
######        η = [
######            η1
######            η2
######            η3
######            η4
######            η5
######            η6
######            η7
######        ]
######
######        temp = T + η[1]
######
######        qt = 2.7^((temp - 22) / 10)
######
######        ca = 0.22 * exp(η[2])
######        cva = 16 * exp(η[3])
######        cka = -26.5 * exp(η[4])
######        cb = 0.22 * exp(η[5])
######        cvb = 16 * exp(η[6])
######        ckb = 26.5 * exp(η[7])
######
######        E_ion = E_rev
######        Ṽ = 80 - E_ion
######    end
######
######    @init begin
######        V = -80.0
######        n = 0.0
######    end
######
######    @vars begin
######        alpha = qt * ca * exp(-(V + cva) / cka)
######        beta = qt * cb * exp(-(V + cvb) / ckb)
######    end
######
######    @dynamics begin
######        V' = 0.0
######        n' = alpha * (1 - n) - beta * n
######    end
######
######    @derived begin
######        nn := @. max(n, 1e-5)
######        o_x := @. nn^4
######
######        I := @. 1 / Ṽ * o_x * (V - E_ion)
######        I_obs ~ @. Normal(I, σ)
######    end
######end
######
######
######kv43_bl_model = @model begin ### From Solinas et al 
######    @param begin
######
######        tvAalpha_a ∈ RealDomain(; lower = 1e-3, init = 0.8147)
######        tvKalpha_a ∈ RealDomain(; upper = -1e-3, init = -23.32708)
######        tvV0alpha_a ∈ RealDomain(; upper = -1e-3, init = -9.17203)
######        tvAbeta_a ∈ RealDomain(; lower = 1e-3, init = 0.1655)
######        tvKbeta_a ∈ RealDomain(; lower = 1e-3, init = 19.47175)
######        tvV0beta_a ∈ RealDomain(; upper = -1e-3, init = -18.27914)
######
######        tvAalpha_b ∈ RealDomain(; lower = 1e-3, init = 0.0368)
######        tvKalpha_b ∈ RealDomain(; lower = 1e-3, init = 12.8433)
######        tvV0alpha_b ∈ RealDomain(; upper = -1e-3, init = -111.33209)
######        tvAbeta_b ∈ RealDomain(; lower = 1e-3, init = 0.0345)
######        tvKbeta_b ∈ RealDomain(; upper = -1e-3, init = -8.90123)
######        tvV0beta_b ∈ RealDomain(; upper = -1e-3, init = -49.9537)
######
######        tvV0_ainf ∈ RealDomain(; upper = -1e-3, init = -38.0)
######        tvK_ainf ∈ RealDomain(; upper = -1e-3, init = -17.0)
######
######        tvV0_binf ∈ RealDomain(; upper = -1e-3, init = -78.8)
######        tvK_binf ∈ RealDomain(; lower = 1e-3, init = 8.40)
######
######        σ ∈ RealDomain(; lower = 1e-10, upper = 1)
######        Ω ∈ Constrained(Normal(0, 1), lower = 1e-10)
######    end
######
######    @covariates begin
######        T
######        E_rev
######    end
######
######    @random begin
######        η ~ Normal(0, Ω)
######    end
######
######    @pre begin
######        temp = T + η
######
######        Q10 = 3^((temp - 25.5) / 10)
######
######        Aalpha_a = tvAalpha_a
######        Kalpha_a = tvKalpha_a
######        V0alpha_a = tvV0alpha_a
######        Abeta_a = tvAbeta_a
######        Kbeta_a = tvKbeta_a
######        V0beta_a = tvV0beta_a
######
######        Aalpha_b = tvAalpha_b
######        Kalpha_b = tvKalpha_b
######        V0alpha_b = tvV0alpha_b
######        Abeta_b = tvAbeta_b
######        Kbeta_b = tvKbeta_b
######        V0beta_b = tvV0beta_b
######
######        V0_ainf = tvV0_ainf
######        K_ainf = tvK_ainf
######
######        V0_binf = tvV0_binf
######        K_binf = tvK_binf
######
######        E_ion = E_rev
######        Ṽ = 80 - E_ion
######    end
######
######    @init begin
######        V = -80.0
######        a = 0.0
######        b = 0.0
######    end
######
######    @vars begin
######
######        a_sigm = 1 / (exp((V - V0alpha_a) / Kalpha_a) + 1)
######        a_a = Q10 * Aalpha_a * a_sigm
######        b_a = Q10 * Abeta_a / (exp((V - V0beta_a) / Kbeta_a))
######
######        a_∞ = 1 / (1 + exp((V - V0_ainf) / K_ainf))
######        a_τ = 1 / (a_a + b_a)
######
######
######        b_sigm1 = 1 / (exp((V - V0alpha_b) / Kalpha_b) + 1)
######        a_b = Q10 * Aalpha_b * b_sigm1
######        b_sigm2 = 1 / (exp((V - V0beta_b) / Kbeta_b) + 1)
######        b_b = Q10 * Abeta_b * b_sigm2
######
######        b_∞ = 1 / (1 + exp((V - V0_binf) / K_binf))
######        b_τ = 1 / (a_b + b_b)
######    end
######
######    @dynamics begin
######        V' = 0.0
######        a' = (a_∞ - a) / a_τ
######        b' = (b_∞ - b) / b_τ
######    end
######
######    @derived begin
######        aa := @. max(a, 1e-5)
######        bb := @. max(b, 1e-5)
######        o_x := @. aa^3 * bb
######
######        I := @. 1 / Ṽ * o_x * (V - E_ion)
######        I_obs ~ @. Normal(I, σ)
######    end
######end
######kv43_bl_ref_model = @model begin 
######    ### From Solinas et al 
######    ### I think this is also a really bad model for kv4.3 from Rajnish et al
######    @param begin
######        σ ∈ RealDomain(; lower = 1e-10, upper = 1)
######        Ω ∈ Constrained(Normal(0, 1), lower = 1e-10)
######    end
######
######    @covariates begin
######        T
######        E_rev
######    end
######
######    @random begin
######        η1 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η2 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η3 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η4 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η5 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η6 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η7 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η8 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η9 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η10 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η11 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η12 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η13 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η14 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η15 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η16 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η17 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######    end
######
######    @pre begin
######        η = [
######            η1
######            η2
######            η3
######            η4
######            η5
######            η6
######            η7
######            η8
######            η9
######            η10
######            η11
######            η12
######            η13
######            η14
######            η15
######            η16
######            η17
######        ]
######
######        temp = T + η[1]
######
######        Q10 = 3^((temp - 25.5) / 10)
######
######        Aalpha_a = 0.8147 * exp(η[2])
######        Kalpha_a = -23.32708 * exp(η[3])
######        V0alpha_a = -9.17203 * exp(η[4])
######        Abeta_a = 0.1655 * exp(η[5])
######        Kbeta_a = 19.47175 * exp(η[6])
######        V0beta_a = -18.27914 * exp(η[7])
######
######        Aalpha_b = 0.0368 * exp(η[8])
######        Kalpha_b = 12.8433 * exp(η[9])
######        V0alpha_b = -111.33209 * exp(η[10])
######        Abeta_b = 0.0345 * exp(η[11])
######        Kbeta_b = -8.90123 * exp(η[12])
######        V0beta_b = -49.9537 * exp(η[13])
######        V0_ainf = -38 * exp(η[14])
######        K_ainf = -17 * exp(η[15])
######
######        V0_binf = -78.8 * exp(η[16])
######        K_binf = 8.4 * exp(η[17])
######
######        E_ion = E_rev
######        Ṽ = 80 - E_ion
######    end
######
######    @init begin
######        V = -80.0
######        a = 0.0
######        b = 0.0
######    end
######
######    @vars begin
######
######        a_sigm = 1 / (exp((V - V0alpha_a) / Kalpha_a) + 1)
######        a_a = Q10 * Aalpha_a * a_sigm
######        b_a = Q10 * Abeta_a / (exp((V - V0beta_a) / Kbeta_a))
######
######        a_∞ = 1 / (1 + exp((V - V0_ainf) / K_ainf))
######        a_τ = 1 / (a_a + b_a)
######
######
######        b_sigm1 = 1 / (exp((V - V0alpha_b) / Kalpha_b) + 1)
######        a_b = Q10 * Aalpha_b * b_sigm1
######        b_sigm2 = 1 / (exp((V - V0beta_b) / Kbeta_b) + 1)
######        b_b = Q10 * Abeta_b * b_sigm2
######
######        b_∞ = 1 / (1 + exp((V - V0_binf) / K_binf))
######        b_τ = 1 / (a_b + b_b)
######    end
######
######    @dynamics begin
######        V' = 0.0
######        a' = (a_∞ - a) / a_τ
######        b' = (b_∞ - b) / b_τ
######    end
######
######    @derived begin
######        aa := @. max(a, 1e-5)
######        bb := @. max(b, 1e-5)
######        o_x := @. aa^3 * bb
######
######        I := @. 1 / Ṽ * o_x * (V - E_ion)
######        I_obs ~ @. Normal(I, σ)
######    end
######end
###
###
######kv14_bl_model = @model begin ### Greenstein et al https://doi.org/10.1161/01.RES.87.11.1026 
######    @param begin
######        σ ∈ RealDomain(; lower = 1e-10, upper = 1)
######    end
######
######    @covariates begin
######        T
######    end
######
######    @pre begin
######        q10 = 3.6^((T - 22.0) / 10.0)
######
######        a_a0 = 1.8931
######        a_a  = 0.006950
######        b_a0 = 0.01179
######        b_a  = 0.08527
######        a_i0 = 0.002963
######        a_i  = 0.0
######        b_i0 = 1.0571e-4
######        b_i  = 0.0
######
######        f1   =    0.2001
######        f2   =    0.3203
######        f3   =   13.509
######        f4   = 1151.765
######
######        b1   =    2.2300
######        b2   =   12.000
######        b3   =    5.370
######        b4   =    5.240
######
######        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4/151) * 1e3
######        Ṽ = 80 - E_ion
######    end
######
######    @init begin
######        V   = -80.0
######        C0  = 1.0
######        C1  = 0.0
######        C2  = 0.0
######        C3  = 0.0
######        C4  = 0.0  ## this is the actual open state, but naming C4 to make model writing easier
######        CI0 = 0.0
######        CI1 = 0.0
######        CI2 = 0.0
######        CI3 = 0.0
######        OI  = 0.0
######    end
######
######    @vars begin
######        aa = a_a0 * exp( a_a * V) * q10
######        ba = b_a0 * exp(-b_a * V) * q10
######    
######        ai = a_i0 * exp(-a_i * V) * q10
######        bi = b_i0 * exp( b_i * V) * q10
######    end
######
######    @dynamics begin
######        V'   = 0.0
######        C0'  =            -C0 * 4aa -C0 *    bi            + C1 * 1ba + CI0 * ai
######        C1'  = -C1 * 1ba  -C1 * 3aa -C1 * f1*bi + C0 * 4aa + C2 * 2ba + CI1 * ai/b1
######        C2'  = -C2 * 2ba  -C2 * 2aa -C2 * f2*bi + C1 * 3aa + C3 * 3ba + CI2 * ai/b2
######        C3'  = -C3 * 3ba  -C3 * 1aa -C3 * f3*bi + C2 * 2aa + C4 * 4ba + CI3 * ai/b3
######        C4'  = -C4 * 4ba            -C4 * f4*bi + C3 * 1aa            + CI4 * ai/b4
######
######        CI0' = -CI0 * ai    -CI0 * b1*4aa                     + C0 *    bi                   + CI1 *     ba/f1
######        CI1' = -CI1 * ai/b1 -CI1 * b2*3aa/b1 -CI1 *    1ba/f1 + C1 * f1*bi + CI0 * b1*4aa    + CI2 * f1*2ba/f2
######        CI2' = -CI2 * ai/b2 -CI2 * b3*2aa/b2 -CI2 * f1*2ba/f2 + C2 * f2*bi + CI1 * b2*3aa/b1 + CI3 * f2*3ba/f3
######        CI3' = -CI3 * ai/b3 -CI3 * b4*1aa/b3 -CI3 * f2*3ba/f3 + C3 * f3*bi + CI2 * b3*2aa/b2 + CI4 * f3*4ba/f4
######        CI4' = -CI4 * ai/b4                  -CI4 * f3*4ba/f4 + C4 * f4*bi + CI3 * b4*1aa/b3                    
######    end
######
######    @derived begin
######        o_x := @. C4 + CI4
######
######        I := @. 1 / Ṽ * o_x * (V - E_ion)
######        I_obs ~ @. Normal(I, σ)
######    end
######end
###
###
######kv16_bl_model = @model begin  ### from DOI: 10.1113/jphysiol.2001.018333 
######    @param begin
######        σ ∈ RealDomain(; lower = 1e-10, upper = 1)
######    end
######
######    @covariates begin
######        T
######    end
######
######    @random begin
######        η ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######    end
######
######    @pre begin
######        temp = T + η
######        q10 = 3.0^((temp - 22.0) / 10.0)
######        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4/151) * 1e3
######        Ṽ = 80 - E_ion
######    end
######
######    @init begin
######        V = -80.0
######        d = 0.0
######    end
######
######    @vars begin
######        α   = 0.15 * (V + 2.0) / (1.0 - exp((V+2.0)/-7.0))
######        β   = 0.0475 * exp((V+40.0)/-47.5)
######        d_∞ = α / (α + β)
######        d_τ = 1 / (α + β) * 1/q10 + 10.0 * exp(-(0.07)^2 * (V + 47.0)^2) 
######    end
######
######    @dynamics begin
######        V' = 0.0
######        d' = (d_∞ - d) / d_τ
######    end
######
######    @derived begin
######        dd := @. d
######        o_x := @. dd
######        I := @. 1 / Ṽ * o_x * (V - E_ion)
######        I_obs ~ @. Normal(I, σ)
######    end
######end
######kv16_bl_ref_model = @model begin 
######    @param begin
######        σ ∈ RealDomain(; lower = 1e-10, upper = 1)
######    end
######
######    @covariates begin
######        T
######    end
######
######    @random begin
######        η1  ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η2  ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η3  ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η4  ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η5  ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η6  ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η7  ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η8  ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η9  ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η10 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######        η11 ~ truncated(Normal(0, 1), lower = -3, upper = 3)
######    end
######
######    @pre begin
######
######        η = [
######            η1
######            η2
######            η3
######            η4
######            η5
######            η6
######            η7
######            η8
######            η9
######            η10
######            η11
######        ]
######
######        temp = T + η[1]
######        q10 = 3.0^((temp - 22.0) / 10.0)
######
######        p1  =   0.15    * exp(η[2])
######        p2  =   2.0     * exp(η[3])
######        p3  =   2.0     * exp(η[4])
######        p4  =  -7.0     * exp(η[5])
######        p5  =   0.0475  * exp(η[6])
######        p6  =  40.0     * exp(η[7])
######        p7  = -47.5     * exp(η[8])
######        p8  =  10.0     * exp(η[9])
######        p9  =   0.07    * exp(η[10])
######        p10 =  47.0     * exp(η[11])
######
######
######        E_ion = 8.314 * (T + 273.15) / 9.649e4 * log(4/151) * 1e3
######        Ṽ = 80 - E_ion
######    end
######
######    @init begin
######        V = -80.0
######        d = 0.0
######    end
######
######    @vars begin
######        α   = p1 * (V + p2) / (1.0 - exp((V+p3)/p4))
######        β   = p5 * exp((V+p6)/p7)
######        d_∞ = α / (α + β)
######        d_τ = 1 / (α + β) * 1/q10 + p8 * exp(-(p9)^2 * (V + p10)^2) 
######    end
######
######    @dynamics begin
######        V' = 0.0
######        d' = (d_∞ - d) / d_τ
######    end
######
######    @derived begin
######        dd := @. d
######        o_x := @. dd
######        I := @. 1 / Ṽ * o_x * (V - E_ion)
######        I_obs ~ @. Normal(I, σ)
######    end
######end