## ⚠️⚠️ Can crash your machine

If your kernel doesn't have https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git/commit/?id=876673364161da50eed6b472d746ef88242b2368, which this repros. See https://nvd.nist.gov/vuln/detail/cve-2023-52447.

## Building and running

### Docker

```
docker build -t kernel-bug-repro .
docker run --rm --privileged kernel-bug-repro
```

### Nix

```
nix develop
make
sudo ./repro
```
