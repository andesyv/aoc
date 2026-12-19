import gleam/int
import gleam/io
import gleam/list
import gleam/option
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

fn find_next_best(left: String, rest: List(String)) -> option.Option(String) {
  let mapped =
    rest
    |> list.filter_map(fn(x) {
      use distance <- result.try(pattern_distance(left, x))
      Ok(#(distance, x))
    })
    |> list.max(fn(a, b) { int.compare(a.0, b.0) })
  case mapped {
    Ok(result) -> {
      let #(_, next) = result
      option.Some(next)
    }
    _ -> option.None
  }
}

fn optimize_sub_program(program: List(String)) -> List(String) {
  case program {
    [x] -> [x]
    [first, ..rest] -> {
      // Initially, the most optimal program is just repeating the same waypoint
      let #(sorted, rest) = rest |> list.partition(fn(x) { first == x })

      // Afterwards, we find the next best one and start anew
      let rest = case find_next_best(first, rest) {
        option.Some(next) ->
          optimize_sub_program([next, ..rest]) |> list.drop(1)
        option.None -> rest
      }

      list.append([first, ..sorted], rest)
    }
    _ -> []
  }
}

fn optimize_program(program: String) -> String {
  let assert [_, ..program] =
    optimize_sub_program(["r", ..string.to_graphemes(program)])
  program |> string.join("")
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

  assert optimize_program("rybryb") == "rrbbyy"
  assert optimize_program("vrvbvg") == "rvvvbg"
  assert follow_program(optimize_program("groovyyoyo"), "r") == 55
  assert follow_program(optimize_program("roygbvroygbvroygbv"), "r") == 103

  io.println(
    "Following the input program if the program was properly optimized causes the robot to travel a distance of "
    <> int.to_string(follow_program(optimize_program(program), "r")),
  )
}
