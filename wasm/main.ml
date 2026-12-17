let () =
  match Sys.argv with
  | [| _; query; json |] -> (
      match Core.run ~colorize:false query (Json.from_string json) with
      | Ok output ->
          print_endline output
      | Error error ->
          prerr_endline error;
          exit 1
    )
  | _ ->
      prerr_endline "usage: query-json QUERY JSON";
      exit 2
