:- module(recommender, [recommend_all/2]).

:- use_module(engine).
:- use_module(kb_rules).

recommend_all(Stack, Trace) :-
    choose(architecture, Arch, ArchTrace),

    choose(database, DB, DBTrace),
    db_type_from_sgbd(DB, DBType),
    db_alternative(DB, AltDB),

    choose(backend, Backend, BackendTrace),

    choose(frontend_base, FrontBase, FrontTrace),
    frontend_rendering(FrontBase, RenderMode, Meta, FrontRenderTrace),

    choose(communication, ApiStyle, CommTrace),
    realtime_integration(Integration, RealtimeTrace),

    devops_minimal(DevTools, DevTrace),

    choose(cicd, CICD, CicdTrace),
    choose(kubernetes, K8S, K8sTrace),

    choose(auth, Auth, AuthTrace),

    warnings(Warnings, WarnTrace),

    Stack = stack{
        architecture: Arch,
        database: db{type: DBType, sgbd: DB, alternative: AltDB},
        backend: Backend,
        frontend: frontend{framework: FrontBase, rendu: RenderMode, meta: Meta},
        communication: comm{api: ApiStyle, realtime: Integration},
        devops: devops{tools: DevTools, cicd: CICD, kubernetes: K8S},
        auth: Auth,
        warnings: Warnings
    },

    append([
        ArchTrace, DBTrace, BackendTrace, FrontTrace, FrontRenderTrace,
        CommTrace, RealtimeTrace, DevTrace, CicdTrace, K8sTrace, AuthTrace, WarnTrace
    ], Trace).


choose(Component, Recommendation, Trace) :-
    findall(cand(P, Rec, Id, Expl),
        ( kb_rules:rule(Component, Rec, Id, P, Conds, Expl),
          conds_hold(Conds)
        ),
        Cands),
    ( Cands = [] ->
        Recommendation = none,
        Trace = [trace(Component, 'NO-RULE', 0, none, "Aucune r�gle applicable.")]
    ; sort_candidates(Cands, [cand(P1, Rec1, Id1, Expl1)|Rest]),
      Recommendation = Rec1,
      ( select_alt(Rec1, Rest, cand(P2, Rec2, Id2, Expl2)) ->
            string_concat("Alternative: ", Expl2, AltExpl),
            Trace = [
                trace(Component, Id1, P1, Rec1, Expl1),
                trace(Component, Id2, P2, Rec2, AltExpl)
            ]
      ; Trace = [trace(Component, Id1, P1, Rec1, Expl1)]
      )
    ).

select_alt(_Primary, [], _) :- fail.
select_alt(Primary, [cand(P, Rec, Id, Expl)|_], cand(P, Rec, Id, Expl)) :-
    Rec \= Primary,
    !.
select_alt(Primary, [_|Rest], Alt) :-
    select_alt(Primary, Rest, Alt).

sort_candidates(Cands, Sorted) :-
    predsort(compare_cand, Cands, Sorted).

compare_cand(Order, cand(P1, _, _, _), cand(P2, _, _, _)) :-
    compare(Order0, P2, P1),  % tri desc
    ( Order0 = '=' -> Order = '=' ; Order = Order0 ).

conds_hold([]).
conds_hold([C|Cs]) :-
    cond_hold(C),
    conds_hold(Cs).

cond_hold(eq(Key, Val)) :-
    engine:get(Key, Val).
cond_hold(in(Key, Vals)) :-
    engine:get(Key, V),
    memberchk(V, Vals).
cond_hold(any(List)) :-
    member(C, List),
    cond_hold(C),
    !.
cond_hold(not(C)) :-
    \+ cond_hold(C).


% -------------------------
% R�gles d�riv�es
% -------------------------
db_type_from_sgbd(mongodb, nosql) :- !.
db_type_from_sgbd(_, relationnelle).

db_alternative(postgresql, mysql) :-
    engine:get(transactions, fortes),
    engine:get(objective, simplicite),
    !.
db_alternative(_, none).

frontend_rendering(FrontBase, ssr, nextjs,
    [trace(frontend_render, 'R-FE-SSR-NEXT', 90, nextjs, "SEO fort + React: SSR via Next.js.")]) :-
    engine:get(seo, fort),
    FrontBase = react,
    !.
frontend_rendering(FrontBase, ssr, nuxt,
    [trace(frontend_render, 'R-FE-SSR-NUXT', 90, nuxt, "SEO fort + Vue: SSR via Nuxt.")]) :-
    engine:get(seo, fort),
    FrontBase = vuejs,
    !.
frontend_rendering(_FrontBase, spa, none,
    [trace(frontend_render, 'R-FE-RENDER-DEF', 10, spa, "SPA par d�faut (SEO non critique ou SSR non activ�).")]).

realtime_integration(websocket,
    [trace(realtime, 'R-RT-WS', 80, websocket, "Temps r�el demand�: WebSocket recommand�.")]) :-
    engine:get(realtime, oui),
    !.
realtime_integration(none,
    [trace(realtime, 'R-RT-NONE', 10, none, "Pas de temps r�el: pas de WebSocket.")]) :-
    engine:get(realtime, non),
    !.

devops_minimal([git, docker, docker_compose],
    [trace(devops_min, 'R-DEV-MIN', 100, docker_compose, "Socle minimal: Git + Docker + Docker Compose.")]).

warnings(Warnings, Trace) :-
    findall(W, warning(W), Ws),
    ( Ws = [] ->
        Warnings = [],
        Trace = [trace(warnings, 'R-WARN-NONE', 10, none, "Aucune alerte.")]
    ; Warnings = Ws,
      Trace = [trace(warnings, 'R-WARN', 50, warnings, "Alertes d�tect�es selon le contexte.")]
    ).

warning("GraphQL ajoute de la complexit� (sch�ma, s�curit�, performance).") :-
    engine:get(ui_complexity, elevee),
    engine:get(data_variety, oui).

warning("Oracle rarement justifi� en mini-projet si non impos�.") :-
    engine:get(nature, academique),
    engine:get(oracle_constraint, non).




























