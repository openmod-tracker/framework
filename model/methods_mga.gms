
$onVerbatim
$iftheni.method %method%==mga

$ifi not "%gams.optdir%"=="" $if not dexist %gams.optdir% $ifi "%system.fileSys%"=="msnt" execute "mkdir %gams.optdir%"
$ifi not "%gams.optdir%"=="" $if not dexist %gams.optdir% $ifi "%system.fileSys%"=="unix" execute "mkdir -p %gams.optdir%"

* ==== global options ====
$if not set solver        $set solver            cplex
$if not set optfile       $set optfile           1
$if not set crossover     $set crossover         0
$if not set threads       $set threads           8
$if not set accuracy      $set accuracy          1e-6
$if not set names         $set names             0
$if not set rerun         $set rerun             0
$if not set pathopt       $set pathopt           foresight
$if not set alternatives  $set alternatives      5
$if not set mgafactor     $set mgafactor        1.025


* ==== mga options ====
$if not set mgamethod     $set mgamethod         hypersphere
$setglobal scenidx mga,
$setglobal selscen mga_act,

set mga / mga0 * mga%alternatives% /;
set mga_act(mga);
set mga_comp(mga);

mga_act(mga)$(ord(mga) = 1) = yes;

if ((sum(nodesModelToCalc, 1)<40 and sum(timeModelToCalc, 1)<25),
   option limrow=100000, limcol=100000;
else
   option limrow=0, limcol=0, solprint=off;
);

$setenv GDXCOMPRESS 1

option LP = %solver%;
option reslim = 259200;
option optcr = 1e-2;
miso.optfile = %optfile%;


* ==== configure optionfiles ====

$iftheni.solver %solver%==cplex
file opt / "%gams.optdir%cplex.opt" /;
put opt;
$ife %debug%=0 $ife %names%=0 put "names no" /;
put "lpmethod 4" /;
put "rerun no" /;
$ife %crossover%=0 put "solutiontype 2" /;
put "threads %THREADS%" /;
put "barepcomp %ACCURACY%" /;
$if set cpumask put "cpumask %cpumask%" /;

file opt_mga / "%gams.optdir%cplex.o99" /;
put opt_mga;
$ife %debug%=0 $ife %names%=0 put "names no" /;
put "advind 0" /;
put "lpmethod 4" /;
put "startalg 4" /;
put "rerun no" /;
$ife %crossover%=0 put "solutiontype 2" /;
put "threads %THREADS%" /;
put "barepcomp 1e-3" /;
$if set cpumask put "cpumask %cpumask%" /;

putclose;

$elseifi.solver %solver%==gurobi
file opt / "%gams.optdir%gurobi.opt" /;
put opt;
$ife %debug%=0 $ife %names%=0 put "names no" /;
$ife %rerun%=1 put "rerun 1" /;
put "method 2" /;
put "mipgap 1e-3" /;
put "nonConvex 2" /;
put "threads %THREADS%" /;
put "barconvtol %ACCURACY%" /;
putclose;

file opt_mga / "%gams.optdir%gurobi.o99" /;
put opt_mga;
$ife %debug%=0 $ife %names%=0 put "names no" /;
$ife %rerun%=1 put "rerun 1" /;
put "method 2" /;
put "threads %THREADS%" /;
put "barconvtol 1e-3" /;
putclose;


$else.solver
$abort "No valid solver specified. Used solvers are CPLEX, Gurobi, XPRESS, or Convert"

$endif.solver


* ==== initial solution ====

* mapping from optimization frame to years
$eval numYearsToCalc card(yearsToCalc)
set optiframe / of1 * of%numYearsToCalc% /;
set optiframeToCalc(optiframe);

$iftheni.pathopt %pathopt%==foresight
set map_optiframe(optiframe,years) / of1 . #yearsToCalc /;
$elseifi.pathopt %pathopt%==myopic
set map_optiframe(optiframe,years) / #optiframe : #yearsToCalc /;
$elseifi.pathopt %pathopt%==target
set map_optiframe(optiframe,years);
map_optiframe(optiframe, years)$(ord(optiframe) = 1 and years.val = smax(years_a$yearsToCalc(years_a), years_a.val)) = yes;
$else.pathopt
$abort "No valid pathopt mode specified. Use either foresight, myopic or target"
$endif.pathopt
$offVerbatim

option optiframeToCalc < map_optiframe;


loop ( optiframeToCalc,
    yearsSel(years) = no;
    yearsSel(years)$map_optiframe(optiframeToCalc,years) = yes;
    yearsToFix(years)$(years.val < smin(years_a$yearsSel(years_a), years_a.val)) = yes;
    accYearsToFix(accYears)$(sum(years$(sameas(years,accYears) and years.val < smin(years_a$yearsSel(years_a), years_a.val)), 1) > 0) = yes;
    timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
    nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;
    
* Fix decision for years previously optimized in case of myopic or foresight 
    converter_unitsBuild.fx(nodesModelToCalc,yearsToFix,converter_techs,vintage) 
        = converter_unitsBuild.l(nodesModelToCalc,yearsToFix,converter_techs,vintage);
    converter_unitsDecom.fx(nodesModelToCalc,yearsToFix,converter_techs,vintage) 
        = converter_unitsDecom.l(nodesModelToCalc,yearsToFix,converter_techs,vintage);

    storage_unitsBuild.fx(nodesModelToCalc,yearsToFix,storage_techs,vintage)     
        = storage_unitsBuild.l(nodesModelToCalc,yearsToFix,storage_techs,vintage);
    storage_unitsDecom.fx(nodesModelToCalc,yearsToFix,storage_techs,vintage)     
        = storage_unitsDecom.l(nodesModelToCalc,yearsToFix,storage_techs,vintage);

    transport_linesBuild.fx(linksModelToCalc,yearsToFix,transport_techs,vintage) 
        = transport_linesBuild.l(linksModelToCalc,yearsToFix,transport_techs,vintage);
    transport_linesDecom.fx(linksModelToCalc,yearsToFix,transport_techs,vintage) 
        = transport_linesDecom.l(linksModelToCalc,yearsToFix,transport_techs,vintage);

    accounting_indicator.fx(accNodesModel,accYearsToFix,indicator)
        = accounting_indicator.l(accNodesModel,accYearsToFix,indicator);

* Optimize and log values
    miso.holdFixed = 1;

put_utility 'log' / 'Running base optimization ';

    if (opti_sense < 0,
    solve miso minimizing accounting_objective using lp;
    else
    solve miso maximizing accounting_objective using lp;
    );

    put_utility 'log' / 'Model status ' miso.modelstat:0:0;
    put_utility 'log' / 'Objectiv value ' accounting_objective.l:0:3;

);

$include %modeldir%/methods_postcalc_dec.gms
$include %modeldir%/methods_postcalc_def.gms
mga_comp(mga)$mga_act(mga) = yes;
mga_act(mga) = no;


* ==== modify the model and solve for alternatives ====
variable mga_objective;

positive variable mga_dist(mga,accNodesModel,accYears,indicator);
positive variable mga_dist_pos(mga,accNodesModel,accYears,indicator);
positive variable mga_dist_neg(mga,accNodesModel,accYears,indicator);

parameter mga_indicatorPoints(mga,accNodesModel,accYears,indicator);
mga_indicatorPoints(mga,accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
        and ord(mga) = 1)
    = accounting_indicator.l(accNodesModel,accYears,indicator);

equation Eq_mga_limitObjective(accNodesModel,accYears,indicator);
Eq_mga_limitObjective(accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0 )
    ..
    accounting_indicator(accNodesModel,accYears,indicator)
    =l=
    accounting_objective.l * %mgafactor%;


$iftheni.mgamethod %mgamethod%==linear
* LINEAR FORMULATION, PUSHES TOWARDS HIGHER INDICATORS

equation Eq_mga_obj;
Eq_mga_obj
    ..
    mga_objective
    =e=
    sum((mga_comp,accNodesModel,accYears,indicator)
            $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga"),
        mga_dist(mga_comp,accNodesModel,accYears,indicator))
    / sum((mga_comp,accNodesModel,accYears,indicator)
            $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga"), 
        1);

equation Eq_mga_distance(mga,accNodesModel,accYears,indicator);
Eq_mga_distance(mga_comp,accNodesModel,accYears,indicator)
    $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
    ..
    mga_dist(mga_comp,accNodesModel,accYears,indicator)
    =e=
    ( accounting_indicator(accNodesModel,accYears,indicator))
    / mga_indicatorPoints(mga_comp,accNodesModel,accYears,indicator)
    
model miso_mga
    / 
    miso
    - Eq_accounting_objective 
    + Eq_mga_limitObjective 
    + Eq_mga_distance
    + Eq_mga_obj 
    /;

$set modeltype LP


$elseifi.mgamethod %mgamethod%==binary
* BINARY FORMULATION, DISTANCE AS ABSOLUTE VALUE
binary variable mga_dist_bool(mga,accNodesModel,accYears,indicator);

equation Eq_mga_obj;
Eq_mga_obj
    ..
    mga_objective
    =e=
    sum((mga_comp,accNodesModel,accYears,indicator)
            $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga"),
        mga_dist_pos(mga_comp,accNodesModel,accYears,indicator)
        + mga_dist_neg(mga_comp,accNodesModel,accYears,indicator))
    / sum((mga_comp,accNodesModel,accYears,indicator)
            $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga"), 
        1);

equation Eq_mga_bool_pos(mga,accNodesModel,accYears,indicator);
Eq_mga_bool_pos(mga_comp,accNodesModel,accYears,indicator)
    $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
    ..
    mga_dist_pos(mga_comp,accNodesModel,accYears,indicator)
    =l=
    10 * mga_dist_bool(mga_comp,accNodesModel,accYears,indicator)
    
equation Eq_mga_bool_neg(mga,accNodesModel,accYears,indicator);
Eq_mga_bool_neg(mga_comp,accNodesModel,accYears,indicator)
    $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
    ..
    mga_dist_neg(mga_comp,accNodesModel,accYears,indicator)
    =l=
    10 * (1 - mga_dist_bool(mga_comp,accNodesModel,accYears,indicator))
    
equation Eq_mga_distance(mga,accNodesModel,accYears,indicator);
Eq_mga_distance(mga_comp,accNodesModel,accYears,indicator)
    $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
    ..
    mga_dist_pos(mga_comp,accNodesModel,accYears,indicator)
    - mga_dist_neg(mga_comp,accNodesModel,accYears,indicator)
    =e=
    ( accounting_indicator(accNodesModel,accYears,indicator))
    / mga_indicatorPoints(mga_comp,accNodesModel,accYears,indicator)

model miso_mga
    / 
    miso
    - Eq_accounting_objective 
    + Eq_mga_limitObjective 
    + Eq_mga_bool_pos
    + Eq_mga_bool_neg
    + Eq_mga_distance
    + Eq_mga_obj 
    /;
    
$set modeltype MIP


$elseifi.mgamethod %mgamethod%==quadratic
* QUADRATIC FORMULATION, DISTANCE AS SQUARE VALUE

mga_indicatorPoints(mga,accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
        and ord(mga) = 1)
    = accounting_indicator.l(accNodesModel,accYears,indicator);

equation Eq_mga_obj;
Eq_mga_obj
    ..
    mga_objective
    =e=
    sum((mga_comp,accNodesModel,accYears,indicator)
            $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga"),
        mga_dist_pos(mga_comp,accNodesModel,accYears,indicator)
        + mga_dist_neg(mga_comp,accNodesModel,accYears,indicator))
    / sum((mga_comp,indicator)
            $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga"), 
        1);

equation Eq_mga_bool_pos(mga,accNodesModel,accYears,indicator);
Eq_mga_bool_pos(mga_comp,accNodesModel,accYears,indicator)
    $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
    ..
    mga_dist_pos(mga_comp,accNodesModel,accYears,indicator)
    =l=
    10 * mga_dist_bool(mga_comp,accNodesModel,accYears,indicator)
    
equation Eq_mga_bool_neg(mga,accNodesModel,accYears,indicator);
Eq_mga_bool_neg(mga_comp,accNodesModel,accYears,indicator)
    $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
    ..
    mga_dist_neg(mga_comp,accNodesModel,accYears,indicator)
    =l=
    10 * (1 - mga_dist_bool(mga_comp,accNodesModel,accYears,indicator))
    
equation Eq_mga_distance(mga,accNodesModel,accYears,indicator);
Eq_mga_distance(mga_comp,accNodesModel,accYears,indicator)
    $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
    ..
    mga_dist_pos(mga_comp,accNodesModel,accYears,indicator)
    - mga_dist_neg(mga_comp,accNodesModel,accYears,indicator)
    =e=
    ( accounting_indicator(accNodesModel,accYears,indicator))
    / mga_indicatorPoints(mga_comp,accNodesModel,accYears,indicator)

model miso_mga
    / 
    miso
    - Eq_accounting_objective 
    + Eq_mga_limitObjective 
    + Eq_mga_bool_pos
    + Eq_mga_bool_neg
    + Eq_mga_distance
    + Eq_mga_obj 
    /;

$set modeltype QCP


$elseifi.mgamethod %mgamethod%==hypersphere

set mga_indicators(indicator);
mga_indicators(indicator)
    $sum((accNodesModel,accYears)$accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga"), 1)
 = yes;

parameter mga_weights(mga, indicator);

embeddedCode Python:
# https://stackoverflow.com/questions/57123194/how-to-distribute-points-evenly-on-the-surface-of-hyperspheres-in-higher-dimensi

    from itertools import count, islice
    from math import cos, gamma, pi, sin, sqrt
    from typing import Callable, Iterator, List
    
    def int_sin_m(x: float, m: int) -> float:
        """Computes the integral of sin^m(t) dt from 0 to x recursively"""
        if m == 0:
            return x
        elif m == 1:
            return 1 - cos(x)
        else:
            return (m - 1) / m * int_sin_m(x, m - 2) - cos(x) * sin(x) ** (
                m - 1
            ) / m
    
    def primes() -> Iterator[int]:
        """Returns an infinite generator of prime numbers"""
        yield from (2, 3, 5, 7)
        composites = {}
        ps = primes()
        next(ps)
        p = next(ps)
        assert p == 3
        psq = p * p
        for i in count(9, 2):
            if i in composites:  # composite
                step = composites.pop(i)
            elif i < psq:  # prime
                yield i
                continue
            else:  # composite, = p*p
                assert i == psq
                step = 2 * p
                p = next(ps)
                psq = p * p
            i += step
            while i in composites:
                i += step
            composites[i] = step
    
    def inverse_increasing(
        func: Callable[[float], float],
        target: float,
        lower: float,
        upper: float,
        atol: float = 1e-10,
        ) -> float:
        """Returns func inverse of target between lower and upper
        inverse is accurate to an absolute tolerance of atol, and
        must be monotonically increasing over the interval lower
        to upper    
        """
        mid = (lower + upper) / 2
        approx = func(mid)
        while abs(approx - target) > atol:
            if approx > target:
                upper = mid
            else:
                lower = mid
            mid = (upper + lower) / 2
            approx = func(mid)
        return mid

    def uniform_hypersphere(d: int, n: int) -> List[List[float]]:
        """Generate n points over the d dimensional hypersphere"""
        assert d > 1
        assert n > 0
        points = [[1 for _ in range(d)] for _ in range(n)]
        for i in range(n):
            t = 2 * pi * i / n
            points[i][0] *= sin(t)
            points[i][1] *= cos(t)
        for dim, prime in zip(range(2, d), primes()):
            offset = sqrt(prime)
            mult = gamma(dim / 2 + 0.5) / gamma(dim / 2) / sqrt(pi)
    
            def dim_func(y):
                return mult * int_sin_m(y, dim - 1)
    
            for i in range(n):
                deg = inverse_increasing(dim_func, i * offset % 1, 0, pi)
                for j in range(dim):
                    points[i][j] *= sin(deg)
                points[i][dim] *= cos(deg)
        return points

    points = list(gams.get("mga"))
    indicators = list(gams.get("mga_indicators"))
  
    data = [[round(i,4) for i in j] for j in uniform_hypersphere(len(indicators), len(points))]
    weights = [((p,m), data[i][j]) for i, p in enumerate(points) for j, m in enumerate(indicators)]
   
    gams.set("mga_weights", weights)
endEmbeddedCode mga_weights


$onText
equation Eq_mga_obj;
Eq_mga_obj
    ..
    mga_objective
    =e=
    sum((mga_act,accNodesModel,accYears,indicator)
            $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga"),
        
        accounting_indicator(accNodesModel,accYears,indicator)
        / mga_indicatorPoints("mga0",accNodesModel,accYears,indicator)
        * mga_weights(mga_act,indicator)
        );

model miso_mga
    / 
    miso
    - Eq_accounting_objective 
    + Eq_mga_limitObjective 
    + Eq_mga_obj 
    /;

$offText

equation Eq_mga_hyperray(accNodesModel,accYears,indicator);
Eq_mga_hyperray(accNodesModel,accYears,indicator)
    $accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
    ..
    accounting_indicator(accNodesModel,accYears,indicator)
    =e=
    mga_indicatorPoints("mga0",accNodesModel,accYears,indicator)
    + sum(mga_act, mga_objective * mga_weights(mga_act,indicator))
    ;

model miso_mga
    / 
    miso
    - Eq_accounting_objective 
    + Eq_mga_limitObjective 
    + Eq_mga_hyperray
    /;

$set modeltype LP

$endif.mgamethod


* run the loop for the configured MGA method

option %modeltype% = %solver%;

miso_mga.holdFixed = 1;
miso_mga.optfile = 99;

loop(mga$(ord(mga) > 1),
    mga_act(mga) = yes;

put_utility 'log' / 'Running MGA point ' (ord(mga)-1):0:0 ;
    
    solve miso_mga maximizing mga_objective using %modeltype%;

    mga_indicatorPoints(mga,accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga"))
    = accounting_indicator.l(accNodesModel,accYears,indicator);
    
    mga_comp(mga) = yes;
$include %modeldir%/methods_postcalc_def.gms
    mga_act(mga) = no;
);

$include %modeldir%/methods_postcalc_writegdx.gms
$setglobal postcalc 0

$onVerbatim
$endif.method
$offVerbatim
