"""Exhaustive single stuck-at coverage on a four-input combinational toy."""
SITES = ("a", "b", "c", "d", "ab", "ac", "mix", "sum", "carry")
FAULTS = tuple((site, bit) for site in SITES for bit in (0, 1))


def evaluate(word, fault=None):
    if not isinstance(word, int) or not 0 <= word < 16:
        raise ValueError("input must be a four-bit word")
    if fault is not None and fault not in FAULTS:
        raise ValueError("invalid fault")

    def value(site, normal):
        return fault[1] if fault is not None and fault[0] == site else normal

    a, b, c, d = (value(name, word >> i & 1) for i, name in enumerate(SITES[:4]))
    ab = value("ab", a & b)
    ac = value("ac", a ^ c)
    mix = value("mix", ab | ac)
    return value("sum", mix ^ d) | (value("carry", ab & d) << 1)


def detected(words):
    found = set()
    for word in words:
        good = evaluate(word)
        found.update(f for f in FAULTS if evaluate(word, f) != good)
    return found


def demo():
    for name, words in (("zeros", [0]), ("walking_ones", [1, 2, 4, 8]),
                        ("exhaustive", range(16))):
        print(f"{name}: {len(detected(words))}/{len(FAULTS)}")


if __name__ == "__main__":
    demo()
