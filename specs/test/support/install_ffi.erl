-module(install_ffi).

-export([put/2, get/1]).

%% A value of the test process: the answers that are left, and what the
%% person saw. A run of `emrys install` asks in the same process.
put(Key, Value) ->
    erlang:put({install_ffi, Key}, Value),
    nil.

get(Key) ->
    case erlang:get({install_ffi, Key}) of
        undefined -> {error, nil};
        Value -> {ok, Value}
    end.
