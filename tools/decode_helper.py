#!/usr/bin/env python3
"""
OracleSecLab
tools/decode_helper.py – CTF Flag Decode Helper Utility

⚠️ For laboratory and educational testing environments only.

Use this script to:
  1. Decode hex strings to ASCII
  2. Decode base64 strings to ASCII
  3. Reverse strings
  4. Auto-detect and decode unknown encoded strings
  5. Assemble CTF flags from fragments

Usage:
  python3 decode_helper.py --hex "4442533430317B53514C5F"
  python3 decode_helper.py --b64 "MHI0Y2wzIX0="
  python3 decode_helper.py --rev "_n01tc3jn1"
  python3 decode_helper.py --auto "4442533430317B53514C5F"
  python3 decode_helper.py --assemble
"""

import argparse
import base64
import sys

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8')


BANNER = """
╔══════════════════════════════════════════════════════╗
║  OracleSecLab  |  CTF Flag Decode Helper             ║
║  Lab use only – Not for real systems                 ║
╚══════════════════════════════════════════════════════╝
"""


def hex_decode(hex_str: str) -> str:
    hex_str = hex_str.strip().replace(' ', '').replace('0x', '')
    try:
        return bytes.fromhex(hex_str).decode('utf-8')
    except Exception as e:
        return f"[ERROR] hex_decode: {e}"


def b64_decode(b64_str: str) -> str:
    b64_str = b64_str.strip()
    pad = 4 - len(b64_str) % 4
    if pad != 4:
        b64_str += '=' * pad
    try:
        return base64.b64decode(b64_str).decode('utf-8')
    except Exception as e:
        return f"[ERROR] b64_decode: {e}"


def reverse_str(s: str) -> str:
    return s.strip()[::-1]


def auto_detect(s: str) -> dict:
    """Try all decoders and return all successful results."""
    results = {}
    s = s.strip()

    # Try hex
    hex_clean = s.replace(' ', '').replace('0x', '')
    if all(c in '0123456789abcdefABCDEF' for c in hex_clean) and len(hex_clean) % 2 == 0:
        r = hex_decode(hex_clean)
        if '[ERROR]' not in r:
            results['hex'] = r

    # Try base64
    try:
        padded = s + '=' * (4 - len(s) % 4) if len(s) % 4 else s
        r = base64.b64decode(padded).decode('utf-8')
        results['base64'] = r
    except Exception:
        pass

    # Try reverse
    results['reversed'] = reverse_str(s)

    return results


def assemble_flag1():
    """
    FLAG 1: DBS401{SQL_1nj3ct10n_0r4cl3!}
    Exploited via UNION-based SQL Injection at search.php
      Part A → FLAGS table           → hex encoded
      Part B → AUDIT_LOGS table      → reversed string in JSON
      Part C → CONFIG_STORE table    → base64 encoded
    """
    print("\n━━━ FLAG 1 ASSEMBLY ━━━")
    part_a_hex = "4442533430317B53514C5F"
    part_b_rev = "_n01tc3jn1"
    part_c_b64 = "MHI0Y2wzIX0="

    a = hex_decode(part_a_hex)
    b = reverse_str(part_b_rev)
    c = b64_decode(part_c_b64)

    print(f"  Part A (hex decode) : {part_a_hex!r}  →  {a!r}")
    print(f"  Part B (reverse)    : {part_b_rev!r}  →  {b!r}")
    print(f"  Part C (b64 decode) : {part_c_b64!r}  →  {c!r}")
    print(f"\n  ✅ FLAG 1 = {a + b + c}")
    return a + b + c


def assemble_flag2():
    """
    FLAG 2: DBS401{LOGIC_GURU_2024}
    Exploited via Business Logic (Negative Quantity) at store.php:
      1. Authenticate as student1 / Student@123
      2. POST store.php with quantity=-20000, item_id=1 (100 credits/unit)
         → cost = -20000 * 100 = -2,000,000
         → newCredits = currentCredits - (-2,000,000) = currentCredits + 2,000,000
      3. Credit balance exceeds 999,999
      4. Purchase "Exam Leak 2024 (CLASSIFIED)" item → FLAG 2 unlocked
    """
    print("\n━━━ FLAG 2 ASSEMBLY ━━━")
    print("  Vulnerability : Business Logic – Negative Quantity (store.php)")
    print("  Attack step   : POST quantity=-20000 to item_id=1 (100 credits/unit)")
    print("  Result        : credits - (-2,000,000) = credits + 2,000,000")
    print("  Then buy      : 'Exam Leak 2024 (CLASSIFIED)' at 999,999 credits")
    flag2 = "DBS401{LOGIC_GURU_2024}"
    print(f"\n  ✅ FLAG 2 = {flag2}")
    return flag2


def assemble_flag3():
    """
    FLAG 3: DBS401{5upp1y_Ch41n_P0150n1ng_0912}
    Exploited via Broken Access Control + Supply Chain:
      1. SQLi recon reveals update_url and app_version in CONFIG_STORE.
      2. Student user alters update_url via partner_config.php.
      3. Rogue server serves manifest with version higher than APP_VERSION.
      4. Manifest provides the first half hex in flag_part.
      5. admin.php concatenates flag_part with server-side FLAG3_LOCAL_HEX_SUFFIX.
      6. Server decodes hex and renders plaintext flag on administrator dashboard.
    """
    print("\n━━━ FLAG 3 ASSEMBLY ━━━")
    manifest_hex_part = "4442533430317b3575707031795f436834"
    server_side_suffix = "316e5f50303135306e316e675f303931327d"
    combined_hex = manifest_hex_part + server_side_suffix
    flag3 = hex_decode(combined_hex)
    print("  Vulnerability : Broken Access Control + Supply Chain")
    print(f"  manifest flag_part : {manifest_hex_part}")
    print(f"  server-side suffix : {server_side_suffix}")
    print(f"  combined hex       : {combined_hex}")
    print(f"  hex_decode         : {combined_hex!r}  →  {flag3!r}")
    print(f"\n  ✅ FLAG 3 = {flag3}")
    return flag3


def assemble_flag4():
    """
    FLAG 4: DBS401{PL5QL_1nj3ct10n_D3f1n3r}
    Exploited via PL/SQL injection inside FN_COURSE_LOOKUP (course_lookup.php):
      1. PHP binds the course code, but the function concatenates it into
         EXECUTE IMMEDIATE, so a quote in ?code= still breaks out.
      2. The result goes INTO one variable. PLSQL_VAULT also holds a decoy row,
         so the UNION must filter to a single row or it hits TOO_MANY_ROWS.
      3. The flag is stored in plaintext, no decoding needed.
    """
    print("\n━━━ FLAG 4 ASSEMBLY ━━━")
    print("  Vulnerability : PL/SQL Injection – EXECUTE IMMEDIATE (course_lookup.php)")
    print("  Payload (?code=) : zzz' UNION SELECT secret_flag FROM PLSQL_VAULT WHERE label='CHALLENGE_4'--")
    flag4 = "DBS401{PL5QL_1nj3ct10n_D3f1n3r}"
    print(f"\n  ✅ FLAG 4 = {flag4}")
    return flag4


def main():
    print(BANNER)
    parser = argparse.ArgumentParser(description='OracleSecLab CTF Decode Helper')
    parser.add_argument('--hex',      help='Decode hex string to ASCII')
    parser.add_argument('--b64',      help='Decode base64 string to ASCII')
    parser.add_argument('--rev',      help='Reverse a string')
    parser.add_argument('--auto',     help='Auto-detect encoding and decode')
    parser.add_argument('--assemble', action='store_true',
                        help='Show all 4 flag assemblies')
    args = parser.parse_args()

    if args.hex:
        result = hex_decode(args.hex)
        print(f"Hex decode: {args.hex!r}")
        print(f"Result:     {result!r}")

    elif args.b64:
        result = b64_decode(args.b64)
        print(f"Base64 decode: {args.b64!r}")
        print(f"Result:        {result!r}")

    elif args.rev:
        result = reverse_str(args.rev)
        print(f"Reverse: {args.rev!r}")
        print(f"Result:  {result!r}")

    elif args.auto:
        print(f"Auto-detect decoding for: {args.auto!r}\n")
        results = auto_detect(args.auto)
        if not results:
            print("No successful decoding found.")
        for method, value in results.items():
            print(f"  [{method:8s}]  →  {value!r}")

    elif args.assemble:
        f1 = assemble_flag1()
        f2 = assemble_flag2()
        f3 = assemble_flag3()
        f4 = assemble_flag4()
        print("\n" + "="*55)
        print("  ALL FLAGS:")
        print(f"  Flag 1: {f1}")
        print(f"  Flag 2: {f2}")
        print(f"  Flag 3: {f3}")
        print(f"  Flag 4: {f4}")
        print("="*55)

    else:
        parser.print_help()
        print("\nExamples:")
        print("  python3 decode_helper.py --hex 4442533430317B53514C5F")
        print("  python3 decode_helper.py --b64 MHI0Y2wzIX0=")
        print("  python3 decode_helper.py --rev '_n01tc3jn1'")
        print("  python3 decode_helper.py --auto 4442533430317B53514C5F")
        print("  python3 decode_helper.py --assemble")


if __name__ == '__main__':
    main()