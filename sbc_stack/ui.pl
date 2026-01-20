:- module(ui, [banner/0, print_result/2]).

banner :-
    nl,
    writeln("#############################################"),
    writeln("#  SBC: Recommandation de stack technologique #"),
    writeln("#############################################"),
    nl.

print_result(Stack, Trace) :-
    nl, writeln("=== Résultat: Stack recommandée ==="),
    print_architecture(Stack),
    print_database(Stack),
    print_backend(Stack),
    print_frontend(Stack),
    print_communication(Stack),
    print_devops(Stack),
    print_auth(Stack),
    print_warnings(Stack),

    nl, writeln("=== Justifications (règles appliquées) ==="),
    print_trace(Trace),
    nl.

print_architecture(Stack) :-
    Arch = Stack.architecture,
    format("- Architecture: ~w~n", [Arch]).

print_database(Stack) :-
    DB = Stack.database,
    format("- Base de données: ~w -> ~w~n", [DB.type, DB.sgbd]),
    ( DB.alternative \= none ->
        format("  Alternative possible: ~w~n", [DB.alternative])
    ; true
    ).

print_backend(Stack) :-
    format("- Backend: ~w~n", [Stack.backend]).

print_frontend(Stack) :-
    F = Stack.frontend,
    format("- Frontend: ~w~n", [F.framework]),
    format("  Rendu: ~w~n", [F.rendu]),
    ( F.meta \= none ->
        format("  Meta-framework: ~w~n", [F.meta])
    ; true
    ).

print_communication(Stack) :-
    C = Stack.communication,
    format("- Communication API: ~w~n", [C.api]),
    ( C.realtime \= none ->
        format("  Temps réel: ~w~n", [C.realtime])
    ; writeln("  Temps réel: aucun")
    ).

print_devops(Stack) :-
    D = Stack.devops,
    format("- DevOps outils: ~w~n", [D.tools]),
    format("  CI/CD: ~w~n", [D.cicd]),
    format("  Kubernetes: ~w~n", [D.kubernetes]).

print_auth(Stack) :-
    format("- Authentification: ~w~n", [Stack.auth]).

print_warnings(Stack) :-
    W = Stack.warnings,
    ( W = [] ->
        writeln("- Alertes: aucune")
    ; writeln("- Alertes:"),
      print_list(W, 1)
    ).

print_list([], _).
print_list([H|T], N) :-
    format("  ~d) ~w~n", [N, H]),
    N2 is N + 1,
    print_list(T, N2).

print_trace([]).
print_trace([trace(Component, RuleId, Priority, Rec, Expl)|Rest]) :-
    format("* [~w] ~w (prio=~d) -> ~w~n  ~w~n",
        [Component, RuleId, Priority, Rec, Expl]),
    print_trace(Rest).
