-module(terminal_ffi).

-export([new_folder/0]).

%% The path of a folder that no other test has, in the folder of the system
%% for temporary files. With no process: a test of the command line starts
%% enough of them.
new_folder() ->
    Root = first([os:getenv("TMPDIR"), os:getenv("TEMP"), "/tmp"]),
    Name = "emrys-" ++ os:getpid() ++ "-" ++ integer_to_list(erlang:unique_integer([positive])),
    unicode:characters_to_binary(filename:join(Root, Name)).

first([false | Rest]) -> first(Rest);
first([Found | _]) -> Found.
