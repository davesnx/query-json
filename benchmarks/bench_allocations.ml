type benchmark = {
  name : string;
  budget_bytes_per_op : float;
  run : unit -> int;
}

let iterations = 10_000
let warmup_iterations = 100
let blackhole = ref 0

let json_source =
  {|{"users":[{"name":"Ada","score":10},{"name":"Grace","score":20},{"name":"Linus","score":30}],"active":true}|}

let query_source = ".users | map(.score + 1)"

let parse_json () =
  match Json.parse_string json_source with
  | Ok json ->
      json
  | Error error ->
      failwith error

let parse_query () =
  match Core.parse ~debug:false ~colorize:false query_source with
  | Ok query ->
      query
  | Error error ->
      failwith error

let json = parse_json ()
let query = parse_query ()

let score_json = function
  | `Assoc fields ->
      List.length fields
  | `List items ->
      List.length items
  | `String value ->
      String.length value
  | `Null ->
      0
  | `Bool _ | `Int _ | `Int64 _ | `Big_int _ | `Decimal _ | `Float _ ->
      1

let benchmarks =
  [
    {
      name = "jotason parse";
      budget_bytes_per_op = 2_048.;
      run = (fun () -> parse_json () |> score_json);
    };
    {
      name = "jotason write";
      budget_bytes_per_op = 896.;
      run = (fun () -> Json.to_string json |> String.length);
    };
    {
      name = "query-json parse";
      budget_bytes_per_op = 10_752.;
      run =
        (fun () ->
          parse_query () |> ignore;
          1
        );
    };
    {
      name = "query-json execute";
      budget_bytes_per_op = 4_096.;
      run =
        (fun () ->
          match
            Interpreter.execute ~colorize:false ~verbose:false query json
          with
          | Interpreter.Ok results ->
              List.length results
          | Interpreter.Error error ->
              failwith error
          | Interpreter.Halt code ->
              failwith (Printf.sprintf "query halted with exit code %d" code)
        );
    };
    {
      name = "query-json run";
      budget_bytes_per_op = 20_480.;
      run =
        (fun () ->
          match Core.run ~colorize:false query_source json with
          | Ok output ->
              String.length output
          | Error error ->
              failwith error
        );
    };
  ]

let measure benchmark =
  for _ = 1 to warmup_iterations do
    blackhole := !blackhole + benchmark.run ()
  done;
  Gc.full_major ();
  let before = Gc.allocated_bytes () in
  for _ = 1 to iterations do
    blackhole := !blackhole + benchmark.run ()
  done;
  let allocated_bytes = Gc.allocated_bytes () -. before in
  allocated_bytes /. Float.of_int iterations

let () =
  Printf.printf "Allocation benchmark (%d operations per case, OCaml %s)\n\n"
    iterations Sys.ocaml_version;
  Printf.printf "%-22s %12s %12s %8s\n" "Case" "Bytes/op" "Budget" "Status";
  Printf.printf "%s\n" (String.make 58 '-');
  let failed = ref false in
  List.iter
    (fun benchmark ->
      let bytes_per_op = measure benchmark in
      let passed = bytes_per_op <= benchmark.budget_bytes_per_op in
      if not passed then failed := true;
      Printf.printf "%-22s %12.0f %12.0f %8s\n" benchmark.name bytes_per_op
        benchmark.budget_bytes_per_op
        ( if passed then
            "PASS"
          else
            "FAIL"
        )
    )
    benchmarks;
  Printf.printf "\nBlackhole: %d\n" !blackhole;
  if !failed then begin
    Printf.eprintf "\nAllocation budget exceeded.\n";
    exit 1
  end
