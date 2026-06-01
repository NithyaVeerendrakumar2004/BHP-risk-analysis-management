
gen DATE2 = date(DATE, "MDY")
format DATE2 %td
gen monthly = mofd(DATE2)
format monthly %tm
tsset monthly

tsreport

rename MININGINDUSTRYRETURN mining_ret
rename INTERESTRATE ir
rename EXCHANGERATE fx
rename COPPERCOMMODITYPRICE copper
rename IRONORE IOR

summarize mining_ret ir fx copper IOR

varsoc mining_ret ir fx copper IOR

dfuller mining_ret, lags(1) trend
dfuller ir, lags(1) trend
dfuller fx, lags(1) trend
dfuller copper, lags(1) trend
dfuller IOR, lags(1) trend

gen d_ir = D.ir
gen l_fx = log(fx)
gen d_fx = D.l_fx
gen l_copper = log(copper)
gen d_copper = D.l_copper
gen l_IOR = log(IOR)
gen d_IOR = D.l_IOR

dfuller d_ir, lags(1)
dfuller d_fx, lags(1)
dfuller d_copper, lags(1)
dfuller d_IOR, lags(1)

reg mining_ret d_ir d_fx d_copper d_IOR, robust

predict ehat, resid

tsline ehat
histogram ehat, normal
sktest ehat

newey mining_ret d_ir d_fx d_copper d_IOR, lag(1)

* Pre-2015
newey mining_ret d_ir d_fx d_copper d_IOR if monthly < tm(2015m1), lag(1)

* Post-2015
newey mining_ret d_ir d_fx d_copper d_IOR if monthly >= tm(2015m1), lag(1)
