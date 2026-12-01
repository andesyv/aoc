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

fn product_of_ids(input: &str) -> u64 {
    let mut counts: HashMap<u32, _> = HashMap::new();
    for id in input.lines().filter_map(|line| line.parse::<u32>().ok()) {
        if let Some(value) = counts.get_mut(&id) {
            *value += 1u32;
        } else {
            counts.insert(id, 1u32);
        }
    }
    (0..3)
        .into_iter()
        .map(|_| {
            let biggest = *counts.iter().max_by_key(|(_, count)| *count).unwrap().0;
            counts.remove(&biggest);
            biggest
        })
        .fold(1u64, |acc, x| acc * u64::from(x))
}

fn main() {
    const INPUT: &str = include_str!("../inputs/1.txt");
    println!("Product of top 3 IDs: {}", product_of_ids(INPUT));
}

#[test]
fn product_of_ids_test() {
    assert_eq!(product_of_ids(EXAMPLE_INPUT), 186276);
}
