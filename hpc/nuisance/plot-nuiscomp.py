"""Draw data against prediction for every 1D sample in nuiscomp output files.
Called by run-nuisance: plot-nuiscomp.py <out dir> <file.root>..."""
import os
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import ROOT

ROOT.gROOT.SetBatch(True)

# Samples whose written MC lacks the release's A_C smearing (NUISANCE applies it
# only for the chi2), so drawing it against the data would mislead.
UNSMEARED = ("MicroBooNE_BNB_NumuCC0PiNp_2025_",)


def points(h):
    n = h.GetNbinsX()
    edges = np.array([h.GetXaxis().GetBinLowEdge(i + 1) for i in range(n + 1)])
    return edges, np.array([h.GetBinContent(i + 1) for i in range(n)]), np.array([h.GetBinError(i + 1) for i in range(n)])


out_dir = sys.argv[1]
drawn = 0
for path in sys.argv[2:]:
    f = ROOT.TFile.Open(path)
    names = {k.GetName() for k in f.GetListOfKeys()}
    for name in sorted(n[:-5] for n in names if n.endswith("_data") and n[:-5] + "_MC" in names):
        if name.startswith(UNSMEARED):
            print(f"Not drawing {name}: its MC isn't smeared with A_C")
            continue
        data, mc = f.Get(name + "_data"), f.Get(name + "_MC")
        if data.GetDimension() != 1:
            continue
        edges, d, derr = points(data)
        _, m, _ = points(mc)
        fig, ax = plt.subplots()
        ax.stairs(m, edges, label="Prediction", linewidth=2)
        ax.errorbar((edges[1:] + edges[:-1]) / 2, d, yerr=derr, xerr=np.diff(edges) / 2, fmt="k.", label="Data")
        ax.set(title=name, xlabel=data.GetXaxis().GetTitle().replace("#", ""),
               ylabel=data.GetYaxis().GetTitle().replace("#", ""))
        ax.set_ylim(bottom=min(0, np.min(d - derr)))
        ax.legend()
        fig.savefig(os.path.join(out_dir, name + ".png"), dpi=150, bbox_inches="tight")
        plt.close(fig)
        drawn += 1
print(f"Drew {drawn} samples in {out_dir}")
