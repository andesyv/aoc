import gleam/int
import gleam/io
import gleam/order
import gleam/result
import gleam/string
import simplifile

fn position(haystack: String, needle: String) -> Result(Int, Nil) {
  use #(char, rest) <- result.try(haystack |> string.pop_grapheme)
  case char == needle {
    True -> Ok(0)
    False -> {
      use pos <- result.try(position(rest, needle))
      Ok(1 + pos)
    }
  }
}

// Repeated twice so I can jump past to the next iteration once
const pattern: String = "roygbvroygbv"

fn pattern_distance(a: String, b: String) -> Result(Int, Nil) {
  use base <- result.try(pattern |> position(a))
  use target <- result.try(pattern |> position(b))
  case int.compare(target, base) {
    order.Lt -> pattern |> string.drop_start(base) |> position(b)
    order.Eq -> Ok(6)
    order.Gt -> Ok(target - base)
  }
}

fn follow_program(program: String, position: String) -> Int {
  case program |> string.pop_grapheme {
    Ok(#(target, rest)) -> {
      // io.println("Target: " <> target <> ", rest: " <> rest)
      let assert Ok(dist) = pattern_distance(position, target)
      dist + follow_program(rest, target)
    }
    _ -> 0
  }
}

fn trim_program(program: String) -> String {
  case string.pop_grapheme(program) {
    Ok(#(maybe_position, rest)) ->
      case string.contains("roygbv", maybe_position) {
        True -> maybe_position <> trim_program(rest)
        False -> trim_program(rest)
      }
    Error(Nil) -> ""
  }
}

pub fn main() -> Nil {
  io.println("Hello day 2!")

  assert pattern_distance("r", "g") == Ok(3)
  assert pattern_distance("o", "b") == Ok(3)
  assert pattern_distance("g", "o") == Ok(4)
  assert pattern_distance("r", "r") == Ok(6)
  assert pattern_distance("o", "o") == Ok(6)
  assert pattern_distance("y", "o") == Ok(5)
  assert pattern_distance("r", "o") == Ok(1)
  assert pattern_distance("o", "r") == Ok(5)

  assert follow_program("obbvb", "r") == 16
  assert follow_program("roygbv", "r") == 11
  assert follow_program("vbgyor", "r") == 30
  assert follow_program("vvvvvv", "r") == 35

  let assert Ok(input) = simplifile.read("./inputs/2.txt")
    as "Failed to read file"
  let program = trim_program(input)
  io.println(
    "Following the input program causes the robot to travel a distance of "
    <> int.to_string(follow_program(program, "r")),
  )

  Nil
}
// For part 2: For each traversed waypoint, rearrange the program to take the furthest distance:
// This means in practice, among the remaining letters, find the one which yields a distance of 6 (or the last visited waypoint).
// If that one doesn't exists, go down the list. Likely the cheapest solution is to just take the waypoint pattern in reverse and
// count the distance to the last visited waypoint.
