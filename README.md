# hash

Pure-Crush SHA-256 and HMAC-SHA256 (**zero host capabilities**). Follows
FIPS 180-4 exactly, HMAC per RFC 4231. Works anywhere Crush runs
(`crush run -L`, `crush-pkg`, browser/wasm32) — no dependencies, no
capabilities, no polyglot.

## API

```crush
import hash { sha256_hex, sha256_bytes, sha256_hex_bytes, hmac_sha256_hex, hmac_sha256_bytes }

io.print(sha256_hex("abc"))
// ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad

io.print(hmac_sha256_hex("Jefe", "what do ya want for nothing?"))
// 5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843

let digest = sha256_bytes([104, 105])  // 32-byte array, same as sha256_hex("hi")
```

- `sha256_bytes(data)` — byte array (ints 0..255) → 32-byte digest array
- `sha256_hex(text)` — string (UTF-8 encoded) → lowercase hex string
- `sha256_hex_bytes(data)` — byte array → lowercase hex string
- `hmac_sha256_bytes(key, message)` — byte arrays → 32-byte digest array
- `hmac_sha256_hex(key, message)` — strings (UTF-8 encoded) → lowercase hex string

Keys longer than 64 bytes are hashed first, per RFC 2104.

## Use

Add it to your `capsule.toml`:

```toml
[[dependencies]]
name = "hash"
git  = "https://github.com/pranix/hash-crush"
tag  = "v0.1.0"
```

then `import hash` in your program. Or run directly against a checkout:

```sh
crush run -L path/to/hash-crush/src --cap io.print your-program.crush
```

## How it works (and why it is not fast)

Native Crush has no bitwise operators (`& | ^ ~ << >>` all fail at
parse, CRUSH-378), so every 32-bit operation is arithmetic on i64 words
kept unsigned in 0..2^32-1: division by two is the right shift, remainder
by two is the low bit, `a ^ b = a + b - 2 * (a & b)`. A bit-loop AND
costs ~1000 VM steps per call, so the hot path uses a 256-entry nibble
table (AND is per-nibble independent) plus the disjoint-bits identities
for `Ch`/`Maj`. The K constants and initial hash values are the FIPS
first-32-bits-of-fractional-parts values, generated from the prime roots,
not typed from memory.

## Performance (crush 0.13.0, this box)

- One 64-byte block: ~365,000 steps (includes one-time table setup).
- `"a"` × 1000 (17 blocks): 5,224,480 steps, 0.44 s wall.
- Full test suite (10 tests, ~45 blocks): 21,850,303 steps, 1.9 s wall.

Multi-KB inputs need `--max-steps 50000000` (the default 1,000,000 runs
out after ~3 blocks). Rough rule: ~300,000 steps per 64-byte block.

## Tests

```sh
./run-tests.sh
```

Runs a zero-capability audit (`crush-run caps`), the crush-test suite,
and `crush-pkg check`. Test vectors are the NIST SHA-256 vectors plus
RFC 4231 HMAC cases 1, 2 and 6, all cross-checked against Python
`hashlib`/`hmac` on this machine.

## Registry

Submits to the `nixpt/capsules` index as `hash`, category `crypto`
(the registry's crypto category is otherwise empty). Zero capabilities
means auto-merge eligible once validation passes.

## License

Licensed under either of [MIT](LICENSE-MIT) or [Apache License 2.0](LICENSE-APACHE) at
your option.
