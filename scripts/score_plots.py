"""Comparisons of archived text scores for notebooks 03 and 04."""

from pathlib import Path

import matplotlib.pyplot as plt
import seaborn as sns

LABELS = {
    "flesch_reading_ease": "Flesch Reading Ease",
    "mtld": "Lexical richness (MTLD)",
}
COLOR = "#97c6da"


def _save(fig, path):
    for suffix in (".pdf", ".png"):
        fig.savefig(
            Path(path).with_suffix(suffix),
            dpi=120,
            bbox_inches="tight",
            pad_inches=0.12,
        )


def plot_means(data, metric, group, order, path, title=None):
    """Show one standard deviation of article or transcript scores."""
    fig, ax = plt.subplots(figsize=(6.2, 4), layout="constrained")
    sns.barplot(
        data=data,
        x=group,
        y=metric,
        order=order,
        errorbar="sd",
        color=COLOR,
        ax=ax,
    )
    ax.set(xlabel="", ylabel=LABELS[metric], title=title)
    if group == "day_of_week":
        ax.set_xticks(range(7), [day[:3] for day in order])
        ax.set_ylim(0, 160 if metric == "mtld" else 100)
    sns.despine(bottom=True, ax=ax)
    _save(fig, path)


def plot_distribution(data, metric, group, order, path):
    """Use common scales for the desk and outlet comparisons."""
    fig, ax = plt.subplots(figsize=(6.2, 3.1), layout="constrained")
    sns.boxplot(
        data=data,
        x=metric,
        y=group,
        order=order,
        color=COLOR,
        width=0.48,
        linewidth=1.4,
        showfliers=False,
        ax=ax,
    )
    limits = (10, 190) if metric == "mtld" else (10, 95)
    ax.set(xlabel=LABELS[metric], ylabel="", xlim=limits)
    ax.grid(axis="y", visible=False)
    sns.despine(left=True, bottom=True, ax=ax)
    _save(fig, path)
