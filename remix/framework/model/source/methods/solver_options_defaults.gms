* SPDX-FileCopyrightText: Copyright (c) 2023-2024 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause

$onVerbatim

$ifi not "%gams.optdir%"=="" $if not dexist "%gams.optdir%" put_utility 'exec' / 'mkdir -p %gams.optdir%'

* ==== global options ====
$if not set solver           $setglobal solver           "cplex"
$if not set equlist          $setglobal equlist          0
$if not set solvelink        $setglobal solvelink        0
$if not set optfile          $setglobal optfile          1
$if not set holdfixed        $setglobal holdfixed        1
$if not set pathopt          $setglobal pathopt          "foresight"

* ==== general solver options ====
$if not set barrier          $setglobal barrier          0
$if not set solvermethod     $setglobal solvermethod     1
$if not set crossover        $setglobal crossover        0
$if not set predual          $setglobal predual          -1
$if not set threads          $setglobal threads          4
$if not set accuracy         $setglobal accuracy         1e-6
$if not set names            $setglobal names            0
$if not set iis              $setglobal iis              0
$if not set epgap            $setglobal epgap            1e-3
$if not set barorder         $setglobal barorder         -2
$if not set passproblem      $setglobal passproblem     "primal"
$if not set scaling          $setglobal scaling          -1

* ==== debug options ====
$ife %barrier%=1             $setglobal solvermethod     1
$ife %debug%<>0              $setglobal solvermethod     1
$ife %debug%<>0              $setglobal names            1

* === define solvermethod arguments ===
$if %solvermethod%==0        $setglobal solvermethod     "automatic"
$if %solvermethod%==1        $setglobal solvermethod     "barrier"
$if %solvermethod%==2        $setglobal solvermethod     "simplex"

* ==== cplex options ====
$if not set preind           $setglobal preind           1
$if not set scaind           $setglobal scaind           0
$if not set parallel         $setglobal parallel         1
$if not set baralg           $setglobal baralg           0
$if not set barstartalg      $setglobal barstartalg      1
$if set bardense             $setglobal barcolnz         %bardense%
$if not set barcolnz         $setglobal barcolnz         0
$if not set rerun            $setglobal rerun            0

* ==== gurobi options ====
$if set scaleflag            $setglobal scaling          %scaleflag%

* ==== copt options ====
$if not set barhomogeneous   $setglobal barhomogeneous   -1
$if not set presolve         $setglobal presolve         -1

* ==== setup optimization ====
if ((sum(nodesModelToCalc, 1)>40 or sum(timeModelToCalc, 1)>50) and not %equlist%,
   option limRow=0, limCol=0, solPrint=off;
else
   option limRow=100000, limCol=100000, solPrint=on;
);

* ==== configure option files ====

$iftheni.solver %solver%=="cplex"
$ife %barorder%=-2              $setglobal barorder 3
$ifi %passproblem%==auto        $setglobal predual 0
$ifi %passproblem%==primal      $setglobal predual -1
$ifi %passproblem%==dual        $setglobal predual 1

$iftheni.lpmth not set lpmethod
$ifi %solvermethod%==automatic  $setglobal lpmethod 0
$ifi %solvermethod%==simplex    $setglobal lpmethod 2
$ifi %solvermethod%==barrier    $setglobal lpmethod 4
$endif.lpmth
$if not set lpmethod $log 'Warning: "%solvermethod%" is no valid solver method for solver "%solver%", using "barrier" method instead if no other specified via solver-specific argument.'
$if not set lpmethod            $setglobal lpmethod 4

$elseifi.solver %solver%=="gurobi"
$ife %barorder%=-2              $setglobal barorder 1
$ifi %passproblem%==auto        $setglobal predual -1
$ifi %passproblem%==primal      $setglobal predual 0
$ifi %passproblem%==dual        $setglobal predual 1

$iftheni.slvmth not set method
$ifi %solvermethod%==automatic  $setglobal method -1
$ifi %solvermethod%==barrier    $setglobal method 2
$ifi %solvermethod%==simplex    $setglobal method 5
$endif.slvmth
$if not set method $log 'Warning: "%solvermethod%" is no valid solver method for solver "%solver%", using "barrier" method instead if no other specified via solver-specific argument.'
$if not set method              $setglobal method 2

$elseifi.solver %solver%=="copt"
$ife %barorder%=-2              $setglobal barorder 1
$ifi %passproblem%==auto        $setglobal dualize -1
$ifi %passproblem%==primal      $setglobal dualize 0
$ifi %passproblem%==dual        $setglobal dualize 1

$iftheni.slvmth not set lpmethod
$ifi %solvermethod%==simplex    $setglobal lpmethod 1
$ifi %solvermethod%==barrier    $setglobal lpmethod 2
$ifi %solvermethod%==automatic  $setglobal lpmethod 5
$endif.slvmth
$if not set lpmethod $log 'Warning: "%solvermethod%" is no valid solver method for solver "%solver%", using "barrier" method instead if no other specified via solver-specific argument.'
$if not set lpmethod $setglobal lpmethod 2

$elseifi.solver %solver%=="xpress"
$ife %barorder%=-2              $setglobal barorder 3
$ifi %passproblem%==auto        $setglobal dualize -1
$ifi %passproblem%==primal      $setglobal dualize 0
$ifi %passproblem%==dual        $setglobal dualize 1

$iftheni.slvmth not set algorithm
$ifi %solvermethod%==barrier    $setglobal algorithm "barrier"
$ifi %solvermethod%==simplex    $setglobal algorithm "simplex"
$endif.slvmth
$if not set algorithm $log 'Warning: "%solvermethod%" is no valid solver method for solver "%solver%", using "barrier" method instead if no other specified via solver-specific argument.'
$if not set algorithm           $setglobal algorithm "barrier"


$elseifi.solver %solver%=="highs"

$iftheni.slvmth not set highssolver
$ifi %solvermethod%==automatic  $setglobal highssolver "choose"
$ifi %solvermethod%==barrier    $setglobal highssolver "ipm"
$ifi %solvermethod%==simplex    $setglobal highssolver "simplex"
$ifi %solvermethod%==pdlp       $setglobal highssolver "pdlp"
$ifi %solvermethod%==choose     $setglobal highssolver "choose"
$ifi %solvermethod%==ipm        $setglobal highssolver "ipm"
$endif.slvmth
$if not set highssolver $log 'Warning: "%solvermethod%" is no valid solver method for solver "%solver%", using barrier/interior-point method instead if no other specified via solver-specific argument.'
$if not set highssolver         $setglobal highssolver "ipm"


$elseifi.solver %solver%=="mosek"

$iftheni.slvmth not set MSK_IPAR_OPTIMIZER
$ifi %solvermethod%==automatic  $setglobal MSK_IPAR_OPTIMIZER "MSK_OPTIMIZER_FREE"
$ifi %solvermethod%==barrier    $setglobal MSK_IPAR_OPTIMIZER "MSK_OPTIMIZER_INTPNT"
$ifi %solvermethod%==simplex    $setglobal MSK_IPAR_OPTIMIZER "MSK_OPTIMIZER_FREE_SIMPLEX"
$endif.slvmth
$if not set MSK_IPAR_OPTIMIZER $log 'Warning: "%solvermethod%" is no valid solver method for solver "%solver%", using barrier/interior-point method instead if no other specified via solver-specific argument.'
$if not set MSK_IPAR_OPTIMIZER  $setglobal MSK_IPAR_OPTIMIZER "MSK_OPTIMIZER_INTPNT"

$ife %presolve%<>0              $setglobal MSK_IPAR_PRESOLVE_USE "MSK_PRESOLVE_MODE_FREE"
$ife %presolve%=0               $setglobal MSK_IPAR_PRESOLVE_USE "MSK_PRESOLVE_MODE_OFF"

$ife %scaling%=0                $setglobal MSK_IPAR_INTPNT_SCALING "MSK_SCALING_NONE"
$ife %scaling%<>0               $setglobal MSK_IPAR_INTPNT_SCALING "MSK_SCALING_FREE"

$ifi %passproblem%==auto        $setglobal MSK_IPAR_INTPNT_SOLVE_FORM "MSK_SOLVE_FREE"
$ifi %passproblem%==primal      $setglobal MSK_IPAR_INTPNT_SOLVE_FORM "MSK_SOLVE_PRIMAL"
$ifi %passproblem%==dual        $setglobal MSK_IPAR_INTPNT_SOLVE_FORM "MSK_SOLVE_DUAL"


$elseifi.solver %solver%=="convert"

$elseifi.solver %solver%=="scip"

$else.solver
$abort "No valid solver specified. Available solvers are CPLEX, Gurobi, COPT, XPRESS, HiGHS, MOSEK, Convert, or SCIP."
$endif.solver


$setenv GDXCOMPRESS 1

option mip = %solver%;
option reslim = 1209600;
option optcr = %epgap%;
remix.threads = %threads%;
remix.optFile = %optfile%;
remix.solveLink = %solvelink%;
remix.holdFixed = %holdfixed%;

$offVerbatim