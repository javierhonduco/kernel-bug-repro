## ⚠️⚠️ Can crash your machine

If your kernel doesn't have https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git/commit/?id=876673364161da50eed6b472d746ef88242b2368, which this repros. See https://nvd.nist.gov/vuln/detail/cve-2023-52447.

## Red Hat 8 fix

RedHat just confirmed this is now fixed in RHEL 8 (kernel-4.18.0-553.126.1.el8_10) https://access.redhat.com/errata/RHSA-2026:21706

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

## The crash

On RHEL 8 `4.18.0-553.16.1.el8_10.x86_64 #1 SMP Thu Aug 1 04:16:12 EDT 2024 x86_64 x86_64 x86_64 GNU/Linux`

```
[ 1060.919019] RIP: 0010:bpf_prog_b954b47fe2edd8a7_on_event+0x104b4/0x14824
[ 1060.919860] Code: 00 73 09 48 c1 e0 03 48 01 f8 eb 02 31 c0 49 89 c6 4d 85 f6 74 1b 48 8b 85 f0 ff ff ff e8 a8 06 4f d0 48 c1 e0 20 48 c1 e8 20 <49> 89 46 00 49 01 c7 bf b8 40 0c 00 89 7d f8 48 89 ee 48 83 c6 f8
[ 1060.922149] RSP: 0018:ffffa9f6865b0cb8 EFLAGS: 00010802
[ 1060.922761] RAX: 000000008f1fb270 RBX: ffffa9f6865b0cf8 RCX: 00000000c9dd498f
[ 1060.923594] RDX: 000000008b8102de RSI: 0000000069eff293 RDI: ffff91c51fd2eed0
[ 1060.924415] RBP: ffffa9f6865b0ce8 R08: 00000000a4ac0bb2 R09: 0000000000000000
[ 1060.925240] R10: ffffa9f6865b0ce4 R11: 000000f6db1dca12 R12: ffffa9f6865b0d80
[ 1060.926065] R13: ffffa9f87ddcb000 R14: ffffa9f87e3e9790 R15: 00000193802efd11
[ 1060.927118] FS:  0000000000000000(0000) GS:ffff91c51fd00000(0000) knlGS:0000000000000000
[ 1060.928075] CS:  0010 DS: 0000 ES: 0000 CR0: 0000000080050033
[ 1060.928755] CR2: ffffa9f87e3e9790 CR3: 0000000d7d410006 CR4: 00000000007706e0
[ 1060.929570] DR0: 0000000000000000 DR1: 0000000000000000 DR2: 0000000000000000
[ 1060.930439] DR3: 0000000000000000 DR6: 00000000fffe0ff0 DR7: 0000000000000400
[ 1060.931287] PKRU: 55555554
[ 1060.931613] Call Trace:
[ 1060.931904]  <IRQ>
[ 1060.932144]  ? __die_body+0x1a/0x60
[ 1060.932565]  ? no_context+0x1ba/0x3f0
[ 1060.933033]  ? __bad_area_nosemaphore+0x157/0x180
[ 1060.933586]  ? do_page_fault+0x37/0x12d
[ 1060.934136]  ? page_fault+0x1e/0x30
[ 1060.934696]  ? bpf_prog_b954b47fe2edd8a7_on_event+0x104b4/0x14824
[ 1060.935517]  ? bpf_prog_b954b47fe2edd8a7_on_event+0x104ac/0x14824
[ 1060.936214]  bpf_overflow_handler+0xcc/0x110
[ 1060.936721]  __perf_event_overflow+0x52/0x100
[ 1060.937225]  ? perf_trace_run_bpf_submit+0xc0/0xc0
[ 1060.937800]  perf_swevent_hrtimer+0xeb/0x150
[ 1060.938315]  ? tracing_record_taskinfo+0xe/0xa0
[ 1060.938846]  ? ttwu_do_activate+0x16c/0x200
[ 1060.939373]  ? __update_load_avg_cfs_rq+0x27a/0x300
[ 1060.939985]  ? reweight_entity+0x155/0x170
[ 1060.940498]  ? task_tick_fair+0x81/0xad0
[ 1060.940981]  ? update_load_avg+0x7e/0x710
[ 1060.941490]  ? timerqueue_del+0x2a/0x50
[ 1060.941951]  ? __remove_hrtimer+0x39/0x70
[ 1060.942639]  __hrtimer_run_queues+0x101/0x280
[ 1060.943390]  hrtimer_interrupt+0x100/0x220
[ 1060.944067]  smp_apic_timer_interrupt+0x6a/0x130
[ 1060.944841]  apic_timer_interrupt+0xf/0x20
[ 1060.945452]  </IRQ>
[ 1060.945843] RIP: 0010:native_safe_halt+0xe/0x20
[ 1060.946517] Code: 00 a8 08 75 be e9 23 ff ff ff 31 ff e9 6a ff ff ff 90 90 90 90 90 90 90 90 90 90 90 e9 07 00 00 00 0f 00 2d 26 54 5e 00 fb f4 <c3> cc cc cc cc 66 66 2e 0f 1f 84 00 00 00 00 00 66 90 e9 07 00 00
[ 1060.948921] RSP: 0018:ffffa9f68631fe98 EFLAGS: 00000206 ORIG_RAX: ffffffffffffff13
[ 1060.949996] RAX: ffffffff91624fb0 RBX: 000000000000000c RCX: 7fffff0924e4007f
[ 1060.951201] RDX: 000000000012063a RSI: 000000000000000c RDI: ffff91c51fd25580
[ 1060.952292] RBP: 000000000000000c R08: 0000011d7a26e5c8 R09: 0000000000000001
[ 1060.953299] R10: 0000000000007861 R11: 0000000000000001 R12: 0000000000000000
[ 1060.954292] R13: 0000000000000000 R14: ffffffffffffffff R15: ffff91ae46914000
[ 1060.955242]  ? tdx_safe_halt+0x80/0x80
[ 1060.955820]  default_idle+0xa/0x20
[ 1060.956342]  default_idle_call+0x44/0xf0
[ 1060.956924]  do_idle+0x21a/0x2d0
[ 1060.957423]  cpu_startup_entry+0x6f/0x80
[ 1060.958022]  start_secondary+0x187/0x1d0
[ 1060.958623]  secondary_startup_64_no_verify+0xd1/0xdb
[ 1060.964608] Red Hat flags: eBPF/rawtrace eBPF/event
[ 1060.965304] CR2: ffffa9f87e3e9790
```
