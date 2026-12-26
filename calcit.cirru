
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'alert-state-op $ %{} 'CodeEntry
          :code $ quote $ defn alert-state-op (cursor state)
            app.schema/Op :states cursor $ decode-map-as state $ Map respo.schema/CoordKey app.schema/StateValue
          :schema $ quote $ Fn (List respo.schema/CoordKey) (Map respo.schema/CoordKey respo-alerts.schema/StateValue) (-> app.schema/Op) (:open :decode)
        'base-rule $ %{} 'CodeEntry
          :code $ quote $ def base-rule
            repeat (pow 2 9) 0
          :schema $ quote $ List Number
        'binary-to-hex-text $ %{} 'CodeEntry
          :code $ quote $ defn binary-to-hex-text (text)
            let
                convert $ js-cast binary_to_hex $ Fn String (-> String) (:features :js-ffi)
              convert text
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'calc-code-idx $ %{} 'CodeEntry
          :code $ quote $ defn calc-code-idx (xs)
            assert "|size of rule is 9" $ = 9 $ .len xs
            -> xs
              map-indexed $ fn (idx bit)
                * bit $ pow 2 $ - 8 idx
              .foldl 0 &+
          :schema $ quote $ Fn (List Number) (-> Number)
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                store $ :store reel
                states $ :states store
                state $ app.schema/read-state-map $ .unwrap-or (&map:get states :data) ({})
                filter-size-raw $ app.schema/read-filter state
                filter-size $ :filter-size filter-size-raw
                has-center? $ :has-center? filter-size-raw
                code-array $ :code-array store
                alert-plugin $ use-alert-with (>> states :alert)
                  {} (:text nil)
                    :card-class $ str-spaced css/font-code style-binary-preview
                  , alert-state-op
                prompt-plugin $ use-prompt-with (>> states :prompt)
                  {} (:text "|Paste hex code here") (:multiline? true)
                    :input-style $ {} $ :font-family ui/font-code
                  , alert-state-op
              div
                {} $ :class-name $ str-spaced css/global css/fullscreen css/column
                div
                  {} $ :style $ .merge ui/row-middle
                    {} (:padding "|2px 8px") (:align-items :flex-start)
                  <> "|Life Patterns" $ {} $ :font-family ui/font-fancy
                  space-x 8
                  let
                      rule-str $ encode-rules code-array
                      rule-hex $ binary-to-hex-text rule-str
                    div
                      {} $ :style $ .merge ui/expand
                        {} (:font-family ui/font-code) (:font-size 10) (:line-height |10px) (:word-break :break-all) (:cursor :pointer)
                      div
                        {} $ :class-name css/row-middle
                        span $ {} (:inner-text rule-hex)
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn app.schema/Op $ -> Unit
                              -> Unit
                            copy! rule-hex
                            highlight-node! e
                            , &unit
                        a $ {} (:inner-text |Set) (:class-name css/link)
                          :style $ {}
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn app.schema/Op $ -> Unit
                              -> Unit
                            .show prompt-plugin d! $ fn (text)
                              fn-type $ Fn String $ -> Unit
                              d! $ app.schema/Op :set-data $ hex-to-rule-bits text
                              , &unit
                            , &unit
                        a $ {} (:inner-text "|View binary") (:class-name css/link)
                          :style $ {}
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn app.schema/Op $ -> Unit
                              -> Unit
                            .show alert-plugin d! $ Some rule-str
                            , &unit
                        a $ {} (:inner-text "|Open game!") (:class-name css/link)
                          :style $ {}
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn app.schema/Op (-> Unit) (:features :js-ffi :state)
                              -> Unit
                              :features :js-ffi :state
                            open-game! rule-hex
                div
                  {} $ :style $ .merge ui/row-middle
                    {} $ :padding "|4 8px"
                  comp-filter filter-size has-center?
                    fn (n d!)
                      d! $ app.schema/Op :filter $ app.schema/FilterEdit :size n
                    fn (v d!)
                      d! $ app.schema/Op :filter $ app.schema/FilterEdit :center v
                  space-x 32
                  button $ {} (:style ui/button) (:inner-text "|Select All")
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op (-> Unit) (:features :js-ffi :state)
                        -> Unit
                        :features :js-ffi :state
                      d! $ app.schema/Op :select filter-size has-center?
                  space-x 16
                  button $ {} (:style ui/button) (:inner-text |Uncheck)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op (-> Unit) (:features :js-ffi :state)
                        -> Unit
                        :features :js-ffi :state
                      d! $ app.schema/Op :unselect filter-size has-center?
                div
                  {} $ :style $ .merge ui/expand
                    {} (:padding "|0 6px") (:padding-bottom 120) (:padding-top 20)
                      :border-top $ str "|1px solid " $ hsl 0 0 90
                  div ({}) (<> "|Filled on next step:" css/font-fancy)
                  keyed-> ({})
                    ->
                      range $ .len code-array
                      filter $ fn (idx)
                        let
                            v $ .unwrap $ nth code-array idx
                          and v $ if (.none? filter-size) true $ and
                            = (count-bits idx) (.unwrap filter-size)
                            = has-center? $ = 1 $ bit-and 1 (bit-shr idx 4)
                      map $ fn (idx)
                        let
                            v $ .unwrap $ nth code-array idx
                          keyed-element idx $ comp-rule-card idx v
                  space-y 16
                  div ({}) (<> "|Empty on next step:" css/font-fancy)
                  keyed-> ({})
                    ->
                      range $ .len code-array
                      filter $ fn (idx)
                        let
                            v $ .unwrap $ nth code-array idx
                          and (not v)
                            if (.none? filter-size) true $ and
                              = (count-bits idx) (.unwrap filter-size)
                              = has-center? $ = 1 $ bit-and 1 (bit-shr idx 4)
                      map $ fn (idx)
                        let
                            v $ .unwrap $ nth code-array idx
                          keyed-element idx $ comp-rule-card idx v
                .render alert-plugin
                .render prompt-plugin
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control
                  , None
                if dev?
                  Some $ comp-inspect |Store store $ {} (:bottom 0)
                  , None
          :schema $ quote $ Fn (reel.typed/State app.schema/Op app.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-filter $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-filter (filter-size has-center? on-change on-center)
            keyed->
              {} $ :style $ .merge ui/row-middle
                {} (:font-family ui/font-fancy) (:user-select :none)
              concat
                [] $ keyed-element :all $ div
                  {}
                    :style $ .merge ui/center $ {} (:width 16) (:margin "|2px 4px") (:cursor :pointer)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                      on-change None d!
                  <> |All
                -> (range 10)
                  map $ fn (n)
                    keyed-element n $ div
                      {}
                        :style $ .merge ui/center
                          {} (:width 16) (:height 20) (:margin "|2px 4px")
                            :background-color $ hsl 0 0 96
                            :border-radius |4px
                            :cursor :pointer
                            :opacity 0.2
                          if
                            and (.some? filter-size)
                              = n $ .unwrap filter-size
                            {} $ :opacity 1
                            {}
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn app.schema/Op $ -> Unit
                            -> Unit
                          on-change (Some n) d!
                      <> $ str n
                []
                  keyed-component :space $ space-x 8
                  keyed-element :center $ div
                    {}
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        on-center (not has-center?) d!
                      :style $ {}
                        :color $ if has-center? (hsl 0 0 0) (hsl 0 0 70)
                        :cursor :pointer
                    <> |has-center?
          :schema $ quote $ Fn (Option Number) Bool
            Fn (Option Number)
              Fn app.schema/Op $ -> Unit
              -> Unit
            Fn Bool
              Fn app.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
        'comp-rule-card $ %{} 'CodeEntry
          :code $ quote $ defn comp-rule-card (idx result)
            div
              {}
                :style $ .merge $ {} (:margin-top 4) (:margin-left 4)
                  :border $ str "|1px solid " $ hsl 0 0 90
                  :display :inline-block
                  :width 39
                  :height 39
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op (-> Unit) (:features :js-ffi :state)
                    -> Unit
                    :features :js-ffi :state
                  d! $ app.schema/Op :toggle idx
              , & $ -> (range 9)
                map $ fn (n-pos)
                  let
                      pos $ - 8 n-pos
                    div $ {} $ :style
                      {} (:width 11) (:height 11) (:display :inline-block) (:margin-top 1) (:margin-left 1)
                        :background-color $ if
                          = 1 $ bit-and 1 $ bit-shr idx (- 8 pos)
                          hsl 0 0 40
                          hsl 0 0 90
                        :opacity $ if result 1 0.2
                        :cursor :pointer
          :schema $ quote $ Fn Number Bool (-> respo.schema/Element)
        'encode-rules $ %{} 'CodeEntry
          :code $ quote $ defn encode-rules (codes)
            -> codes
              map $ fn (x) (if x |1 |0)
              join-string |
          :schema $ quote $ Fn (List Bool) (-> String)
        'hex-to-rule-bits $ %{} 'CodeEntry
          :code $ quote $ defn hex-to-rule-bits (text)
            let
                convert $ js-cast hex_to_binary $ Fn String (-> String) (:features :js-ffi)
              -> (convert text) (.split |)
                .map $ fn (digit) (= digit |1)
          :schema $ quote $ Fn String
            -> $ List Bool
            :features :js-ffi
        'open-game! $ %{} 'CodeEntry
          :code $ quote $ defn open-game! (rule-hex)
            js-ffi.browser/window-open $ str |https://webgpu.art/fungi?rule= rule-hex
            , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'style-binary-preview $ %{} 'CodeEntry
          :code $ quote $ defstyle style-binary-preview
            {} $ |& $ {} (:word-break :break-all) (:max-width |400px) (:display :inline-block) (:line-height 20)
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require (respo-ui.core :as ui) (respo-ui.css :as css)
          respo.util.format :refer $ hsl
          respo.css :refer $ defstyle
          respo.core :refer $ defcomp defeffect <> >> div button textarea span input a keyed-> keyed-element keyed-component
          respo.comp.space :refer $ space-x space-y
          reel.comp.reel :refer $ comp-typed-reel
          app.config :refer $ dev?
          respo.comp.inspect :refer $ comp-inspect
          app.updater :refer $ count-bits
          app.util :refer $ copy! highlight-node!
          respo-alerts.core :refer $ use-alert-with use-prompt-with use-confirm
          |../lib/hex.mjs :refer $ binary_to_hex hex_to_binary
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev? true
          :schema $ quote Bool
        'rule0 $ %{} 'CodeEntry
          :code $ quote $ def rule0 (get-env |rule)
          :schema $ quote $ Option String
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:title "|Life pattern") (:icon |http://cdn.tiye.me/logo/mvc-works.png) (:storage-key |life-patterns)
          :schema $ quote $ Map Tag String
        'skip-storage? $ %{} 'CodeEntry
          :code $ quote $ def skip-storage?
            .some? $ get-env |skip-storage
          :schema $ quote Bool
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        '*storage-error? $ %{} 'CodeEntry
          :code $ quote $ defref *storage-error? false
          :schema $ quote $ Ref Bool
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (host/now-ms)
            render-app! $ fn (t c d) (render! t c d)
            , &unit
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            if ssr? $ render-app! realize-ssr!
            render-app! $ fn (t c d) (render! t c d)
            listen-devtools! |k on-control!
            browser/add-event-listener! |beforeunload $ fn (event) (persist-storage!)
            repeat! 60 persist-storage!
            if (not config/skip-storage?)
              let
                  raw $ browser/storage-get $ .unwrap-or (get config/site :storage-key) |life-patterns
                when (.some? raw)
                  restore-storage! $ .unwrap raw
            when (.some? config/rule0)
              dispatch! $ schema/Op :set-data $ app.comp.container/hex-to-rule-bits (.unwrap config/rule0)
            println "|App started."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            .unwrap $ respo.ffi.browser/query-selector |.app
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control) (dispatch! control)
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            when (not @*storage-error?)
              browser/storage-set!
                .unwrap-or (get config/site :storage-key) |life-patterns
                format-cirru-edn $ :store @*reel
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (clear-cache!)
            reset! *reel $ typed/refresh updater @*reel schema/store
            render-app! $ fn (t c d) (render! t c d)
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! (renderer)
            with-memo-frame $ fn () $ renderer mount-target (comp-container @*reel on-control!)
              fn (op)
                dispatch! $ schema/decode-view-op op
          :schema $ quote $ Fn
            Fn respo.dom/DomElement respo.schema/Component
              Fn schema/Op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :js-ffi :state
            -> Unit
            :features :io :js-ffi :state
        'repeat! $ %{} 'CodeEntry
          :code $ quote $ defn repeat! (duration cb)
            browser/set-timeout!
              fn () (cb) (repeat! duration cb)
              * 1000 duration
            , &unit
          :schema $ quote $ Fn Number
            Fn (-> Unit) (:features :state)
            -> Unit
            :features :js-ffi :state
        'restore-storage! $ %{} 'CodeEntry
          :code $ quote $ defn restore-storage! (raw)
            match
              try-js $ do
                match (schema/parse-stored-store raw)
                  (:ok store)
                    dispatch! $ schema/Op :hydrate-storage store
                  (:err err) (raise err)
                reset! *storage-error? false
                , &unit
              (:ok _) &unit
              (:err message)
                do (reset! *storage-error? true)
                  js/console.error "|Cannot restore stored rule; automatic writes paused:" message
                  , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :io :js-ffi :state)
        'ssr? $ %{} 'CodeEntry
          :code $ quote $ def ssr?
            .some? $ respo.ffi.browser/query-selector |meta.respo-ssr
          :schema $ quote Bool
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render! clear-cache! realize-ssr!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as schema
          reel.util :refer $ listen-devtools!
          app.config :as config
          reel.typed :as typed
          js-ffi.browser :as browser
          js-ffi.shared :as host
          respo.memo :refer $ with-memo-frame
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'FilterEdit $ %{} 'CodeEntry
          :code $ quote $ defenum FilterEdit
            :size $ Option Number
            :center Bool
          :schema $ quote EnumDef
        'FilterState $ %{} 'CodeEntry
          :code $ quote $ defstruct FilterState
            :filter-size $ Option Number
            :has-center? Bool
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op (:filter app.schema/FilterEdit)
            :states (List respo.schema/CoordKey) (Map respo.schema/CoordKey app.schema/StateValue)
            :toggle Number
            :set-data $ List Bool
            :select (Option Number) Bool
            :unselect (Option Number) Bool
            :hydrate-storage app.schema/Store
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp app.schema/Op reel.typed/Control
          :schema $ quote UnionDef
        'StateValue $ %{} 'CodeEntry
          :code $ quote $ defunion StateValue Bool Number String Tag (Option StateValue) (List respo.schema/CoordKey) (Map respo.schema/CoordKey StateValue)
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
            :code-array $ List Bool
          :schema $ quote StructDef
        'checked-codes $ %{} 'CodeEntry
          :code $ quote $ defn checked-codes (codes)
            if
              and
                > (.len codes) 0
                integer? $ / (.len codes) 4
              , codes $ raise "|Rule data must contain a nonempty multiple of four Boolean bits"
          :schema $ quote $ Fn (List Bool)
            -> $ List Bool
        'decode-store $ %{} 'CodeEntry
          :code $ quote $ defn decode-store (raw)
            let
                store $ decode-map-as
                  match (try-struct->map raw)
                    (:some m) m
                    (:none) raw
                  , 'app.schema/Store
              decode-map-as
                .unwrap-or
                  &map:get (:states store) :cursor
                  []
                List respo.schema/CoordKey
              read-filter $ read-state-map $ .unwrap-or
                &map:get (:states store) :data
                {}
              assoc store :code-array $ checked-codes $ :code-array store
          :schema $ quote $ Fn Input (-> Store) (:generics Input) (:open :decode)
        'decode-view-op $ %{} 'CodeEntry
          :doc "|Alerts 0.14.3 can still emit anonymous :states from close callbacks."
          :code $ quote $ defn decode-view-op (raw)
            if (enum? raw)
              if
                = (enum-definition raw) (Some Op)
                decode-map-as raw 'Op
                match raw
                  (:states cursor state)
                    Op :states
                      decode-map-as cursor $ List respo.schema/CoordKey
                      decode-map-as state $ Map respo.schema/CoordKey app.schema/StateValue
                  _ $ raise $ str "|Unknown Life Patterns operation: " raw
              raise $ str "|Unknown Life Patterns operation: " raw
          :schema $ quote $ Fn Input (-> Op) (:generics Input) (:open :decode)
        'json->cirru-node $ %{} 'CodeEntry
          :code $ quote $ defn json->cirru-node (v)
            match v
              (:string s)
                if (= s |nil)
                  Result :ok $ assert-type ([] |%:: |'Option |'none) CirruNode
                  Result :ok $ assert-type s CirruNode
              (:array xs)
                let
                    init $ Result :ok $ assert-type ([]) (List CirruNode)
                    collected $ foldl xs init $ fn (acc item)
                      fn-type $ Fn
                        Result (List CirruNode) String
                        , JsonValue $ ->
                          Result (List CirruNode) String
                      match acc
                        (:err err) (Result :err err)
                        (:ok items)
                          match (json->cirru-node item)
                            (:ok child)
                              Result :ok $ conj items child
                            (:err err) (Result :err err)
                  match collected
                    (:ok items)
                      Result :ok $ assert-type items CirruNode
                    (:err err) (Result :err err)
              _ $ Result :err "|Expected legacy JSON Cirru syntax array or string leaf"
          :schema $ quote $ Fn JsonValue
            -> $ Result CirruNode String
        'parse-stored-store $ %{} 'CodeEntry
          :code $ quote $ defn parse-stored-store (raw)
            match (try-parse-cirru-edn-as raw Store)
              (:ok parsed)
                Result :ok $ decode-store parsed
              (:err first-err)
                match (json:parse raw)
                  (:err _) (Result :err first-err)
                  (:ok json-val)
                    match (json->cirru-node json-val)
                      (:err err) (Result :err err)
                      (:ok root)
                        let
                            cirru-text $ match root
                              (List _)
                                format-cirru $ [] root
                              (String leaf)
                                format-cirru $ [] $ [] (assert-type |do CirruNode) (assert-type leaf CirruNode)
                          match (try-parse-cirru-edn-as cirru-text Store)
                            (:ok parsed)
                              Result :ok $ decode-store parsed
                            (:err err) (Result :err err)
          :schema $ quote $ Fn String
            -> $ Result Store String
          :tests $ [] $ %{} 'TestEntry (:name |cirru-edn-and-legacy-json-cirru)
            :code $ quote $ let
                short-bits $ [] true false false true
                expected-short $ decode-store $ {}
                  :states $ {} $ :cursor ([])
                  :code-array short-bits
                legacy-json "|[\"{}\",[\":states\",[\"{}\",[\":cursor\",[\"[]\"]],[\":data\",[\"{}\",[\":filter-size\",\"nil\"],[\":has-center?\",\"true\"]]]]],[\":code-array\",[\"[]\",\"true\",\"false\",\"false\",\"true\"]]]"
                legacy-expected $ decode-store $ {}
                  :states $ {}
                    :cursor $ []
                    :data $ {} (:filter-size None) (:has-center? true)
                  :code-array short-bits
              assert= (Result :ok store)
                parse-stored-store $ format-cirru-edn store
              assert= (Result :ok expected-short)
                parse-stored-store "|{} (:states ({} (:cursor ([])))) (:code-array ([] true false false true))"
              assert= (Result :ok legacy-expected) (parse-stored-store legacy-json)
              assert= true $ .err? $ parse-stored-store |not-a-valid-store
            :tags $ #{} :regression
        'read-filter $ %{} 'CodeEntry
          :code $ quote $ defn read-filter (raw)
            FilterState :filter-size
              match (get raw :filter-size)
                (:some value)
                  match (try-decode-map-as value 'Number)
                    (:ok number) (Some number)
                    (:err _) None
                (:none) None
              , :has-center? $ match (get raw :has-center?)
                (:some value) (decode-map-as value 'Bool)
                (:none) true
          :schema $ quote $ Fn (Map respo.schema/CoordKey V) (-> FilterState) (:generics V)
        'read-state-map $ %{} 'CodeEntry
          :code $ quote $ defn read-state-map (raw)
            decode-map-as raw $ Map respo.schema/CoordKey app.schema/StateValue
          :schema $ quote $ Fn Input
            -> $ Map respo.schema/CoordKey StateValue
            :generics Input
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states
              {} $ :cursor $ []
              , :code-array $ repeat false $ pow 2 9
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {}
        'count-bits $ %{} 'CodeEntry
          :code $ quote $ defn count-bits (n)
            .foldl (range 9) 0 $ fn (total index)
              + total $ bit-and 1 $ bit-shr n index
          :schema $ quote $ Fn Number (-> Number)
          :tests $ [] $ %{} 'TestEntry (:name |nine-bit-populations)
            :code $ quote $ do
              assert= (count-bits 0) 0
              assert= (count-bits 16) 1
              assert= (count-bits 511) 9
              assert=
                .foldl
                  map (range 512) count-bits
                  , 0 +
                , 2304
            :tags $ #{} :regression
        'update-selection $ %{} 'CodeEntry
          :code $ quote $ defn update-selection (codes size center? selected?)
            if (.none? size)
              repeat selected? $ pow 2 9
              map-indexed codes $ fn (index value)
                if
                  and
                    = (.unwrap size) (count-bits index)
                    = center? $ = 1 $ bit-and 1 (bit-shr index 4)
                  , selected? value
          :schema $ quote $ Fn (List Bool) (Option Number) Bool Bool
            -> $ List Bool
          :tests $ [] $ %{} 'TestEntry (:name |all-and-center-selection)
            :code $ quote $ let
                codes $ repeat false 512
              assert=
                update-selection ([] false false false false) None false true
                repeat true 512
              assert=
                .len $ filter
                  update-selection codes (Some 4) true true
                  fn (bit) bit
                , 56
              assert=
                .len $ filter
                  update-selection codes (Some 4) false true
                  fn (bit) bit
                , 70
              assert=
                .len $ filter
                  update-selection (repeat true 512) (Some 4) true false
                  fn (bit) bit
                , 456
            :tags $ #{} :regression
        'update-state-map $ %{} 'CodeEntry
          :code $ quote $ defn update-state-map (states cursor new-data)
            match (.first cursor)
              (:none) (.assoc states :data new-data)
              (:some key)
                let
                    child $ match (.get states key)
                      (:some existing)
                        match existing
                          (Map m) m
                          _ $ {}
                      (:none) ({})
                  .assoc states key $ update-state-map child (.rest cursor) new-data
          :schema $ quote $ Fn (Map respo.schema/CoordKey schema/StateValue) (List respo.schema/CoordKey) schema/StateValue
            -> $ Map respo.schema/CoordKey schema/StateValue
        'updater $ %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor data)
                assoc store :states $ update-state-map (:states store) cursor data
              (:filter edit)
                let
                    states $ :states store
                    cursor $ decode-map-as
                      .unwrap-or (&map:get states :cursor) ([])
                      List respo.schema/CoordKey
                    data $ schema/read-state-map $ .unwrap-or (&map:get states :data) ({})
                    next $ match edit
                      (:size size)
                        match size
                          (:some n) (assoc data :filter-size n)
                          (:none) (assoc data :filter-size None)
                      (:center center?) (assoc data :has-center? center?)
                  assoc store :states $ update-state-map states cursor next
              (:toggle index)
                assoc store :code-array $ assoc (:code-array store) index $ not
                  .unwrap $ get (:code-array store) index
              (:set-data codes)
                assoc store :code-array $ schema/checked-codes codes
              (:select size center?)
                assoc store :code-array $ update-selection (:code-array store) size center? true
              (:unselect size center?)
                assoc store :code-array $ update-selection (:code-array store) size center? false
              (:hydrate-storage raw) raw
          :schema $ quote $ Fn schema/Store schema/Op String Number (-> schema/Store)
          :tests $ []
            %{} 'TestEntry (:name |state-subtree-and-legacy-store)
              :code $ quote $ let
                  next $ updater schema/store
                    schema/Op :states ([] :panel)
                      {} $ :open? true
                    , |regression 0
                  short $ schema/decode-store $ {}
                    :states $ {} $ :cursor ([])
                    :code-array $ [] true false false true
                  m $ decode-map-as (:states next) (Map Dynamic Dynamic)
                  open-res $ match (&map:get m :panel)
                    (:none) (Result :err |missing)
                    (:some p)
                      match
                        &map:get
                          decode-map-as p $ Map Tag Dynamic
                          , :data
                        (:none) (Result :err |missing)
                        (:some d)
                          match
                            &map:get
                              decode-map-as d $ Map Tag Dynamic
                              , :open?
                            (:none) (Result :err |missing)
                            (:some v) (Result :ok v)
                assert= open-res $ Result :ok true
                assert=
                  .none? $ &map:get (:states next) :states
                  , true
                assert= (:code-array next) (:code-array schema/store)
                assert=
                  .len $ :code-array short
                  , 4
              :tags $ #{} :regression
            %{} 'TestEntry (:name |typed-filter-edits-preserve-legacy-fields)
              :code $ quote $ let
                  start $ schema/decode-store $ {}
                    :states $ {}
                      :cursor $ []
                      :data $ {} (:filter-size 2) (:has-center? true) (:legacy |keep)
                    :code-array $ [] true false false true
                  size-op $ schema/Op :filter $ schema/FilterEdit :size (Some 4)
                  sized $ updater start size-op |regression 0
                  centered $ updater sized
                    schema/Op :filter $ schema/FilterEdit :center false
                    , |regression 0
                  cleared $ updater centered
                    schema/Op :filter $ schema/FilterEdit :size None
                    , |regression 0
                  sized-m $ decode-map-as (:states sized) (Map Dynamic Dynamic)
                  cleared-m $ decode-map-as (:states cleared) (Map Dynamic Dynamic)
                  size-res $ match (&map:get sized-m :data)
                    (:none) (Result :err |missing)
                    (:some d)
                      match
                        &map:get
                          decode-map-as d $ Map Tag Dynamic
                          , :filter-size
                        (:none) (Result :err |missing)
                        (:some v) (Result :ok v)
                  center-res $ match (&map:get sized-m :data)
                    (:none) (Result :err |missing)
                    (:some d)
                      match
                        &map:get
                          decode-map-as d $ Map Tag Dynamic
                          , :has-center?
                        (:none) (Result :err |missing)
                        (:some v) (Result :ok v)
                  data-res $ match (&map:get cleared-m :data)
                    (:none) (Result :err |missing)
                    (:some v) (Result :ok v)
                assert= (Result :ok 4) size-res
                assert= (Result :ok true) center-res
                assert=
                  Result :ok $ {} (:filter-size None) (:has-center? false) (:legacy |keep)
                  , data-res
              :tags $ #{} :regression
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require (app.schema :as schema)
    'app.util $ %{} 'FileEntry
      :defs $ {}
        'RangeHost $ %{} 'CodeEntry
          :code $ quote $ deftrait RangeHost
            .select-node! $ Fn app.util/RangeHost js-ffi.browser/DomElementHost $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :select-node! |selectNode
          :schema $ quote Trait
        'SelectionHost $ %{} 'CodeEntry
          :code $ quote $ deftrait SelectionHost
            .remove-all-ranges! $ Fn app.util/SelectionHost $ -> Unit
            .add-range! $ Fn app.util/SelectionHost app.util/RangeHost $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:add-range! |addRange) (:remove-all-ranges! |removeAllRanges)
          :schema $ quote Trait
        'copy! $ %{} 'CodeEntry
          :code $ quote $ defn copy! (content) (browser/clipboard-write-text! content) &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'highlight-node! $ %{} 'CodeEntry
          :code $ quote $ defn highlight-node! (event)
            if-let
              target $ browser/event-target-element $ browser/event-host (:event event)
              let
                  selection $ js/getSelection
                when (js-present? selection)
                  let
                      selected-range $ js-cast (js/document.createRange) 'app.util/RangeHost
                      selected $ js-cast selection 'app.util/SelectionHost
                    .select-node! selected-range target
                    .remove-all-ranges! selected
                    .add-range! selected selected-range
                , &unit
              , &unit
          :schema $ quote $ Fn respo.schema/RespoEvent (-> Unit) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.util $ :require (js-ffi.browser :as browser)
