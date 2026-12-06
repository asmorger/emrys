-module(emrys_ffi).

-export([home/0, terminal/0, ask/1, remove_folder/1]).

%% The edge on Erlang. The command runs on Node (client record 0005); these
%% keep the edge compiling on Erlang (engine record 0002).
home() ->
    case os:getenv("HOME") of
        false -> <<".">>;
        Home -> unicode:characters_to_binary(Home)
    end.

%% Remove a folder only when it is empty: del_dir refuses a folder that holds
%% a file (engine record 0025).
remove_folder(Path) ->
    case file:del_dir(Path) of
        ok -> {ok, nil};
        {error, _} -> {error, nil}
    end.

terminal() ->
    proplists:get_value(terminal, io:getopts(), false) =:= true.

ask(Text) ->
    io:put_chars(Text),
    case io:get_line("") of
        eof -> {error, nil};
        {error, _} -> {error, nil};
        Line ->
            Binary = unicode:characters_to_binary(Line),
            {ok, string:trim(Binary, trailing, "\r\n")}
    end.
