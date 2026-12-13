import unittest
from stuck_at import FAULTS, detected, evaluate


def oracle(word, site=None, stuck=0):
    # Topological gate table, independent of evaluator and its named defaults.
    vals = [stuck if site == j else int(bool(word & (1 << j))) for j in range(4)]
    gates = ((0, 1, (0, 0, 0, 1)), (0, 2, (0, 1, 1, 0)),
             (4, 5, (0, 1, 1, 1)), (6, 3, (0, 1, 1, 0)),
             (4, 3, (0, 0, 0, 1)))
    for left, right, truth in gates:
        vals.append(stuck if len(vals) == site else truth[2 * vals[left] + vals[right]])
    return vals[7] + 2 * vals[8]


class StuckAtTests(unittest.TestCase):
    def test_exact_truth_table(self):
        for word in range(16):
            self.assertEqual(evaluate(word), oracle(word))
            for i, fault in enumerate(FAULTS):
                self.assertEqual(evaluate(word, fault), oracle(word, i // 2, i % 2))

    def test_coverage_and_validation(self):
        self.assertEqual(detected([]), set())
        self.assertEqual(detected(range(16)), set(FAULTS))
        for bad in (-1, 16):
            with self.assertRaises(ValueError):
                evaluate(bad)
        with self.assertRaises(ValueError):
            evaluate(0, ("unknown", 0))
