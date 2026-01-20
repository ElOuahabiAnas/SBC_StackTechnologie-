:- module(main, [run/0]).

:- use_module(engine).
:- use_module(recommender).
:- use_module(ui).

run :-
    engine:reset,
    ui:banner,
    engine:run_wizard,
    recommender:recommend_all(Stack, Trace),
    ui:print_result(Stack, Trace).


:- initialization(run, main).
