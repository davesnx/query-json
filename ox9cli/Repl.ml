open Mosaic_mlx
module Length_percentage = Toffee.Style.Length_percentage
type completion_item =
  | Key of {
  key: string ;
  value_type: Language.applicable_to } 
  | Index of {
  index: int ;
  value_type: Language.applicable_to } 
  | Function of Language.function_info 
type focus =
  | Filter_focus 
  | Result_focus 
type model =
  {
  query: string ;
  input_key: int ;
  json: Json.t ;
  path: string ;
  result: (string, string) result ;
  last_valid_type: string ;
  completions: completion_item list ;
  completion_index: int ;
  completion_scroll_offset: int ;
  focus: focus ;
  result_scroll: int ;
  width: int [@warning "-69"];
  height: int [@warning "-69"]}
type msg =
  | Input_changed of string 
  | Apply_completion 
  | Next_completion 
  | Prev_completion 
  | Switch_focus 
  | Scroll_result_down 
  | Scroll_result_up 
  | Copy 
  | Clear_filter 
  | Resize of int * int 
  | Quit 
let max_visible_completions = 15
module Json_path =
  struct
    type segment =
      | Field of string 
      | Idx of int 
    let rec segments_of_ast acc =
      function
      | Ast.Identity -> acc
      | Ast.Key k -> (Field k) :: acc
      | Ast.Index (i::[]) -> (Idx i) :: acc
      | Ast.Index _ -> acc
      | Ast.Pipe (left, right) ->
          segments_of_ast (segments_of_ast acc right) left
      | Ast.Optional inner -> segments_of_ast acc inner
      | _ -> acc
    let parse query =
      let q =
        let len = String.length query in
        if (len > 0) && ((query.[len - 1]) = '.')
        then String.sub query 0 (len - 1)
        else query in
      match Core.parse ~debug:false ~colorize:false q with
      | Ok ast -> segments_of_ast [] ast
      | Error _ -> []
    let rec traverse json path =
      match (json, path) with
      | (json, []) -> (json, [])
      | (`Assoc obj, (Field k)::rest) ->
          (match List.assoc_opt k obj with
           | Some v -> traverse v rest
           | None -> (json, path))
      | (`List lst, (Idx i)::rest) ->
          (match List.nth_opt lst i with
           | Some v -> traverse v rest
           | None -> (json, path))
      | (`List lst, (Field k)::rest) ->
          (match List.find_map
                   (function
                    | `Assoc obj when List.mem_assoc k obj ->
                        List.assoc_opt k obj
                    | _ -> None) lst
           with
           | Some v -> traverse v rest
           | None -> (json, path))
      | _ -> (json, path)
    let completions_at json =
      match json with
      | `Assoc obj ->
          List.map
            (fun (k, v) ->
               Key
                 {
                   key = k;
                   value_type =
                     (Language.applicable_of_json_type (Json.type_of v))
                 }) obj
      | `List items ->
          let indices =
            List.mapi
              (fun i v ->
                 Index
                   {
                     index = i;
                     value_type =
                       (Language.applicable_of_json_type (Json.type_of v))
                   }) items in
          let all_keys =
            (((items |>
                 (List.filter_map
                    (function | `Assoc obj -> Some obj | _ -> None)))
                |> (List.concat_map (List.map fst)))
               |> (List.sort_uniq String.compare))
              |>
              (List.map (fun k -> Key { key = k; value_type = Language.Any })) in
          indices @ all_keys
      | _ -> []
  end
type partial_type =
  | Typing_key 
  | Typing_function 
type query_state =
  {
  base_expression: string ;
  current_partial: string ;
  partial_type: partial_type }
let parse_query_state (query : string) : query_state=
  let trimmed = String.trim query in
  if (String.length trimmed) = 0
  then
    { base_expression = "."; current_partial = ""; partial_type = Typing_key
    }
  else
    (let last_dot = String.rindex_opt trimmed '.' in
     let last_pipe = String.rindex_opt trimmed '|' in
     let last_bracket = String.rindex_opt trimmed ']' in
     let last_delim =
       match (last_dot, last_pipe, last_bracket) with
       | (Some d, Some p, Some b) ->
           let max_idx = max d (max p b) in
           if max_idx = b
           then Some (b, `Bracket)
           else if max_idx = p then Some (p, `Pipe) else Some (d, `Dot)
       | (Some d, Some p, None) ->
           if p > d then Some (p, `Pipe) else Some (d, `Dot)
       | (Some d, None, Some b) ->
           if b > d then Some (b, `Bracket) else Some (d, `Dot)
       | (None, Some p, Some b) ->
           if b > p then Some (b, `Bracket) else Some (p, `Pipe)
       | (Some d, None, None) -> Some (d, `Dot)
       | (None, Some p, None) -> Some (p, `Pipe)
       | (None, None, Some b) -> Some (b, `Bracket)
       | (None, None, None) -> None in
     match last_delim with
     | None ->
         {
           base_expression = ".";
           current_partial = trimmed;
           partial_type = Typing_function
         }
     | Some (idx, `Pipe) ->
         let base = String.trim (String.sub trimmed 0 idx) in
         let partial =
           if (idx + 1) < (String.length trimmed)
           then
             String.trim
               (String.sub trimmed (idx + 1)
                  (((String.length trimmed) - idx) - 1))
           else "" in
         {
           base_expression = (if (String.length base) = 0 then "." else base);
           current_partial = partial;
           partial_type = Typing_function
         }
     | Some (idx, `Bracket) ->
         {
           base_expression = (String.sub trimmed 0 (idx + 1));
           current_partial = "";
           partial_type = Typing_key
         }
     | Some (idx, `Dot) ->
         let base = String.sub trimmed 0 (idx + 1) in
         let partial =
           if (idx + 1) < (String.length trimmed)
           then
             String.sub trimmed (idx + 1)
               (((String.length trimmed) - idx) - 1)
           else "" in
         {
           base_expression = base;
           current_partial = partial;
           partial_type = Typing_key
         })
let filter_completions (items : completion_item list) (partial : string) :
  completion_item list=
  if (String.length partial) = 0
  then items
  else
    (let partial_lower = String.lowercase_ascii partial in
     let starts_with s =
       ((String.length s) >= (String.length partial_lower)) &&
         ((String.sub (String.lowercase_ascii s) 0
             (String.length partial_lower))
            = partial_lower) in
     let filtered =
       List.filter
         (fun item ->
            match item with
            | Key { key;_} -> starts_with key
            | Index { index;_} -> starts_with (Int.to_string index)
            | Function f -> starts_with f.name) items in
     if (List.length filtered) = 0 then items else filtered)
let evaluate_query (query : string) (json : Json.t) :
  (string, string) result=
  if (String.length (String.trim query)) = 0
  then Ok ""
  else
    Core.run ~debug:false ~colorize:false ~verbose:false ~raw:false query
      json
let get_input_type (base_expression : string) (json : Json.t) :
  string option=
  let query =
    if (String.length base_expression) = 0
    then ". | type"
    else base_expression ^ " | type" in
  match Core.run ~debug:false ~colorize:false ~verbose:false ~raw:false query
          json
  with
  | Ok t ->
      let t = String.trim t in
      if ((String.length t) >= 2) && ((t.[0]) = '"')
      then Some (String.sub t 1 ((String.length t) - 2))
      else Some t
  | Error _ -> None
let get_functions_for_type (type_name : string) : completion_item list=
  let functions = Language.functions_for_type type_name in
  if (List.length functions) = 0
  then (Language.all_functions ()) |> (List.map (fun f -> Function f))
  else List.map (fun f -> Function f) functions
let identity_completion = Key { key = ""; value_type = Language.Any }
let get_completions_for_query query json =
  let path = Json_path.parse query in
  let (node, _) = Json_path.traverse json path in identity_completion ::
    (Json_path.completions_at node)
let update_completions model =
  let state = parse_query_state model.query in
  let input_type =
    match get_input_type state.base_expression model.json with
    | Some t -> t
    | None -> model.last_valid_type in
  let functions = get_functions_for_type input_type in
  let candidates =
    match state.partial_type with
    | Typing_key ->
        let keys = get_completions_for_query state.base_expression model.json in
        keys @ functions
    | Typing_function -> functions in
  let completions = filter_completions candidates state.current_partial in
  {
    model with
    completions;
    completion_index = 0;
    completion_scroll_offset = 0
  }
let ends_with_bracket s =
  let len = String.length s in (len > 0) && ((s.[len - 1]) = ']')
let apply_completion (model : model) : model=
  if (List.length model.completions) <= 0
  then model
  else
    (let completion = List.nth model.completions model.completion_index in
     let state = parse_query_state model.query in
     let new_query =
       match (state.partial_type, completion) with
       | (Typing_key, Key { key;_}) ->
           if ends_with_bracket state.base_expression
           then state.base_expression ^ ("." ^ key)
           else state.base_expression ^ key
       | (Typing_key, Index { index;_}) ->
           let base =
             let len = String.length state.base_expression in
             if (len > 0) && (((state.base_expression).[len - 1]) = '.')
             then String.sub state.base_expression 0 (len - 1)
             else state.base_expression in
           base ^ ("[" ^ ((Int.to_string index) ^ "]"))
       | (Typing_key, Function f) ->
           let insert = Option.value f.insert_text ~default:(f.name) in
           let base =
             if (String.length state.current_partial) > 0
             then
               let len = String.length state.base_expression in
               (if (len > 0) && (((state.base_expression).[len - 1]) = '.')
                then String.sub state.base_expression 0 (len - 1)
                else state.base_expression)
             else state.base_expression in
           base ^ (" | " ^ insert)
       | (Typing_function, Function f) ->
           let insert = Option.value f.insert_text ~default:(f.name) in
           state.base_expression ^ (" | " ^ insert)
       | (Typing_function, Key _) -> model.query
       | (Typing_function, Index _) -> model.query in
     let result = evaluate_query new_query model.json in
     { model with query = new_query; result } |> update_completions)
let update msg model =
  match msg with
  | Input_changed new_query ->
      let result = evaluate_query new_query model.json in
      let last_valid_type =
        match result with
        | Ok _ ->
            (match get_input_type new_query model.json with
             | Some t -> t
             | None -> model.last_valid_type)
        | Error _ -> model.last_valid_type in
      let model =
        {
          model with
          query = new_query;
          result;
          last_valid_type;
          result_scroll = 0
        } |> update_completions in
      (model, Cmd.none)
  | Apply_completion -> ((apply_completion model), Cmd.none)
  | Next_completion ->
      let total = List.length model.completions in
      let new_index =
        if (model.completion_index + 1) >= total
        then 0
        else model.completion_index + 1 in
      let new_offset =
        if new_index = 0
        then 0
        else
          if
            new_index >=
              (model.completion_scroll_offset + max_visible_completions)
          then (new_index - max_visible_completions) + 1
          else model.completion_scroll_offset in
      ({
         model with
         completion_index = new_index;
         completion_scroll_offset = new_offset
       }, Cmd.none)
  | Prev_completion ->
      let total = List.length model.completions in
      let new_index =
        if (model.completion_index - 1) < 0
        then max 0 (total - 1)
        else model.completion_index - 1 in
      let new_offset =
        if (model.completion_index = 0) && (new_index = (total - 1))
        then max 0 (total - max_visible_completions)
        else
          if new_index < model.completion_scroll_offset
          then new_index
          else model.completion_scroll_offset in
      ({
         model with
         completion_index = new_index;
         completion_scroll_offset = new_offset
       }, Cmd.none)
  | Switch_focus ->
      let new_focus =
        match model.focus with
        | Filter_focus -> Result_focus
        | Result_focus -> Filter_focus in
      ({ model with focus = new_focus; input_key = (model.input_key + 1) },
        Cmd.none)
  | Scroll_result_down ->
      ({ model with result_scroll = (model.result_scroll + 1) }, Cmd.none)
  | Scroll_result_up ->
      ({ model with result_scroll = (max 0 (model.result_scroll - 1)) },
        Cmd.none)
  | Copy ->
      (match model.focus with
       | Filter_focus ->
           (model, (Cmd.static_print ("Query: " ^ model.query)))
       | Result_focus ->
           let text = match model.result with | Ok s -> s | Error e -> e in
           (model, (Cmd.static_print ("Result: " ^ text))))
  | Clear_filter ->
      let new_query = "." in
      let result = evaluate_query new_query model.json in
      let model =
        { model with query = new_query; result; result_scroll = 0 } |>
          update_completions in
      (model, Cmd.none)
  | Resize (w, h) -> ({ model with width = w; height = h }, Cmd.none)
  | Quit -> (model, Cmd.quit)
let bg_primary = Ansi.Color.of_rgb 22 22 30
let bg_secondary = Ansi.Color.of_rgb 30 30 42
let bg_accent = Ansi.Color.of_rgb 40 40 55
let border_color = Ansi.Color.of_rgb 60 60 80
let border_focused = Ansi.Color.of_rgb 137 180 250
let text_primary = Ansi.Color.of_rgb 205 214 244
let text_muted = Ansi.Color.of_rgb 108 112 134
let text_accent = Ansi.Color.of_rgb 137 180 250
let _text_success = Ansi.Color.of_rgb 166 227 161
let text_error = Ansi.Color.of_rgb 243 139 168
let _text_warning = Ansi.Color.of_rgb 249 226 175
let text_type = Ansi.Color.of_rgb 203 166 247
let style_primary = Ansi.Style.make ~fg:text_primary ()
let style_muted = Ansi.Style.make ~fg:text_muted ()
let style_accent = Ansi.Style.make ~fg:text_accent ()
let style_accent_bold = Ansi.Style.make ~fg:text_accent ~bold:true ()
let style_error = Ansi.Style.make ~fg:text_error ()
let _style_success = Ansi.Style.make ~fg:text_primary ()
let style_type = Ansi.Style.make ~fg:text_type ~italic:true ()
let hpad n =
  {
    Toffee.Geometry.Rect.top = Length_percentage.zero;
    right = (Length_percentage.px (Float.of_int n));
    bottom = Length_percentage.zero;
    left = (Length_percentage.px (Float.of_int n))
  }
let completion_item ~is_selected ~item ~children:_ () =
  let background = if is_selected then bg_accent else bg_secondary in
  let fg = if is_selected then text_accent else text_primary in
  let fg_style = Ansi.Style.make ~fg () in
  let items =
    match item with
    | Key { key; value_type } ->
        let key_text = "." ^ key in
        let type_text = Language.type_name_of_applicable value_type in
        ((fragment ()
            ~children:[((text () ~children:[key_text] ~style:fg_style)
                      [@JSX ]);
                      ((text () ~children:[type_text] ~style:style_type)
                      [@JSX ])])
          [@JSX ])
    | Index { index; value_type } ->
        let index_text = ".[" ^ ((Int.to_string index) ^ "]") in
        let type_text = Language.type_name_of_applicable value_type in
        ((fragment ()
            ~children:[((text () ~children:[index_text] ~style:fg_style)
                      [@JSX ]);
                      ((text () ~children:[type_text] ~style:style_type)
                      [@JSX ])])
          [@JSX ])
    | Function f ->
        let name_text = "| " ^ f.name in
        ((fragment ()
            ~children:[((text () ~children:[name_text] ~style:fg_style)
                      [@JSX ]);
                      ((text () ~children:["function"] ~style:style_muted)
                      [@JSX ])])
          [@JSX ]) in
  ((box () ~children:[items] ~background ~padding:(hpad 1)
      ~flex_direction:Row ~justify_content:Space_between
      ~size:{ width = (pct 100); height = (px 1) })
    [@JSX ])
let function_detail ~info:(info : Language.function_info) () =
  let example_text =
    match info.example with
    | Some ex ->
        Some
          ((box ()
              ~children:[((fragment ()
                             ~children:[((text () ~children:["example:"]
                                            ~style:style_muted)
                                       [@JSX ]);
                                       ((box ()
                                           ~children:[((text ()
                                                          ~children:[ex]
                                                          ~style:style_accent)
                                                     [@JSX ])]
                                           ~background:bg_accent
                                           ~padding:(hpad 1))
                                       [@JSX ])])
                        [@JSX ])] ~flex_direction:Column ~gap:(gap 0))
          [@JSX ])
    | None -> None in
  let info_items =
    List.filter_map Fun.id
      [Some
         ((box ()
             ~children:[((fragment ()
                            ~children:[((text () ~children:[info.name]
                                           ~style:style_accent)
                                      [@JSX ]);
                                      ((text () ~children:["-"]
                                          ~style:style_muted)
                                      [@JSX ]);
                                      ((text () ~children:[info.description]
                                          ~style:style_primary)
                                      [@JSX ])])
                       [@JSX ])] ~flex_direction:Row ~gap:(gap 1))
         [@JSX ]);
      example_text] in
  ((box () ~children:[fragment ~children:info_items ()] ~border:true
      ~border_color:border_focused ~background:bg_secondary
      ~padding:(padding 1) ~flex_direction:Column ~gap:(gap 1)
      ~title:" Function Info " ~title_alignment:`Left)
    [@JSX ])
let completions ~model ~children:_ () =
  if (List.length model.completions) = 0
  then Mosaic.empty
  else
    (let single_function =
       match model.completions with | (Function f)::[] -> Some f | _ -> None in
     match single_function with
     | Some info -> function_detail ~info ()
     | None ->
         let start_idx = model.completion_scroll_offset in
         let visible_completions =
           (model.completions |> (List.mapi (fun i item -> (i, item)))) |>
             (List.filteri
                (fun i _ ->
                   (i >= start_idx) &&
                     (i < (start_idx + max_visible_completions)))) in
         let items =
           (visible_completions |>
              (List.map
                 (fun (i, item) ->
                    let is_selected = i = model.completion_index in
                    ((completion_item () ~children:[] ~is_selected ~item)
                      [@JSX ]))))
             |> (fun children -> fragment ~children ()) in
         ((box ()
             ~children:[((scroll_box () ~children:[items] ~scroll_y:true
                            ~flex_grow:1.
                            ~size:{ width = (pct 100); height = auto })
                       [@JSX ])] ~border:true ~border_color
             ~background:bg_secondary ~title:" Completions "
             ~title_alignment:`Left
             ~max_size:{ width = auto; height = (pct 100) }
             ~flex_direction:Column)
           [@JSX ]))
let header ~model ~children:_ () =
  ((box ()
      ~children:[((fragment ()
                     ~children:[((box ()
                                    ~children:[((fragment ()
                                                   ~children:[((text ()
                                                                  ~children:
                                                                  ["query-json "]
                                                                  ~style:style_accent_bold)
                                                             [@JSX ]);
                                                             ((text ()
                                                                 ~children:
                                                                 ["R"]
                                                                 ~style:style_accent_bold)
                                                             [@JSX ]);
                                                             ((text ()
                                                                 ~children:
                                                                 ["ead-"]
                                                                 ~style:style_accent)
                                                             [@JSX ]);
                                                             ((text ()
                                                                 ~children:
                                                                 ["E"]
                                                                 ~style:style_accent_bold)
                                                             [@JSX ]);
                                                             ((text ()
                                                                 ~children:
                                                                 ["val-"]
                                                                 ~style:style_accent)
                                                             [@JSX ]);
                                                             ((text ()
                                                                 ~children:
                                                                 ["P"]
                                                                 ~style:style_accent_bold)
                                                             [@JSX ]);
                                                             ((text ()
                                                                 ~children:
                                                                 ["rint-"]
                                                                 ~style:style_accent)
                                                             [@JSX ]);
                                                             ((text ()
                                                                 ~children:
                                                                 ["L"]
                                                                 ~style:style_accent_bold)
                                                             [@JSX ]);
                                                             ((text ()
                                                                 ~children:
                                                                 ["oop"]
                                                                 ~style:style_accent)
                                                             [@JSX ])])
                                              [@JSX ])] ~padding:(padding 1)
                                    ~background:bg_secondary
                                    ~flex_direction:Row ~align_items:Center
                                    ~size:{ width = auto; height = auto })
                               [@JSX ]);
                               ((box ()
                                   ~children:[((text ()
                                                  ~children:[model.path]
                                                  ~style:style_muted)
                                             [@JSX ])] ~padding:(padding 1)
                                   ~background:bg_secondary
                                   ~flex_direction:Row ~align_items:Center
                                   ~size:{ width = auto; height = auto })
                               [@JSX ])])
                [@JSX ])] ~padding:(padding 0) ~background:bg_secondary
      ~flex_direction:Row ~justify_content:Space_between ~align_items:Center
      ~size:{ width = (pct 100); height = auto })
  [@JSX ])
let make_textarea_key_handler model ev =
  let open Mosaic_ui.Event.Key in
    let data = data ev in
    let has_completions = (List.length model.completions) > 1 in
    match data.key with
    | Up when has_completions -> (prevent_default ev; Some Prev_completion)
    | Down when has_completions -> (prevent_default ev; Some Next_completion)
    | Enter when has_completions && (not (data.modifier).ctrl) ->
        (prevent_default ev; Some Apply_completion)
    | _ -> None
let main_content ~model ~children:_ () =
  let filter_border =
    match model.focus with
    | Filter_focus -> border_focused
    | Result_focus -> border_color in
  let result_border =
    match model.focus with
    | Result_focus -> border_focused
    | Filter_focus -> border_color in
  let result_content =
    match model.result with
    | Ok result when (String.length result) > 0 ->
        ((code () ~children:[result] ~wrap:`Word)[@JSX ])
    | Ok _ ->
        ((text () ~children:["(empty result)"] ~wrap:`Word ~style:style_muted)
        [@JSX ])
    | Error err -> ((text () ~children:[err] ~wrap:`Word ~style:style_error)
        [@JSX ]) in
  ((box ()
      ~children:[((fragment ()
                     ~children:[((box ()
                                    ~children:[((fragment ()
                                                   ~children:[((textarea ()
                                                                  ~children:[]
                                                                  ~key:(
                                                                  Int.to_string
                                                                    model.input_key)
                                                                  ~autofocus:(
                                                                  model.focus
                                                                    =
                                                                    Filter_focus)
                                                                  ~value:(
                                                                  model.query)
                                                                  ~background_color:bg_primary
                                                                  ~text_color:text_primary
                                                                  ~focused_background_color:bg_secondary
                                                                  ~focused_text_color:text_accent
                                                                  ~placeholder:"Enter query (e.g., .user.name)"
                                                                  ~wrap:`None
                                                                  ~on_input:(
                                                                  fun s ->
                                                                    Some
                                                                    (Input_changed
                                                                    s))
                                                                  ~on_key:(
                                                                  make_textarea_key_handler
                                                                    model)
                                                                  ~size:
                                                                  {
                                                                    width =
                                                                    (pct 100);
                                                                    height =
                                                                    (px 3)
                                                                  })
                                                             [@JSX ]);
                                                             ((fragment ()
                                                                 ~children:
                                                                 [((completions
                                                                    ()
                                                                    ~children:[]
                                                                    ~model)
                                                                 [@JSX ])])
                                                             [@JSX ])])
                                              [@JSX ])]
                                    ~flex_direction:Column
                                    ~flex_basis:(pct 50) ~flex_shrink:0.
                                    ~border:true ~border_color:filter_border
                                    ~title:" Filter " ~title_alignment:`Left
                                    ~padding:(padding 1))
                               [@JSX ]);
                               ((box ()
                                   ~children:[((scroll_box ()
                                                  ~children:[result_content]
                                                  ~scroll_y:true
                                                  ~flex_grow:1.
                                                  ~size:{
                                                          width = (pct 100);
                                                          height = auto
                                                        })
                                             [@JSX ])] ~flex_direction:Column
                                   ~flex_basis:(pct 50) ~flex_grow:0.
                                   ~flex_shrink:1. ~border:true
                                   ~border_color:result_border
                                   ~title:" Result " ~title_alignment:`Left
                                   ~padding:(padding 1))
                               [@JSX ])])
                [@JSX ])] ~flex_direction:Row ~flex_grow:1.
      ~size:{ width = (pct 100); height = auto })
    [@JSX ])
let footer ~model ~children:_ () =
  let copy_label =
    match model.focus with
    | Filter_focus -> "copy query"
    | Result_focus -> "copy result" in
  let filter_hints =
    ((box ()
        ~children:[((fragment ()
                       ~children:[((text () ~children:["Enter"]
                                      ~style:style_muted)
                                 [@JSX ]);
                                 ((text () ~children:["complete"]
                                     ~style:style_primary)
                                 [@JSX ]);
                                 ((text ()
                                     ~children:["\226\134\145\226\134\147"]
                                     ~style:style_muted)
                                 [@JSX ]);
                                 ((text () ~children:["navigate"]
                                     ~style:style_primary)
                                 [@JSX ]);
                                 ((text () ~children:["Ctrl+L"]
                                     ~style:style_muted)
                                 [@JSX ]);
                                 ((text () ~children:["clear"]
                                     ~style:style_primary)
                                 [@JSX ]);
                                 ((text () ~children:["Tab"]
                                     ~style:style_muted)
                                 [@JSX ]);
                                 ((text () ~children:["\226\134\146 result"]
                                     ~style:style_primary)
                                 [@JSX ]);
                                 ((text () ~children:["Ctrl+\226\134\181"]
                                     ~style:style_muted)
                                 [@JSX ]);
                                 ((text () ~children:["newline"]
                                     ~style:style_primary)
                                 [@JSX ])])
                  [@JSX ])] ~flex_direction:Row ~gap:(gap 2))
    [@JSX ]) in
  let result_hints =
    ((box ()
        ~children:[((fragment ()
                       ~children:[((text ()
                                      ~children:["j/k \226\134\145\226\134\147"]
                                      ~style:style_muted)
                                 [@JSX ]);
                                 ((text () ~children:["scroll"]
                                     ~style:style_primary)
                                 [@JSX ]);
                                 ((text () ~children:["Tab"]
                                     ~style:style_muted)
                                 [@JSX ]);
                                 ((text () ~children:["\226\134\146 filter"]
                                     ~style:style_primary)
                                 [@JSX ])])
                  [@JSX ])] ~flex_direction:Row ~gap:(gap 2))
    [@JSX ]) in
  let hints =
    match model.focus with
    | Filter_focus -> filter_hints
    | Result_focus -> result_hints in
  ((box ()
      ~children:[((fragment ()
                     ~children:[hints;
                               ((box ()
                                   ~children:[((fragment ()
                                                  ~children:[((text ()
                                                                 ~children:
                                                                 ["Ctrl+Y"]
                                                                 ~style:style_muted)
                                                            [@JSX ]);
                                                            ((text ()
                                                                ~children:
                                                                [copy_label]
                                                                ~style:style_primary)
                                                            [@JSX ]);
                                                            ((text ()
                                                                ~children:
                                                                ["Ctrl+C"]
                                                                ~style:style_muted)
                                                            [@JSX ]);
                                                            ((text ()
                                                                ~children:
                                                                ["quit"]
                                                                ~style:style_primary)
                                                            [@JSX ])])
                                             [@JSX ])] ~flex_direction:Row
                                   ~gap:(gap 2))
                               [@JSX ])])
                [@JSX ])] ~padding:(padding 1) ~background:bg_secondary
      ~size:{ width = (pct 100); height = auto } ~flex_direction:Row
      ~gap:(gap 2) ~justify_content:Space_between)
    [@JSX ])
let view (model : model) =
  ((box ()
      ~children:[((fragment ()
                     ~children:[((header () ~children:[] ~model)
                               [@JSX ]);
                               ((main_content () ~children:[] ~model)
                               [@JSX ]);
                               ((footer () ~children:[] ~model)
                               [@JSX ])])
                [@JSX ])] ~background:bg_primary ~flex_direction:Column
      ~size:{ width = (pct 100); height = (pct 100) })
  [@JSX ])
let subscriptions model =
  Sub.batch
    [Sub.on_resize (fun ~width ~height -> Resize (width, height));
    Sub.on_key
      (fun key ->
         let open Mosaic_ui.Event.Key in
           let event = data key in
           match event.key with
           | Escape -> Some Quit
           | Tab -> Some Switch_focus
           | Char c when
               (Uchar.equal c (Uchar.of_char 'y')) && (event.modifier).ctrl
               -> Some Copy
           | Char c when
               (Uchar.equal c (Uchar.of_char 'L')) && (event.modifier).ctrl
               -> Some Clear_filter
           | _ ->
               (match model.focus with
                | Filter_focus -> None
                | Result_focus ->
                    (match event.key with
                     | Up -> Some Scroll_result_up
                     | Down -> Some Scroll_result_down
                     | Char c when Uchar.equal c (Uchar.of_char 'k') ->
                         Some Scroll_result_up
                     | Char c when Uchar.equal c (Uchar.of_char 'j') ->
                         Some Scroll_result_down
                     | Char c when Uchar.equal c (Uchar.of_char 'y') ->
                         Some Copy
                     | _ -> None)))]
let make ~json:(json : Json.t) ~path:(path : string) ~query:(query : string)
  =
  let init () =
    let result = evaluate_query query json in
    let initial_type =
      match get_input_type query json with | Some t -> t | None -> "any" in
    let model =
      {
        query;
        input_key = 0;
        json;
        path;
        result;
        last_valid_type = initial_type;
        completions = [];
        completion_index = 0;
        completion_scroll_offset = 0;
        focus = Filter_focus;
        result_scroll = 0;
        width = 80;
        height = 24
      } in
    ((update_completions model), Cmd.none) in
  run { init; update; view; subscriptions }
