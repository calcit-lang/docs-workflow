
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |docs-workflow
  :entries $ {} $ :default
    {} (:init-fn 'docs-workflow.main/main!) (:mode :js) (:reload-fn 'docs-workflow.main/reload!) (:target :browser)
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |respo-markdown.calcit/ |reel.calcit/ |respo-router.calcit/ |alerts.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'docs-workflow.schema/Op
  :files $ {}
    'docs-workflow.comp.container $ %{} 'FileEntry
      :defs $ {}
        '*text-content $ %{} 'CodeEntry
          :code $ quote $ defref *text-content ([])
          :schema $ quote $ Ref (List String)
        'comp-child-entries $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-child-entries (parent-path entries on-select)
            div
              {} $ :class-name style-child-entries-block
              <> "|Child pages" style-title
              keyed-> ({})
                -> entries $ map-indexed $ fn (idx entry)
                  keyed-element idx $ div
                    {} (:tab-index 0)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn docs-workflow.schema/Op $ -> Unit
                          -> Unit
                        on-select
                          conj parent-path $ :key entry
                          , d!
                    div
                      {} $ :class-name style-child-entry
                      <> $ :title entry
                      space-x 8
                      if
                        not $ empty? $ :children entry
                        Some $ <> "|☰" $ {}
                          :color $ hsl 180 80 60
                        , None
          :schema $ quote $ Fn (List Tag) (List docs-workflow.schema/DocNode)
            Fn (List Tag)
              Fn docs-workflow.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel docs on-control!)
            render-container reel docs on-control! $ {}
          :schema $ quote $ Fn (reel.typed/State docs-workflow.schema/Op docs-workflow.schema/Store) (List docs-workflow.schema/DocNode)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-container-with-links $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container-with-links (reel docs on-control! doc-links) (render-container reel docs on-control! doc-links)
          :schema $ quote $ Fn (reel.typed/State docs-workflow.schema/Op docs-workflow.schema/Store) (List docs-workflow.schema/DocNode)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            Map String $ List Tag
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-doc-page $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-doc-page (target)
            match target
              (:some target-value)
                div
                  {} $ :class-name css-doc-page
                  div $ {} (:class-name css-markdown)
                    :innerHTML $ .render md $ :content target-value
                  ; a $ {} (:inner-text |Speech)
                    :class-name $ str-spaced css/link css-speech-button
                    :on-click $ fn (e d1)
                      reset! *text-content $ []
                      -> e :event .-target .-parentElement .-firstChild .-children js/Array.from $ .!forEach $ fn (child idx ? a)
                        if
                          not= |PRE $ .-tagName child
                          swap! *text-content conj $ .-innerText child
                      if-let
                        key $ get-env |azure-key
                        speechOne (.join-str @*text-content &newline) (get-env |azure-key)
                          .unwrap-or (get-env |lang) |en-US
                          fn $
                          fn $
                        nativeSpeechOne (.join-str @*text-content &newline)
                          .unwrap-or (get-env |lang) |en-US
              (:none) (<> |)
          :schema $ quote $ Fn (Option docs-workflow.schema/DocNode) (-> respo.schema/Component) (:features :js-ffi)
        'comp-doc-page-with-links $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-doc-page-with-links (target docs doc-links on-select)
            match target
              (:some target-value)
                div
                  {} $ :class-name css-doc-page
                  div $ {} (:class-name css-markdown)
                    :innerHTML $ .render md $ :content target-value
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn docs-workflow.schema/Op $ -> Unit
                        -> Unit
                      match (extract-doc-link-href e)
                        (:none) &unit
                        (:some href)
                          match (resolve-doc-link docs doc-links href)
                            (:none) &unit
                            (:some target-path)
                              let
                                  raw-event $ :event e
                                .prevent-default! raw-event
                                on-select target-path d!
                                , &unit
              (:none) (<> |)
          :schema $ quote $ Fn (Option docs-workflow.schema/DocNode) (List docs-workflow.schema/DocNode)
            Map String $ List Tag
            Fn (List Tag)
              Fn docs-workflow.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
            :features :js-ffi
        'comp-history-menu $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-history-menu (history docs on-select)
            keyed-> ({})
              -> history $ map-indexed $ fn (idx path)
                keyed-element idx $ let
                    target $ find-target docs path
                  div
                    {} (:tab-index 0)
                      :class-name $ str-spaced style-doc-entry style-history-entry
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn docs-workflow.schema/Op $ -> Unit
                          -> Unit
                        on-select path d!
                    <> $ match target
                      (:some target-value) (:title target-value)
                      (:none) |
          :schema $ quote $ Fn
            List $ List Tag
            List docs-workflow.schema/DocNode
            Fn (List Tag)
              Fn docs-workflow.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
        'comp-nav-tree $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-nav-tree (docs base-path on-select)
            keyed-> ({})
              -> docs $ map $ fn (entry)
                keyed-element (:key entry)
                  div ({})
                    div
                      {} (:tab-index 0) (:class-name style-doc-entry)
                        :style $ {} (:padding "|0 8px") (:cursor |pointer)
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn docs-workflow.schema/Op $ -> Unit
                            -> Unit
                          on-select
                            conj base-path $ :key entry
                            , d!
                      <> $ :title entry
                    let
                        xs $ :children entry
                      if
                        not $ empty? xs
                        Some $ div
                          {} $ :style $ {} (:padding-left |16px)
                          comp-nav-tree xs
                            conj base-path $ :key entry
                            , on-select
                        , None
          :schema $ quote $ Fn (List docs-workflow.schema/DocNode) (List Tag)
            Fn (List Tag)
              Fn docs-workflow.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
        'comp-page-entries $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-page-entries (selected parent-path entries on-select)
            div
              {} $ :style $ {} (:min-width |240px) (:max-width |320px)
              keyed-> ({})
                -> entries $ map-indexed $ fn (idx entry)
                  keyed-element idx $ let
                      selected? $ = selected $ :key entry
                    div
                      {} (:tab-index 0)
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn docs-workflow.schema/Op $ -> Unit
                            -> Unit
                          on-select
                            conj parent-path $ :key entry
                            , d!
                      div
                        {} $ :class-name $ if selected? (str-spaced style-doc-entry style-doc-entry-selected) style-doc-entry
                        <> $ :title entry
                        space-x 8
                        if
                          not $ empty? $ :children entry
                          Some $ <> "|☰" $ {}
                            :color $ hsl 180 80 60
                          , None
          :schema $ quote $ Fn Tag (List Tag) (List docs-workflow.schema/DocNode)
            Fn (List Tag)
              Fn docs-workflow.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
        'comp-parent-menu $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-parent-menu (selected docs on-select)
            keyed->
              {} $ :style $ {}
              if
                not $ empty? selected
                ->
                  range $ dec $ .len selected
                  map $ fn (idx)
                    let
                        sub-path $ selected .slice 0 $ Some (inc idx)
                        target $ find-target docs sub-path
                      keyed-element idx $ div
                        {}
                          :style $ {} (:cursor |pointer) (:font-style |italic) (:font-family ui/font-fancy)
                            :color $ hsl 0 0 40
                            :background-color $ hsl 180 90 94
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn docs-workflow.schema/Op $ -> Unit
                              -> Unit
                            on-select sub-path d!
                        <> $ str "|< " $ match target
                          (:some target-value) (:title target-value)
                          (:none) "|NOT FOUND"
                []
          :schema $ quote $ Fn (List Tag) (List docs-workflow.schema/DocNode)
            Fn (List Tag)
              Fn docs-workflow.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
        'css-doc $ %{} 'CodeEntry
          :code $ quote $ defstyle css-doc
            {}
              |& $ {} $ :font-size |15px
              "|& p" $ {} $ :line-height |1.56
              "|& p > code" $ {}
                :background-color $ hsl 0 0 97
                :padding "|0 6px"
                :border-radius |3px
                :border $ str "|1px solid " $ hsl 0 0 90
          :schema $ quote String
        'css-doc-page $ %{} 'CodeEntry
          :code $ quote $ defstyle css-doc-page
            {}
              |& $ .merge ui/expand $ {} (:padding "|8px 16px")
                :background-color $ hsl 0 0 100 $ Some 0.6
                :position |relative
              "|& iframe" $ {} $ :border
                str "|1px solid " $ hsl 0 0 86
          :schema $ quote String
        'css-layout $ %{} 'CodeEntry
          :code $ quote $ defstyle css-layout
            {} $ |& $ {} (:padding "|0 8px") (:width |20%) (:min-width |266px) (:background-color |white)
              :border-right $ str "|1px solid " $ hsl 0 0 94
          :schema $ quote String
        'css-markdown $ %{} 'CodeEntry
          :code $ quote $ defstyle css-markdown
            {}
              "|& p code" $ {}
                :border $ str "|1px solid " $ hsl 0 0 90
                :border-radius |4px
                :padding "|2px 2px"
                :margin "|-2px 2px"
              "|& pre" $ {} (:background-color "|hsla(0, 0%, 96%, 0.5)") (:border "|1px solid #eee") (:padding "|2px 8px") (:line-height |1.4) (:min-width |400px) (:border-radius |4px) (:overflow |auto)
              "|& blockquote" $ {} (:margin "|16px 0") (:padding "|1px 16px") (:color |#777) (:background-color |#eee8e8) (:border-left "|4px solid #ccc") (:line-height |1.5em)
          :schema $ quote String
        'css-speech-button $ %{} 'CodeEntry
          :code $ quote $ defstyle css-speech-button
            {} $ |& $ {} (:position |absolute) (:top |32px) (:right |8px) (:font-family css/font-fancy)
          :schema $ quote String
        'extract-doc-link-href $ %{} 'CodeEntry
          :code $ quote $ defn extract-doc-link-href (e)
            let
                raw-event $ :event e
              if
                or (raw-event.:default-prevented) (raw-event.:ctrl-key) (raw-event.:meta-key) (raw-event.:alt-key) (raw-event.:shift-key)
                , None $ match
                  js-nullish->option $ raw-event.:target
                  (:none) None
                  (:some target)
                    match
                      js-nullish->option $ .closest target |a
                      (:none) None
                      (:some anchor)
                        match
                          js-nullish->option $ .get-attribute anchor |download
                          (:some _) None
                          (:none)
                            let
                                skip-target? $ match
                                  js-nullish->option $ .get-attribute anchor |target
                                  (:none) false
                                  (:some t)
                                    and (not= t |) (not= t |_self)
                              if skip-target? None $ js-nullish->option $ .get-attribute anchor |href
          :schema $ quote $ Fn respo.schema/RespoEvent
            -> $ Option String
            :features :js-ffi
        'find-entries $ %{} 'CodeEntry
          :code $ quote $ defn find-entries (entries path)
            if (empty? path) entries $ match (find-target entries path)
              (:some target) (:children target)
              (:none)
                do (js/console.warn "|no entries found for" entries path) ([])
          :schema $ quote $ Fn (List docs-workflow.schema/DocNode) (List Tag)
            -> $ List docs-workflow.schema/DocNode
            :features :js-ffi
        'find-target $ %{} 'CodeEntry
          :code $ quote $ defn find-target (entries path)
            match (first path)
              (:none) None
              (:some p0)
                match
                  find entries $ fn (entry)
                    fn-type $ Fn docs-workflow.schema/DocNode $ -> Bool
                    = p0 $ :key entry
                  (:some target)
                    if
                      = 1 $ .len path
                      Some target
                      find-target (:children target) (rest path)
                  (:none) None
          :schema $ quote $ Fn (List docs-workflow.schema/DocNode) (List Tag)
            -> $ Option docs-workflow.schema/DocNode
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |finds-existing-and-missing-paths)
            :code $ quote $ do
              assert= (Some |Overview)
                .map
                  find-target docs-workflow.schema/docs $ [] :design :overview
                  fn (target)
                    fn-type $ Fn docs-workflow.schema/DocNode $ -> String
                    :title target
              assert= None $ find-target docs-workflow.schema/docs $ [] :design :missing
            :tags $ #{} :unit
        'make-markdown-parser $ %{} 'CodeEntry
          :code $ quote $ defn make-markdown-parser ()
            let
                highlighter $ js-cast hljs 'docs-workflow.schema/HighlightJsHost
                m $ js-cast
                  calcit.js/new Remarkable $ js-object (:html true) (:breaks true)
                    :highlight $ fn (code lang)
                      fn-type $ Fn String String (-> String) (:features :js-ffi)
                      if (= lang |cirru)
                        contract/expect-string "|Cirru highlight" $ color/generate code
                        .-value $ .highlight-auto highlighter code $ calcit.js/js-array lang
                  , 'docs-workflow.schema/RemarkableHost
              .use m $ contract/expect-function "|Remarkable linkify plugin" linkify
              , m
          :schema $ quote $ Fn (-> docs-workflow.schema/RemarkableHost) (:features :js-ffi)
        'md $ %{} 'CodeEntry
          :code $ quote $ def md (make-markdown-parser)
          :schema $ quote docs-workflow.schema/RemarkableHost
        'next-path $ %{} 'CodeEntry
          :code $ quote $ defn next-path (state path)
            let
                xs $ :history state
              assoc (assoc state :selected path) :history $ if (includes? xs path) xs $ prepend
                if
                  > (.len xs) 4
                  butlast xs
                  , xs
                , path
          :schema $ quote $ Fn docs-workflow.schema/State (List Tag) (-> docs-workflow.schema/State)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-history-order-and-cap)
            :code $ quote $ do
              assert=
                [] ([] :new) ([] :a) ([] :b) ([] :c) ([] :d)
                :history $ next-path
                  docs-workflow.schema/State :selected ([] :a) :history $ [] ([] :a) ([] :b) ([] :c) ([] :d) ([] :e)
                  [] :new
              assert= ([] :new)
                :selected $ next-path
                  docs-workflow.schema/State :selected ([] :a) :history $ [] ([] :a) ([] :b) ([] :c) ([] :d) ([] :e)
                  [] :new
              assert=
                [] ([] :a) ([] :b) ([] :c) ([] :d) ([] :e)
                :history $ next-path
                  docs-workflow.schema/State :selected ([] :a) :history $ [] ([] :a) ([] :b) ([] :c) ([] :d) ([] :e)
                  [] :b
            :tags $ #{} :unit
        'normalize-doc-link $ %{} 'CodeEntry
          :code $ quote $ defn normalize-doc-link (href)
            let
                trimmed $ .trim href
              if
                or (empty? trimmed) (.starts-with? trimmed |#) (.starts-with? trimmed |/)
                , None $ let
                    without-hash $ match
                      first $ .split trimmed |#
                      (:some part) part
                      (:none) trimmed
                    base $ match
                      first $ .split without-hash |?
                      (:some part) part
                      (:none) without-hash
                  if (.includes? base |:) None $ loop
                      s base
                    if (.starts-with? s |./)
                      recur $ .strip-prefix s |./
                      if (.ends-with? s |.md) (Some s) None
          :schema $ quote $ Fn String
            -> $ Option String
          :tests $ [] $ %{} 'TestEntry (:name |normalizes-relative-md-links)
            :code $ quote $ do
              assert= (Some |guide.md) (normalize-doc-link |guide.md)
              assert= (Some |guide.md) (normalize-doc-link |./guide.md)
              assert= (Some |guide.md) (normalize-doc-link |././guide.md#intro)
              assert= (Some |sub/guide.md) (normalize-doc-link |sub/guide.md?tab=1#top)
              assert= None $ normalize-doc-link |#section
              assert= None $ normalize-doc-link |https://example.com/guide.md
              assert= None $ normalize-doc-link |http://example.com/guide.md
              assert= None $ normalize-doc-link |mailto:test@example.com
              assert= None $ normalize-doc-link |//example.com/guide.md
              assert= None $ normalize-doc-link |/guide.md
              assert= None $ normalize-doc-link |./diagram.png
              assert= None $ normalize-doc-link |
              , &unit
        'render-container $ %{} 'CodeEntry
          :code $ quote $ defn render-container (reel docs on-control! doc-links)
            let
                store $ :store reel
                states $ :states store
                cursor $ decode-map-as
                  match (get states :cursor)
                    (:some value)
                      match value
                        (Bool b)
                          if b value $ []
                        _ value
                    (:none) ([])
                  List respo.schema/CoordKey
                state $ match (get states :data)
                  (:some value)
                    match value
                      (docs-workflow.schema/State navigation) navigation
                      (Map legacy) (decode-map-as legacy 'docs-workflow.schema/State)
                      _ $ raise "|Expected documentation navigation state"
                  (:none)
                    docs-workflow.schema/State :selected ([] :guide) :history $ []
                selected $ :selected state
                history $ :history state
                quick-modal $ use-modal-with (>> states :quick)
                  {} (:title "|Quick jump")
                    :card-style $ {} (:max-width |18vw) (:height |90vh) (:max-height |90vh) (:margin-left |0px)
                    :backdrop-style $ {} $ :background-color
                      hsl 0 29 10 $ Some 0.2
                    :render $ fn (on-close)
                      div
                        {} $ :class-name $ str-spaced ui/expand style-jump-modal
                        comp-nav-tree docs ([])
                          fn (path d!)
                            fn-type $ Fn (List Tag)
                              Fn docs-workflow.schema/Op $ -> Unit
                              -> Unit
                            d! $ docs-workflow.schema/Op :navigate cursor $ next-path state path
                            , &unit
                  fn (modal-cursor modal-state)
                    fn-type $ Fn (List respo.schema/CoordKey) (Map respo.schema/CoordKey respo-alerts.schema/StateValue) (-> docs-workflow.schema/Op)
                    docs-workflow.schema/Op :states modal-cursor $ decode-map-as modal-state $ Map respo.schema/CoordKey docs-workflow.schema/StateValue
              div
                {} $ :class-name $ str-spaced |calcit-tile css/preset css/fullscreen css/global css/row
                div
                  {} $ :class-name $ str-spaced css/column css-layout
                  div
                    {} (:class-name css/row-parted)
                      :style $ {} $ :margin-top |12px
                    div
                      {} $ :class-name $ str-spaced css/row-middle css/gap8
                      <> |Pages style-title
                      div
                        {}
                          :style $ {}
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn docs-workflow.schema/Op $ -> Unit
                              -> Unit
                            .show quick-modal d!
                        <> "|☰" $ str-spaced css/font-fancy style-jump
                    a $ {} (:href |mdbook.html) (:inner-text |mdbook)
                      :style $ {} (:font-size |12px) (:font-family ui/font-fancy) (:opacity |0.3)
                  comp-parent-menu selected docs $ fn (path d!)
                    fn-type $ Fn (List Tag)
                      Fn docs-workflow.schema/Op $ -> Unit
                      -> Unit
                    d! $ docs-workflow.schema/Op :navigate cursor $ next-path state path
                    , &unit
                  let
                      parent-path $ butlast selected
                      entries $ find-entries docs parent-path
                    div
                      {} $ :class-name css/expand
                      comp-page-entries
                        .unwrap $ last selected
                        , parent-path entries $ fn (xs d!)
                          fn-type $ Fn (List Tag)
                            Fn docs-workflow.schema/Op $ -> Unit
                            -> Unit
                          d! $ docs-workflow.schema/Op :navigate cursor $ next-path state xs
                          , &unit
                  div
                    {} $ :style $ {} (:margin-top |20px)
                    <> |Histories style-title
                    comp-history-menu history docs $ fn (path d!)
                      fn-type $ Fn (List Tag)
                        Fn docs-workflow.schema/Op $ -> Unit
                        -> Unit
                      d! $ docs-workflow.schema/Op :navigate cursor $ next-path state path
                      , &unit
                let
                    target $ find-target docs $ :selected state
                  div
                    {} $ :class-name css/expand
                    match target
                      (:some target-value)
                        let
                            children $ :children target-value
                          if (empty? children) None $ Some $ comp-child-entries (:selected state) children
                            fn (xs d!)
                              fn-type $ Fn (List Tag)
                                Fn docs-workflow.schema/Op $ -> Unit
                                -> Unit
                              d! $ docs-workflow.schema/Op :navigate cursor $ next-path state xs
                              , &unit
                      (:none) None
                    comp-doc-page-with-links target docs doc-links $ fn (xs d!)
                      fn-type $ Fn (List Tag)
                        Fn docs-workflow.schema/Op $ -> Unit
                        -> Unit
                      d! $ docs-workflow.schema/Op :navigate cursor $ next-path state xs
                      , &unit
                    space-y 120
                comp-global-keydown
                  {} $ :disabled-commands $ #{} |p
                  fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn docs-workflow.schema/Op (-> Unit) (:features :io :state)
                      -> Unit
                    let
                        key $ contract/expect-string |keyboard.key $ :key e
                        meta? $ contract/expect-bool |keyboard.meta $ :meta? e
                        ctrl? $ contract/expect-bool |keyboard.ctrl $ :ctrl? e
                      if
                        and (= |p key) (or meta? ctrl?)
                        d! $ docs-workflow.schema/Op :states (conj cursor :quick)
                          {} $ :show? true
                        if (= |Escape key)
                          d! $ docs-workflow.schema/Op :states (conj cursor :quick)
                            {} $ :show? false
                          , &unit
                    , &unit
                .render quick-modal
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
          :schema $ quote $ Fn (reel.typed/State docs-workflow.schema/Op docs-workflow.schema/Store) (List docs-workflow.schema/DocNode)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            Map String $ List Tag
            -> respo.schema/Element
            :features :io :js-ffi :state
        'resolve-doc-link $ %{} 'CodeEntry
          :code $ quote $ defn resolve-doc-link (docs doc-links href)
            match (normalize-doc-link href)
              (:none) None
              (:some key)
                match (get doc-links key)
                  (:none) None
                  (:some target-path)
                    match (find-target docs target-path)
                      (:some _) (Some target-path)
                      (:none) None
          :schema $ quote $ Fn (List docs-workflow.schema/DocNode)
            Map String $ List Tag
            , String
              -> $ Option $ List Tag
              :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |resolves-checked-doc-links)
            :code $ quote $ let
                sample-docs $ []
                  docs-workflow.schema/DocNode :title |Guide :key :guide :content | :children $ []
                  docs-workflow.schema/DocNode :title |Design :key :design :content | :children $ [] $ docs-workflow.schema/DocNode :title |Overview :key :overview :content | :children ([])
                links $ {}
                  |guide.md $ [] :guide
                  |overview.md $ [] :design :overview
                  |stale.md $ [] :missing
              assert=
                Some $ [] :guide
                resolve-doc-link sample-docs links |guide.md
              assert=
                Some $ [] :design :overview
                resolve-doc-link sample-docs links |./overview.md#top
              assert= None $ resolve-doc-link sample-docs links |design.md
              assert= None $ resolve-doc-link sample-docs links |stale.md
              assert= None $ resolve-doc-link sample-docs links |https://example.com/guide.md
              assert= None $ resolve-doc-link sample-docs links |#heading
              , &unit
        'style-child-entries-block $ %{} 'CodeEntry
          :code $ quote $ defstyle style-child-entries-block
            {} $ |& $ {} (:padding |8px) (:min-width |320px) (:max-width |400px) (:background-color |white) (:margin "|8px 12px") (:border-radius |4px)
              :border $ str "|1px solid " $ hsl 0 0 86
          :schema $ quote String
        'style-child-entry $ %{} 'CodeEntry
          :code $ quote $ defstyle style-child-entry
            {}
              |& $ {} (:padding "|0 8px") (:cursor |pointer) (:transition-duration |200ms) (:line-height |2.4)
              |&:hover $ {} $ :background-color
                hsl 190 10 70 $ Some 0.1
          :schema $ quote String
        'style-doc-entry $ %{} 'CodeEntry
          :code $ quote $ defstyle style-doc-entry
            {} (|& style-entry)
              |&:hover $ {} $ :background-color
                hsl 190 10 70 $ Some 0.1
          :schema $ quote String
        'style-doc-entry-selected $ %{} 'CodeEntry
          :code $ quote $ defstyle style-doc-entry-selected
            {}
              |& $ {} $ :border-left
                str "|8px solid " $ hsl 200 90 70
              |&:hover $ {} $ :border-left
                str "|10px solid " $ hsl 200 90 70
          :schema $ quote String
        'style-entry $ %{} 'CodeEntry
          :code $ quote $ def style-entry
            {} (:padding "|0 8px") (:cursor |pointer) (:transition-duration |200ms) (:line-height |2.4)
              :border-bottom $ str "|1px solid " $ hsl 0 0 92
              :border-left $ str "|0px solid " $ hsl 200 90 60
          :schema $ quote $ Map Tag String
        'style-history-entry $ %{} 'CodeEntry
          :code $ quote $ defstyle style-history-entry
            {} $ |& $ {} (:cursor |pointer) (:padding "|0 8px") (:font-size |12px)
              :color $ hsl 0 0 60
          :schema $ quote String
        'style-jump $ %{} 'CodeEntry
          :code $ quote $ defstyle style-jump
            {}
              |& $ {}
                :color $ hsl 0 0 60
                :cursor |pointer
                :opacity |0.6
              |&:hover $ {} $ :opacity |1
          :schema $ quote String
        'style-jump-modal $ %{} 'CodeEntry
          :code $ quote $ defstyle style-jump-modal
            {} $ |& $ {} (:padding "|16px 16px 120px")
              :border-top $ str "|1px solid " $ hsl 0 0 94
          :schema $ quote String
        'style-title $ %{} 'CodeEntry
          :code $ quote $ defstyle style-title
            {} $ |& $ {} (:font-family ui/font-fancy) (:font-size |18px) (:font-weight |300)
              :color $ hsl 0 0 60
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns docs-workflow.comp.container $ :require (respo-ui.core :as ui)
          respo-ui.core :refer $ hsl
          respo.core :refer $ defcomp defeffect <> >> div button textarea span input keyed-> keyed-element a
          respo.comp.space :refer $ space-x space-y
          reel.comp.reel :refer $ comp-typed-reel
          respo-md.comp.md :refer $ comp-md
          docs-workflow.config :refer $ dev?
          |remarkable :refer $ Remarkable
          |remarkable/dist/cjs/linkify.js :refer $ linkify
          |highlight.js :default hljs
          |cirru-color :as color
          respo-alerts.core :refer $ use-modal-with ModalActions
          respo.css :refer $ defstyle
          respo-ui.css :as css
          respo.comp.global-keydown :refer $ comp-global-keydown
          js-ffi.contract :as contract
    'docs-workflow.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'register-languages! $ %{} 'CodeEntry
          :code $ quote $ defn register-languages! ()
            let
                highlighter $ js-cast hljs 'docs-workflow.schema/HighlightJsHost
              .register-language highlighter |clojure clojure-lang
              .register-language highlighter |bash bash-lang
              .register-language highlighter |rust rust-lang
              .register-language highlighter |glsl glsl-lang
              , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'site $ %{} 'CodeEntry
          :code $ quote $ def site (docs-workflow.schema/SiteConfig :storage-key |workflow)
          :schema $ quote docs-workflow.schema/SiteConfig
      :ns $ %{} 'NsEntry $ :code
        quote $ ns docs-workflow.config $ :require (|highlight.js/lib/languages/rust :default rust-lang) (|highlight.js/lib/languages/clojure :default clojure-lang) (|highlight.js/lib/languages/bash :default bash-lang) (|highlight.js/lib/languages/glsl :default glsl-lang) (|highlight.js :default hljs)
    'docs-workflow.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            reset! *reel $ typed/record-op updater @*reel op (generate-id!)
              :timestamp $ shared/date-now-snapshot
            render-app!
            , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! () (config/register-languages!)
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            render-app!
            listen-devtools-toggle! |k $ fn () $ on-control! (typed/Control :toggle)
            js/window.addEventListener |beforeunload $ fn (event) (persist-storage!)
            browser/set-interval! persist-storage! 60000
            ; let
              raw $ js/localStorage.getItem $ js/localStorage.getItem
                  :storage-key config/site
              when (some? raw)
                dispatch! $ :: :hydrate-storage $ parse-cirru-edn raw
            println "|App started."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            render-app!
            , &unit
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! () (js/console.log |persist)
            js/localStorage.setItem (:storage-key config/site)
              format-cirru-edn $ :store @*reel
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                let
                    hud-ok! $ js-cast hud! $ Fn String String (-> Unit)
                  hud-ok! |ok~ |Ok
              let
                  hud-err! $ js-cast hud! $ Fn String (JsNullish JsObject) (-> Unit)
                hud-err! |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            match (browser/query-selector |.app)
              (:some element)
                render-with! (narrow-element element)
                  fn () $ comp-container-with-links @*reel schema/docs on-control! schema/doc-links
                  , dispatch!
              (:none) (raise "|Missing .app mount element")
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns docs-workflow.main $ :require
          respo.core :refer $ render-with! clear-cache!
          docs-workflow.updater :refer $ updater
          docs-workflow.schema :as schema
          reel.util :refer $ listen-devtools-toggle!
          reel.typed :as typed
          docs-workflow.config :as config
          js-ffi.shared :as shared
          |./calcit.build-errors :default build-errors
          |bottom-tip :default hud!
          js-ffi.browser :as browser
          respo.ffi.browser :refer $ narrow-element
          docs-workflow.comp.container :refer $ comp-container-with-links
    'docs-workflow.schema $ %{} 'FileEntry
      :defs $ {}
        'DocNode $ %{} 'CodeEntry
          :code $ quote $ defstruct DocNode (:title String) (:key Tag) (:content String)
            :children $ List docs-workflow.schema/DocNode
          :schema $ quote StructDef
        'HighlightJsHost $ %{} 'CodeEntry
          :code $ quote $ deftrait HighlightJsHost
            .highlight-auto $ Fn docs-workflow.schema/HighlightJsHost String JsObject $ -> docs-workflow.schema/HighlightResultHost
            .register-language $ Fn docs-workflow.schema/HighlightJsHost String JsObject $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :register-language |registerLanguage
          :schema $ quote Trait
        'HighlightResultHost $ %{} 'CodeEntry
          :code $ quote $ deftrait HighlightResultHost (:value 'String)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) (Map respo.schema/CoordKey StateValue)
            :navigate (List respo.schema/CoordKey) docs-workflow.schema/State
            :hydrate-storage docs-workflow.schema/Store
          :schema $ quote EnumDef
        'RemarkableHost $ %{} 'CodeEntry
          :code $ quote $ deftrait RemarkableHost
            .render $ Fn docs-workflow.schema/RemarkableHost String $ -> String
            .use $ Fn docs-workflow.schema/RemarkableHost JsObject $ -> docs-workflow.schema/RemarkableHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'SiteConfig $ %{} 'CodeEntry
          :code $ quote $ defstruct SiteConfig (:storage-key String)
          :schema $ quote StructDef
        'State $ %{} 'CodeEntry
          :code $ quote $ defstruct State
            :selected $ List Tag
            :history $ List $ List Tag
          :schema $ quote StructDef
        'StateValue $ %{} 'CodeEntry
          :code $ quote $ defunion StateValue Bool Number String Tag State (List StateValue) (Map respo.schema/CoordKey StateValue)
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey StateValue
          :schema $ quote StructDef
        'doc-links $ %{} 'CodeEntry
          :code $ quote $ def doc-links
            {}
              |guide.md $ [] :guide
              |design.md $ [] :design
              |overview.md $ [] :design :overview
              |about.md $ [] :about
              |cirru.md $ [] :cirru
          :schema $ quote $ Map String (List Tag)
        'docs $ %{} 'CodeEntry
          :code $ quote $ def docs
            []
              DocNode :title |Guide :key :guide :content (load-doc |guide.md) :children $ []
              DocNode :title |Design :key :design :content (load-doc |design.md) :children $ []
                DocNode :title |Guide :key :guide :content (load-doc |guide.md) :children $ []
                DocNode :title |Design :key :design :content (load-doc |design.md) :children $ []
                DocNode :title |Overview :key :overview :content (load-doc |overview.md) :children $ [] $ DocNode :title |Cirru :key :cirru :content (load-doc |cirru.md) :children ([])
              DocNode :title |About :key :about :content (load-doc |about.md) :children $ []
              DocNode :title |Cirru :key :cirru :content (load-doc |cirru.md) :children $ []
          :schema $ quote $ List DocNode
        'load-doc $ %{} 'CodeEntry
          :code $ quote $ defmacro load-doc (filename)
            quasiquote $ include-text $ ~ (str |docs/ filename)
          :schema $ quote $ Macro Syntax
            -> $ Expr String
            :capabilities :fs-read
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states $ {}
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns docs-workflow.schema
    'docs-workflow.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s)
                assoc store :states $ match
                  try-decode-map-as
                    update-state-tree (:states store) cursor s
                    Map respo.schema/CoordKey docs-workflow.schema/StateValue
                  (:ok updated-states) updated-states
                  (:err message) (raise message)
              (:navigate cursor navigation)
                assoc store :states $ decode-map-as
                  update-state-tree (:states store) cursor navigation
                  Map respo.schema/CoordKey docs-workflow.schema/StateValue
              (:hydrate-storage d) d
          :schema $ quote $ Fn docs-workflow.schema/Store docs-workflow.schema/Op String Number (-> docs-workflow.schema/Store)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns docs-workflow.updater $ :require
          respo.cursor :refer $ update-state-tree
