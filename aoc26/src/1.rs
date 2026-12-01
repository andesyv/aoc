use std::collections::HashMap;

const EXAMPLE_INPUT: &str = "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76";

fn count_ids(input: &str) -> HashMap<u32, u32> {
    let mut counts = HashMap::new();
    for id in input.lines().filter_map(|line| line.parse().ok()) {
        if let Some(value) = counts.get_mut(&id) {
            *value += 1u32;
        } else {
            counts.insert(id, 1u32);
        }
    }
    counts
}

fn top_3_ids(input: &str) -> u64 {
    let mut counts = count_ids(input);
    (0..3)
        .into_iter()
        .map(|_| {
            let biggest = *counts.iter().max_by_key(|(_, count)| *count).unwrap().0;
            counts.remove(&biggest);
            biggest
        })
        .fold(1u64, |acc, x| acc * u64::from(x))
}

fn bottom_3_ids(input: &str) -> u64 {
    let mut counts = count_ids(input);
    (0..3)
        .into_iter()
        .map(|_| {
            let biggest = *counts.iter().min_by_key(|(_, count)| *count).unwrap().0;
            counts.remove(&biggest);
            biggest
        })
        .fold(1u64, |acc, x| acc * u64::from(x))
}

fn main() {
    const INPUT: &str = include_str!("../inputs/1.txt");
    println!("Product of top 3 IDs: {}", top_3_ids(INPUT));
    println!("Product of bottom 3 IDs: {}", bottom_3_ids(INPUT));
}

#[test]
fn top_3_ids_test() {
    assert_eq!(top_3_ids(EXAMPLE_INPUT), 186276);
}

#[test]
fn bottom_3_ids_test() {
    assert_eq!(bottom_3_ids(EXAMPLE_INPUT), 193050);
}
