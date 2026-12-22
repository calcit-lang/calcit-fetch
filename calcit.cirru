
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |fetch
  :entries $ {} $ :default
    {} (:init-fn 'fetch.test/main!) (:mode :native) (:reload-fn 'fetch.test/reload!) (:target :native)
      :modules $ []
  :files $ {}
    'fetch.core $ %{} 'FileEntry
      :defs $ {}
        'QueryParam $ %{} 'CodeEntry
          :code $ quote $ defstruct QueryParam (:key fetch.core/RequestKey) (:value String)
          :schema $ quote StructDef
        'RequestKey $ %{} 'CodeEntry
          :code $ quote $ defunion RequestKey String Tag
          :schema $ quote UnionDef
        'RequestMethod $ %{} 'CodeEntry
          :code $ quote $ defenum RequestMethod (:get) (:post) (:put) (:patch) (:delete)
          :schema $ quote EnumDef
        'RequestOptions $ %{} 'CodeEntry
          :code $ quote $ defstruct RequestOptions (:method fetch.core/RequestMethod)
            :headers $ Map fetch.core/RequestKey String
            :query $ List fetch.core/QueryParam
            :body String
            :timeout-ms Number
          :schema $ quote StructDef
        'RequestWireValue $ %{} 'CodeEntry
          :code $ quote $ defunion RequestWireValue Tag String Number (Map fetch.core/RequestKey String)
            List $ Tuple fetch.core/RequestKey String
          :schema $ quote UnionDef
        'default-options $ %{} 'CodeEntry
          :code $ quote $ def default-options
            RequestOptions :method (RequestMethod :get) :headers ({}) :query ([]) :body | :timeout-ms 30000
          :schema $ quote RequestOptions
        'fetch $ %{} 'CodeEntry
          :doc "|Starts one cancellable native HTTP request. Params: url, options (nil or a map with method, headers, query, body, and :timeout-ms from 1 to 300000), callback receiving Result<String, String>. Returns FfiTask; use .cancel! or .cancel-with! to interrupt the network request and suppress stale callback delivery."
          :code $ quote $ defn fetch (url options cb)
            ffi:task $ &call-dylib-edn-fn (get-dylib-path |/dylibs/libcalcit_http) |fetch url options cb
          :examples $ []
            quote $ fetch |http://127.0.0.1:1/demo
              {} $ :timeout-ms 50
              fn (result)
                match result
                  (:ok text) (println text)
                  (:err message) (eprintln message)
            quote $ let
                task $ fetch |http://127.0.0.1:1/demo
                  {} $ :timeout-ms 50
                  fn (result)
                    match result
                      (:ok text) (println text)
                      (:err message) (eprintln message)
              task.cancel-with! :superseded
          :ffi $ {} (:backend :native) (:invoke :async) (:kind :async-request) (:symbol |fetch) (:transport :async-task-v1)
          :schema $ quote $ Fn String Dynamic
            Fn (Result String String) (-> Unit)
            -> FfiTask
            :open :decode
        'fetch-request $ %{} 'CodeEntry
          :code $ quote $ defn fetch-request (url options cb)
            fetch url (request-options->wire options) cb
          :schema $ quote $ Fn String RequestOptions
            Fn (Result String String) (-> Unit)
            -> FfiTask
        'request-options->wire $ %{} 'CodeEntry
          :code $ quote $ defn request-options->wire (options)
            {}
              :method $ match (:method options)
                (:get) :GET
                (:post) :POST
                (:put) :PUT
                (:patch) :PATCH
                (:delete) :DELETE
              :headers $ :headers options
              :query $ .map (:query options)
                fn (param)
                  fn-type $ Fn QueryParam $ -> (Tuple RequestKey String)
                  [] (:key param) (:value param)
              :body $ :body options
              :timeout-ms $ :timeout-ms options
          :schema $ quote $ Fn RequestOptions
            -> $ Map Tag RequestWireValue
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fetch.core $ :require
          fetch.$meta :refer $ calcit-dirname
          fetch.util :refer $ get-dylib-path
    'fetch.test $ %{} 'FileEntry
      :defs $ {}
        'main! $ %{} 'CodeEntry (:doc "|Runs fetch module demo cases.")
          :code $ quote $ defn main! () (run-tests)
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'reload! $ %{} 'CodeEntry (:doc "|Hot reload hook for development.")
          :code $ quote $ defn reload! () &unit
          :schema $ quote $ Fn (-> Unit)
        'run-tests $ %{} 'CodeEntry
          :doc "|Prints module info; the historical HTTP request example remains commented out."
          :code $ quote $ defn run-tests () (println "|%%%% test for lib") (println calcit-filename calcit-dirname)
            ; fetch |http://localhost:4000/demo
              {} (:method :POST)
                :headers $ {} $ :a |b
                :query $ [] ([] :a |b) ([] :c |d)
                :body "|Some body"
              fn (info)
                match info
                  (:ok text) (println text)
                  (:err e) (println |Err e)
            println "|sent request"
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fetch.test $ :require
          fetch.core :refer $ fetch
          fetch.$meta :refer $ calcit-dirname calcit-filename
    'fetch.util $ %{} 'FileEntry
      :defs $ {}
        'get-dylib-ext $ %{} 'CodeEntry
          :doc "|Resolves platform-specific dylib extension for the current OS."
          :code $ quote $ defmacro get-dylib-ext ()
            match (&get-os) (:macos |.dylib) (:windows |.dll) (_ |.so)
          :schema $ quote $ Macro
            -> $ Expr String
            :capabilities :platform-read
        'get-dylib-path $ %{} 'CodeEntry
          :doc "|Builds a dylib path relative to current module directory."
          :code $ quote $ defn get-dylib-path (p)
            str (or-current-path calcit-dirname) p $ get-dylib-ext
          :schema $ quote $ Fn String (-> String)
        'or-current-path $ %{} 'CodeEntry
          :doc "|Normalizes blank directory path to current directory marker."
          :code $ quote $ defn or-current-path (p)
            if (blank? p) |. p
          :schema $ quote $ Fn String (-> String)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fetch.util $ :require
          fetch.$meta :refer $ calcit-dirname
