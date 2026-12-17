# id: guest-fault
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: a cartridge that faults at once, for the libretro fault limb, not a fixture
# entry: 5000
# stack: 0340
; Test data, not a fixture: project-authored under the repository MIT licence, built at test time (ivs_asm,
; then ivs_pack --ivsc). The first instruction after the branch is an unsupported MVO@ encoding, so the CPU
; faults before the first frame.

        ORG   $5000
        B     init

        ORG   $5004            ; interrupt entry
init:   DECLE $0264          ; MVO@ R4, R4, which the assembler refuses by name
