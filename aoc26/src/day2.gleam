import gleam/int
import gleam/io
import gleam/list
import gleam/string
import simplifile

fn get_next_waypoint(next_waypoints: String) -> #(String, String) {
  case string.pop_grapheme(next_waypoints) {
    Ok(split) -> split
    Error(Nil) -> #("o", "ygbvr")
  }
}

fn follow_program(program: String, next_waypoints: String) -> Int {
  let #(next_waypoint, next_waypoints) = get_next_waypoint(next_waypoints)
  case string.pop_grapheme(program) {
    Error(Nil) -> 0
    Ok(#(target_waypoint, program)) -> {
      let next_instruction = case next_waypoint == target_waypoint {
        True -> program
        False -> target_waypoint <> program
      }
      1 + follow_program(next_instruction, next_waypoints)
    }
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

  let example_inputs = ["obbvb", "roygbv", "vbgyor", "vvvvvv"]
  // let example_inputs = ["roygbv"]
  example_inputs
  |> list.map(fn(program) {
    let program = trim_program(program)
    io.println(
      "Following the example program \""
      <> program
      <> "\", costs a travel of "
      <> int.to_string(follow_program(program, "")),
    )
  })

  let assert Ok(input) = simplifile.read("./inputs/2.txt")
    as "Failed to read file"
  let program = trim_program(input)
  io.println(
    "Following the input program causes the robot to travel a distance of "
    <> int.to_string(follow_program(program, "")),
  )

  Nil
}
