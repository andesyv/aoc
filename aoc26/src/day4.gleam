import gleam/bool
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import simplifile

// Idea idea is thus:
// I want to fold the full bardcode in such a way that the unknowns overlap known variables, with the most amount of folds possible.
// After finding the optimal fold, I can defer some placeholder characters and calculate the cost
// Example:
// Barcode: o??v???y
// 1 character fold (o, v and y overlap):
// o
// ?
// ?
// v
// ?
// ?
// ?
// y
// 
// 2 character fold (v and y overlap):
// o?
// ?v
// ??
// ?y
// 
// 3 character fold (o and v overlap):
// o??
// v??
// ?y?
// 
// 4 character fold (v and y overlap):
// o??v
// ???y
//
// 5 character fold (no overlap. Minimum instruction length is 5):
// o??v?
// ??y??

type BarcodeChar {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
  Unknown
}

fn parse_line(input: String) -> List(BarcodeChar) {
  case input {
    "r" <> rest -> [Red, ..parse_line(rest)]
    "o" <> rest -> [Orange, ..parse_line(rest)]
    "y" <> rest -> [Yellow, ..parse_line(rest)]
    "g" <> rest -> [Green, ..parse_line(rest)]
    "b" <> rest -> [Blue, ..parse_line(rest)]
    "v" <> rest -> [Violet, ..parse_line(rest)]
    "?" <> rest -> [Unknown, ..parse_line(rest)]
    _ -> []
  }
}

fn barcode_to_string(barcode: List(BarcodeChar)) -> String {
  case barcode {
    [Red, ..rest] -> "r" <> barcode_to_string(rest)
    [Orange, ..rest] -> "o" <> barcode_to_string(rest)
    [Yellow, ..rest] -> "y" <> barcode_to_string(rest)
    [Green, ..rest] -> "g" <> barcode_to_string(rest)
    [Blue, ..rest] -> "b" <> barcode_to_string(rest)
    [Violet, ..rest] -> "v" <> barcode_to_string(rest)
    [Unknown, ..rest] -> "?" <> barcode_to_string(rest)
    _ -> ""
  }
}

fn row_fit(row: List(BarcodeChar)) -> Bool {
  case row {
    [] -> True
    [Unknown, ..rest] -> row_fit(rest)
    [char, ..rest] ->
      rest
      |> list.fold(True, fn(acc, x) {
        use <- bool.guard(!acc, False)

        case x {
          Unknown -> True
          _ if x == char -> True
          _ -> False
        }
      })
  }
}

fn folds_fit(folder_barcode: List(List(BarcodeChar))) -> Bool {
  use <- bool.guard(list.is_empty(folder_barcode), True)
  case folder_barcode |> list.transpose {
    [] -> True
    [row, ..rest] -> row_fit(row) && folds_fit(rest |> list.transpose)
  }
}

fn find_best_instruction(
  barcode: List(BarcodeChar),
  instruction_size: Int,
) -> Int {
  case folds_fit(barcode |> list.sized_chunk(instruction_size)) {
    True -> instruction_size
    False -> find_best_instruction(barcode, instruction_size + 1)
  }
}

fn parse(input: String) -> List(List(BarcodeChar)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(parse_line)
}

pub fn main() -> Nil {
  io.println("Hello day 4!")

  assert parse(
      "rgbrgbrgbr
?rv
o??v???y",
    )
    == [
      [Red, Green, Blue, Red, Green, Blue, Red, Green, Blue, Red],
      [Unknown, Red, Violet],
      [Orange, Unknown, Unknown, Violet, Unknown, Unknown, Unknown, Yellow],
    ]
  assert find_best_instruction(parse_line("rgbrgbrgbr"), 1) == 3
  assert find_best_instruction(parse_line("?rv"), 1) == 2
  assert find_best_instruction(parse_line("o??v???y"), 1) == 5
  assert find_best_instruction(parse_line("??bg?v??"), 1) == 4
  assert find_best_instruction(parse_line("??b?????"), 1) == 1
  assert find_best_instruction(parse_line("???"), 1) == 1

  let assert Ok(input) = simplifile.read("./inputs/4.txt")
    as "Failed to read file"
  let input = input |> parse
  let count_of_required_instructions =
    input
    |> list.map(fn(barcode) { find_best_instruction(barcode, 1) })
    |> list.fold(0, int.add)
  io.println(
    "Sum of required instructions: "
    <> count_of_required_instructions |> int.to_string,
  )
  let long_example_input =
    "rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r"
  assert find_best_instruction(long_example_input |> parse |> list.flatten, 1)
    == 16

  io.println(
    "Joining all barcode lines into one huge one instead yields an instruction cost of: "
    <> find_best_instruction(input |> list.flatten, 1) |> int.to_string,
  )
}
