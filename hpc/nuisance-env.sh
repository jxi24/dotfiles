# Environment for building and running NUISANCE 2 and 3 on the ICER cluster.
#   source ~/.dotfiles/hpc/nuisance-env.sh [main|ub|<folder in ~/hepsoft/nuisance>]
# With no name only the modules are loaded. See nuisance-build for the flavours.
source ~/.dotfiles/hpc/achilles-env.sh
module load GSL/2.7-GCC-12.3.0 Eigen/3.4.0-GCCcore-12.3.0 Boost/1.82.0-GCC-12.3.0 PyYAML/6.0-GCCcore-12.3.0
if [[ -n ${1:-} ]]; then
    _n=$(realpath -e ~/hepsoft/nuisance/"$1") || { echo "No NUISANCE build called $1; run nuisance-build $1" >&2; return 1; }
    export NUISANCE_HOME=$_n NUISANCE=$_n/nuisance2 NUISANCE3_ROOT=$_n/nuisance3 ProSelecta_ROOT=$_n/nuisance3
    export PATH=$_n/nuisance3/bin:$_n/nuisance2/bin:$PATH
    export LD_LIBRARY_PATH=$_n/nuisance3/lib64:$_n/nuisance3/lib:$_n/nuisance2/lib64:$_n/nuisance2/lib:$_n/hepmc3/lib64:$_n/hepmc3/lib:$LD_LIBRARY_PATH
    export PYTHONPATH=$_n/nuisance3/python/3.11:$_n/nuisance3/python:$_n/nuisance3/lib:$_n/nuisance2/python/3.11:$_n/hepmc3/python:$PYTHONPATH
    source "$NUISANCE/setup.sh" >/dev/null
    unset _n
fi
