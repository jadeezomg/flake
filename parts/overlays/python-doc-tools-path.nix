# Python 3.14.11's Doc/conf.py sets html_search_scorer to
# tools/static/search_scorer.js relative to Doc/, but sphinxHook runs from the
# source root and therefore looks for tools/static/search_scorer.js there.
# Link Doc/tools into the source root before Sphinx runs. Upstream nixpkgs adds
# the same preBuildSphinx hook for Python >= 3.14.
# Verified 2026-12-27 against nixpkgs python3.14 3.14.11.
{ expiry, ... }:
_final: prev: {
  python3 =
    expiry.expireWhen
      {
        fixed = (prev.python3.doc.preBuildSphinx or null) != null;
        reason = "nixpkgs python3's doc derivation now sets preBuildSphinx to link Doc/tools for Python >= 3.14.";
        fallback = prev.python3;
      }
      (
        prev.python3
        // {
          doc = prev.python3.doc.overrideAttrs (_old: {
            preBuildSphinx = "ln -s Doc/tools tools";
          });
        }
      );
}
