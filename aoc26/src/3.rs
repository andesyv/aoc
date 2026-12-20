use std::collections::HashSet;

type Tree = (u32, u32);

fn parse(input: &str) -> HashSet<Tree> {
    input
        .trim()
        .lines()
        .enumerate()
        .flat_map(|(y, line)| {
            line.chars().enumerate().filter_map(move |(x, c)| match c {
                '#' => Some((x as u32, y as u32)),
                _ => None,
            })
        })
        .collect()
}

fn count_basic_artificial_forests(forest: &HashSet<Tree>) -> u32 {
    let mut count = 0;

    for (x, y) in forest {
        // First find a candidate to the right of the current tree
        for (candidate_x, candidate_y) in forest {
            if candidate_x <= x || candidate_y != y {
                continue;
            }

            let diff = candidate_x - x;
            // Then, check the square corners
            if !forest.contains(&(*x, y + diff)) || !forest.contains(&(x + diff, y + diff)) {
                continue;
            }

            count += 1;
        }
    }

    count
}

fn count_artificial_forests(forest: &HashSet<Tree>) -> u32 {
    let mut count = 0;

    for (x, y) in forest {
        'candidate: for (candidate_x, candidate_y) in forest {
            if candidate_x <= x || candidate_y < y {
                continue;
            }

            let mut corner_x = *x as i64;
            let mut corner_y = *y as i64;

            let diff_x = *candidate_x as i64 - corner_x;
            let diff_y = *candidate_y as i64 - corner_y;

            for rotation in [(diff_x, diff_y), (-diff_y, diff_x), (-diff_x, -diff_y)] {
                corner_x += rotation.0;
                corner_y += rotation.1;

                if corner_x < 0
                    || corner_y < 0
                    || !forest.contains(&(corner_x as u32, corner_y as u32))
                {
                    continue 'candidate;
                }
            }

            count += 1;
        }
    }

    count
}

fn main() {
    const INPUT: &str = include_str!("../inputs/3.txt");
    let parsed = parse(INPUT);
    println!(
        "The forest contains a total of {} artificial trees (squares)",
        count_basic_artificial_forests(&parsed)
    );
    println!(
        "If counting rotated forests instead, there's a total of {} artificial trees instead.",
        count_artificial_forests(&parsed)
    );
}

#[test]
fn parse_test() {
    const INPUT: &str = "#...#
.....
.....
.....
#...#";
    assert_eq!(
        parse(INPUT),
        HashSet::from([(0, 0), (4, 0), (0, 4), (4, 4)])
    );
}

#[test]
fn one_square_forests_test() {
    const INPUT: [&str; 4] = [
        "#...#
.....
.....
.....
#...#",
        ".#..#
.....
.....
.#..#
.....",
        ".....
.....
.##..
.##..
.....",
        "#.###
.##.#
##.##
.#.#.
.##.#",
    ];

    for map in INPUT {
        assert_eq!(count_basic_artificial_forests(&parse(map)), 1);
    }
}

#[test]
fn twoe_square_forests_test() {
    const INPUT: [&str; 4] = [
        "#..#
.##.
.##.
#..#",
        "#...#
.....
..#.#
.....
#.#.#",
        "#...#..
.......
..#...#
.......
#...#..
.......
..#...#",
        ".##..
.##.#
.....
#.##.
..##.",
    ];

    for map in INPUT {
        assert_eq!(count_basic_artificial_forests(&parse(map)), 2);
    }
}

#[test]
fn five_square_forest_test() {
    const INPUT: &str = "#.#.#
.....
#.#.#
.....
#.#.#";

    assert_eq!(count_basic_artificial_forests(&parse(INPUT)), 5);
}

#[test]
fn thirty_square_forest_test() {
    const INPUT: &str = "#####
#####
#####
#####
#####";

    assert_eq!(count_basic_artificial_forests(&parse(INPUT)), 30);
}

#[test]
fn single_rotated_square_forests_test() {
    const INPUT: [&str; 4] = [
        "#...#
.....
.....
.....
#...#",
        ".#...
....#
.....
#....
...#.",
        "..#..
.....
#...#
.....
..#..",
        "....#..
.......
#......
.......
......#
.......
..#....",
    ];

    for map in INPUT {
        assert_eq!(count_artificial_forests(&parse(map)), 1);
    }
}

#[test]
fn six_rotated_square_forests_test() {
    const INPUT: [&str; 2] = [
        "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#",
        "..#....
....#..
.#....#
...#...
#....#.
..#....
....#..",
    ];

    for map in INPUT {
        assert_eq!(count_artificial_forests(&parse(map)), 6);
    }
}

#[test]
fn five_rotated_square_forest_test() {
    const INPUT: &str = "#.###
.##.#
##.##
.#.#.
.##.#";

    assert_eq!(count_artificial_forests(&parse(INPUT)), 5);
}

#[test]
fn a_hundred_and_ninety_six_rotated_square_forest_test() {
    const INPUT: &str = "#######
#######
#######
#######
#######
#######
#######";

    assert_eq!(count_artificial_forests(&parse(INPUT)), 196);
}
