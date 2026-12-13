//! Exhaustive single stuck-at coverage on a four-input combinational toy.
fn evaluate(word: u8, fault: Option<(u8, u8)>) -> Result<u8, &'static str> {
    if word >= 16 || fault.is_some_and(|(site, bit)| site >= 9 || bit >= 2) {
        return Err("invalid word or fault");
    }
    let value = |site, normal| match fault {
        Some((s, b)) if s == site => b,
        _ => normal,
    };
    let [a, b, c, d] = std::array::from_fn(|i| value(i as u8, word >> i & 1));
    let ab = value(4, a & b);
    let ac = value(5, a ^ c);
    let mix = value(6, ab | ac);
    Ok(value(7, mix ^ d) | (value(8, ab & d) << 1))
}

fn detected(words: impl IntoIterator<Item = u8>) -> Result<u32, &'static str> {
    let mut mask = 0;
    for word in words {
        let good = evaluate(word, None)?;
        for i in 0..18 {
            if evaluate(word, Some((i / 2, i % 2)))? != good {
                mask |= 1 << i;
            }
        }
    }
    Ok(mask)
}

fn main() {
    for (name, words) in [("zeros", vec![0]), ("walking_ones", vec![1, 2, 4, 8]),
                          ("exhaustive", (0..16).collect())] {
        println!("{name}: {}/18", detected(words).unwrap().count_ones());
    }
}

#[cfg(test)]
mod tests {
    use super::{detected, evaluate};

    fn oracle(word: u8, site: usize, stuck: u8) -> u8 {
        let mut v = [0; 9];
        for (i, slot) in v.iter_mut().take(4).enumerate() {
            *slot = if i == site { stuck } else { (word >> i) & 1 };
        }
        for (j, (a, b, truth)) in [
            (0, 1, [0, 0, 0, 1]), (0, 2, [0, 1, 1, 0]), (4, 5, [0, 1, 1, 1]),
            (6, 3, [0, 1, 1, 0]), (4, 3, [0, 0, 0, 1]),
        ].into_iter().enumerate() {
            v[j + 4] = if j + 4 == site { stuck } else { truth[(2*v[a]+v[b]) as usize] };
        }
        v[7] + 2*v[8]
    }

    #[test]
    fn exact_truth_table() {
        for w in 0..16 {
            assert_eq!(evaluate(w, None), Ok(oracle(w, 9, 0)));
            for i in 0..18 {
                assert_eq!(evaluate(w, Some((i / 2, i % 2))),
                           Ok(oracle(w, (i / 2) as usize, i % 2)));
            }
        }
    }

    #[test]
    fn coverage_and_validation() {
        assert_eq!(detected([]), Ok(0));
        assert_eq!(detected(0..16), Ok((1 << 18) - 1));
        assert!(evaluate(16, None).is_err());
        assert!(evaluate(0, Some((9, 0))).is_err());
    }
}
