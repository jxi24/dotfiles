# Modules for building and running ResBos2 on the ICER cluster, all from the
# foss/2023a toolchain (GCC 12.3, OpenMPI 4.1.5), like achilles-env.sh.
#   source ~/.dotfiles/hpc/resbos-env.sh
# Hoppet isn't a module: resbos-build installs it into $HOPPET_ROOT the first
# time. PDF sets you install go in ~/.local/share/LHAPDF, ahead of the module's.
module purge
module load foss/2023a CMake/3.31.8-GCCcore-12.3.0 LHAPDF/6.5.4-GCC-12.3.0 \
    matplotlib/3.7.2-gfbf-2023a   # numpy and matplotlib for analysis jobs
export HOPPET_VERSION=${HOPPET_VERSION:-2.1.0}
export HOPPET_ROOT=${HOPPET_ROOT:-$HOME/hepsoft/hoppet-$HOPPET_VERSION}
export CMAKE_PREFIX_PATH=$HOPPET_ROOT${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}
export LD_LIBRARY_PATH=$HOPPET_ROOT/lib:$HOPPET_ROOT/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
export LHAPDF_DATA_PATH=$HOME/.local/share/LHAPDF:${EBROOTLHAPDF:+$EBROOTLHAPDF/share/LHAPDF}
