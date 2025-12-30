include Mosaic_tea

let px = Vnode.px
let pct = Vnode.pct
let size = Vnode.size
let gap = Vnode.gap
let auto = Vnode.auto
let padding = Vnode.padding
let margin = Vnode.margin
let inset = Vnode.inset
let render = Vnode.render
let print = Vnode.print
let map_handlers = Vnode.map_handlers
let null = Vnode.null
let raw = Vnode.raw
let fragment ~children () = Vnode.fragment children

let box ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?background ?border ?border_sides ?border_style ?border_color
    ?focused_border_color ?should_fill ?custom_border_chars ?title
    ?title_alignment ?(children = []) () =
  Vnode.box ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?background ?border ?border_sides ?border_style ?border_color
    ?focused_border_color ?should_fill ?custom_border_chars ?title
    ?title_alignment children

let scroll_box ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?background ?scroll_x ?scroll_y ?scroll_acceleration
    ?sticky_scroll ?sticky_start ?viewport_culling ?autofocus ?on_scroll
    ?(children = []) () =
  Vnode.scroll_box ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse
    ?on_key ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width
    ?inset ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap
    ?align_items ?align_self ?align_content ?justify_items ?justify_self
    ?justify_content ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink
    ?flex_basis ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?background ?scroll_x ?scroll_y ?scroll_acceleration
    ?sticky_scroll ?sticky_start ?viewport_culling ?autofocus ?on_scroll
    children

let text ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?style ?wrap_mode ?tab_indicator ?tab_indicator_color
    ?selection_bg ?selection_fg ?selectable ?(children = []) () =
  Vnode.text ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?text_style:style ?wrap_mode ?tab_indicator
    ?tab_indicator_color ?selection_bg ?selection_fg ?selectable
    (String.concat "" children)

let code ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?filetype ?languages ?theme ?conceal ?draw_unstyled_text
    ?wrap_mode ?tab_width ?tab_indicator ?tab_indicator_color ?selection_bg
    ?selection_fg ?selectable ?(children = []) () =
  Vnode.code ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?filetype ?languages ?theme ?conceal ?draw_unstyled_text
    ?wrap_mode ?tab_width ?tab_indicator ?tab_indicator_color ?selection_bg
    ?selection_fg ?selectable
    (String.concat "" children)

let markdown ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?style ?wrap_width ?paragraph_wrap ?block_quote_wrap ?headings
    ?code_blocks ?raw_html ?links ?images ?unknown_inline ?unknown_block
    ?languages ?(children = []) () =
  Vnode.markdown ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?style ?wrap_width ?paragraph_wrap ?block_quote_wrap ?headings
    ?code_blocks ?raw_html ?links ?images ?unknown_inline ?unknown_block
    ?languages
    (String.concat "" children)

let canvas ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?respect_alpha ?width_method ?initial_width ?initial_height
    ?draw ?on_resize ?children:_ () =
  Vnode.canvas ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?respect_alpha ?width_method ?initial_width ?initial_height
    ?draw ?on_resize ()

let table ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?box_style ?safe_box ?table_padding ?collapse_padding ?pad_edge
    ?expand ?show_header ?show_footer ?show_edge ?show_lines ?leading
    ?cell_style ?row_styles ?header_style ?footer_style ?border_style ?title
    ?title_style ?title_justify ?caption ?caption_style ?caption_justify
    ?table_width ?table_min_width ~columns ~rows ?children:_ () =
  Vnode.table ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?box_style ?safe_box ?table_padding ?collapse_padding ?pad_edge
    ?expand ?show_header ?show_footer ?show_edge ?show_lines ?leading
    ?cell_style ?row_styles ?header_style ?footer_style ?border_style ?title
    ?title_style ?title_justify ?caption ?caption_style ?caption_justify
    ?table_width ?table_min_width ~columns ~rows ()

let slider ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ~orientation ?min ?max ?value ?viewport_size ?track_color
    ?thumb_color ?on_change ?children:_ () =
  Vnode.slider ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ~orientation ?min ?max ?value ?viewport_size ?track_color
    ?thumb_color ?on_change ()

let select ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?background ?text_color ?focused_background ?focused_text_color
    ?selected_background ?selected_text_color ?description_color
    ?selected_description_color ?show_scroll_indicator ?wrap_selection
    ?show_description ?item_spacing ?fast_scroll_step ?selected_index ?autofocus
    ?on_change ?on_activate ~items ?children:_ () =
  Vnode.select ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?background ?text_color ?focused_background ?focused_text_color
    ?selected_background ?selected_text_color ?description_color
    ?selected_description_color ?show_scroll_indicator ?wrap_selection
    ?show_description ?item_spacing ?fast_scroll_step ?selected_index ?autofocus
    ?on_change ?on_activate items

let spinner ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?preset ?frames ?interval ?autoplay ?color ?spinner_background
    ?children:_ () =
  Vnode.spinner ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?preset ?frames ?interval ?autoplay ?color ?spinner_background
    ()

let tab_select ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?wrap_selection ?show_description ?show_underline
    ?show_scroll_arrows ?mouse_navigation ?autofocus ?tab_width ?background
    ?text_color ?focused_background ?focused_text ?selected_background
    ?selected_text ?selected_description ?on_change ?on_activate ?on_change_full
    ?on_activate_full ~tabs ?children:_ () =
  Vnode.tab_select ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse
    ?on_key ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width
    ?inset ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap
    ?align_items ?align_self ?align_content ?justify_items ?justify_self
    ?justify_content ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink
    ?flex_basis ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?wrap_selection ?show_description ?show_underline
    ?show_scroll_arrows ?mouse_navigation ?autofocus ?tab_width ?background
    ?text_color ?focused_background ?focused_text ?selected_background
    ?selected_text ?selected_description ?on_change ?on_activate ?on_change_full
    ?on_activate_full tabs

let scroll_bar ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ~orientation ?show_arrows ?arrow_style ?track_style
    ?track_viewport_size ?on_change ?autofocus ?children:_ () =
  Vnode.scroll_bar ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse
    ?on_key ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width
    ?inset ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap
    ?align_items ?align_self ?align_content ?justify_items ?justify_self
    ?justify_content ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink
    ?flex_basis ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ~orientation ?show_arrows ?arrow_style ?track_style
    ?track_viewport_size ?on_change ?autofocus ()

let input ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?background ?text_color ?focused_background ?focused_text_color
    ?placeholder ?placeholder_color ?cursor_color ?cursor_style ?cursor_blinking
    ?max_length ?value ?autofocus ?on_input ?on_change ?on_submit ?children:_ ()
    =
  Vnode.input ?id ?key ?visible ?z_index ?live ?buffer ?ref ?on_mouse ?on_key
    ?on_paste ?display ?box_sizing ?position ?overflow ?scrollbar_width ?inset
    ?size ?min_size ?max_size ?aspect_ratio ?margin ?padding ?gap ?align_items
    ?align_self ?align_content ?justify_items ?justify_self ?justify_content
    ?flex_direction ?flex_wrap ?flex_grow ?flex_shrink ?flex_basis
    ?grid_template_rows ?grid_template_columns ?grid_auto_rows
    ?grid_auto_columns ?grid_auto_flow ?grid_template_areas ?grid_row
    ?grid_column ?background ?text_color ?focused_background ?focused_text_color
    ?placeholder ?placeholder_color ?cursor_color ?cursor_style ?cursor_blinking
    ?max_length ?value ?autofocus ?on_input ?on_change ?on_submit ()
