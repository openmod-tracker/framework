"""
Module that contains the command line app.

Why does this file exist, and why not put this in __main__?

  You might be tempted to import things from __main__ later, but that will cause
  problems: the code will get executed twice:

  - When you run `python -m remix` python will execute
    ``__main__.py`` as a script. That means there won't be any
    ``remix.__main__`` in ``sys.modules``.
  - When you import __main__ it will get executed again (as a module) because
    there's no ``remix.__main__`` in ``sys.modules``.

  Also see (1) from http://click.pocoo.org/5/setuptools/#setuptools-integration
"""
import click

from remix.core.tools.utilities import run_remix


@click.command()
@click.option("--datadir", default='./data', type=str)
@click.option("--resultdir", default='./results', type=str)
@click.option("--scendir", default='.', type=str)
@click.option("--resultfile", default='./remix', type=str)
@click.option("--lo", default=3, type=int)
@click.option("--names", default=0, type=int)
@click.option("--postcalc", default=1, type=int)
@click.option("--roundts", default=1, type=int)
@click.option("--keep", default=0, type=int)
def main(
    datadir,
    resultdir,
    scendir,
    resultfile,
    lo,
    names,
    postcalc,
    roundts,
    keep,
):
    run_remix(
      datadir=datadir, resultdir=resultdir, scendir=scendir,
      resultfile=resultfile, lo=lo, names=names, postcalc=postcalc,
      roundts=roundts, keep=keep
    )
