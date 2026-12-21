# The dev shell's own inputs. The root flake's `dev` partition reads them
# through flake-parts, so they live in this lock and never in the root one,
# which every flake that takes contasty as an input copies. Nothing here is
# built from this flake: update an input with
# `nix flake update --flake ./nix/dev <input>`.
{
  inputs = {
    # QA tools direct from their own flakes, never through qahq: qahq would
    # pull every tool into the lock.
    ejectest.url = "github:mlavrinenko/ejectest";
    linecop.url = "github:mlavrinenko/linecop";
    # Task tracker: its `mt` checks the backlog and runs the commit-msg hook.
    mindtape.url = "github:mlavrinenko/mindtape";
    outdatty.url = "github:mlavrinenko/outdatty";
  };

  outputs = _: { };
}
