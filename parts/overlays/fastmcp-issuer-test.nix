# fastmcp 3.4.7's test_storage_data_structure compares stored OAuth proxy
# client data against an inline snapshot that lacks the new `issuer: None`
# field, so the package test fails. Skip that snapshot test until it is fixed
# upstream. Verified 2026-12-27 against fastmcp 3.4.7.
{ expiry, lib }:
_final: prev: {
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (
      _pyfinal: pyprev:
      lib.optionalAttrs (pyprev ? fastmcp) {
        fastmcp =
          expiry.recheckWhen
            {
              stale = lib.versionAtLeast pyprev.fastmcp.version "3.5";
              reason = "fastmcp reached 3.5 (test skip verified needed at 3.4.7); check whether test_storage_data_structure now expects issuer and drop the disabled test.";
            }
            (
              pyprev.fastmcp.overridePythonAttrs (old: {
                disabledTests = (old.disabledTests or [ ]) ++ [ "test_storage_data_structure" ];
              })
            );
      }
    )
  ];
}
