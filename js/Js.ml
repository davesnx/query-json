let run query input =
  match Json.parse_string input with
  | Ok json ->
      Core.run ~debug:false ~colorize:false ~raw:false ~summarize:false query
        json
  | Error err ->
      Error
        (Query_error.json_error ~colorize:false ~message:err.message
           ?input:err.input ?start_pos:err.start_pos ?end_pos:err.end_pos ())

let () =
  Js_of_ocaml.Js.export "query-json"
    (object%js
       val run = Js_of_ocaml.Js.wrap_callback run
    end)
