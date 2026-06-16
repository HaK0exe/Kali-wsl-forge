## Summary

## Safety Impact

## Validation

- [ ] `bash -n install.sh forge`
- [ ] `bash -n $(find lib modules bin -type f)`
- [ ] `shellcheck install.sh forge $(find lib modules bin -type f)`
- [ ] `shfmt -d install.sh forge lib modules bin`
