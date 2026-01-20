:- module(engine, [
    reset/0,
    run_wizard/0,
    get/2,
    set/2
]).

:- use_module(library(readutil)).

:- dynamic answer/2.

reset :-
    retractall(answer(_, _)).

get(Key, Value) :-
    answer(Key, Value).

set(Key, Value) :-
    retractall(answer(Key, _)),
    assertz(answer(Key, Value)).

run_wizard :-
    nl, writeln("=== Questionnaire SBC: Choix de stack ==="),
    nl, writeln("Réponds aux questions (choix 1..n)."),
    nl,

    % Contexte
    ask_enum(nature, "Contexte du projet ?", [
        academique-"Académique",
        professionnel-"Professionnel"
    ]),
    ask_enum(team_size, "Taille de l'équipe ?", [
        solo-"Solo (1 personne)",
        petite_equipe-"Petite équipe (2-3)",
        equipe_large-"Équipe large (4+)"
    ]),
    ask_enum(deadline, "Délai ?", [
        court-"Court (ex: <= 1 mois)",
        moyen-"Moyen (1-3 mois)",
        long-"Long (plus de 3 mois)"
    ]),
    ask_enum(budget, "Budget ?", [
        faible-"Faible",
        moyen-"Moyen",
        eleve-"Élevé"
    ]),

    % Projet
    ask_enum(project_type, "Type d'application ?", [
        ecommerce-"E-commerce",
        api-"API / Backend service",
        dashboard-"Dashboard / BI",
        crud-"Application CRUD",
        vitrine-"Site vitrine",
        saas-"SaaS",
        autre-"Autre"
    ]),

    % Exigences
    ask_enum(transactions, "Niveau de transactions (commandes, paiements, etc.) ?", [
        faibles-"Faibles",
        moyennes-"Moyennes",
        fortes-"Fortes"
    ]),
    ask_enum(data_structure, "Structure des données ?", [
        structurees-"Structurées (tables, relations)",
        semi_structurees-"Semi-structurées (documents, champs variables)",
        variables-"Très variables (schéma change souvent)"
    ]),
    ask_enum(seo, "Importance du SEO (référencement) ?", [
        faible-"Faible",
        moyen-"Moyen",
        fort-"Fort"
    ]),
    ask_enum(ui_complexity, "Complexité de l'interface (écrans, filtres, données) ?", [
        faible-"Faible",
        moyenne-"Moyenne",
        elevee-"Élevée"
    ]),
    ask_yes_no(data_variety, "Données très variées selon les écrans (oui/non) ?"),
    ask_yes_no(realtime, "Besoin temps réel (notifications, chat) (oui/non) ?"),
    ask_yes_no(need_integrations, "Intégrations externes (paiement, email, storage) (oui/non) ?"),

    % Backend besoin
    ask_yes_no(need_api, "Le projet expose une API (oui/non) ?"),
    ask_yes_no(need_crud_fast, "Besoin CRUD très rapide (admin, scaffolding) (oui/non) ?"),

    % Sécurité
    ask_enum(security_level, "Niveau de sécurité attendu ?", [
        basique-"Basique",
        standard-"Standard",
        elevee-"Élevée"
    ]),
    ask_yes_no(want_sso, "Besoin SSO / OAuth2 / OIDC (oui/non) ?"),

    % Contraintes entreprise
    ask_yes_no(oracle_constraint, "Contrainte Oracle imposée (oui/non) ?"),
    ask_yes_no(service_to_service, "Communication inter-services (microservices) (oui/non) ?"),

    % Compétences
    ask_enum(backend_skill, "Compétence principale backend ?", [
        java-"Java",
        python-"Python",
        php-"PHP",
        js_ts-"JavaScript/TypeScript",
        csharp-"C#",
        autre-"Autre"
    ]),
    ask_enum(frontend_skill, "Compétence principale frontend ?", [
        react-"React",
        vue-"Vue.js",
        angular-"Angular",
        autre-"Autre / pas décidé"
    ]),
    ask_enum(devops_skill, "Niveau DevOps ?", [
        faible-"Faible",
        moyen-"Moyen",
        eleve-"Élevé"
    ]),

    % Objectif principal
    ask_enum(objective, "Objectif principal ?", [
        simplicite-"Simplicité et cohérence",
        prototype_rapide-"Prototype rapide",
        structure-"Structure et maintenabilité",
        ui_riche-"UI riche",
        apprendre_jenkins-"Apprendre / utiliser Jenkins"
    ]),

    % CI/CD
    ask_yes_no(want_ci, "Souhaites-tu une CI/CD (oui/non) ?"),
    ask_yes_no(jenkins_imposed, "Jenkins imposé (oui/non) ?"),

    nl, writeln("Questionnaire terminé."),
    nl.

ask_enum(Key, Prompt, Options) :-
    ( get(Key, _) ->
        true
    ;   nl, writeln(Prompt),
        print_options(Options, 1),
        read_choice(Index),
        nth1(Index, Options, Value- _Label),
        set(Key, Value)
    ).

ask_yes_no(Key, Prompt) :-
    ( get(Key, _) ->
        true
    ;   nl, write(Prompt), nl,
        writeln("1) oui"),
        writeln("2) non"),
        read_choice(Index),
        ( Index =:= 1 -> set(Key, oui)
        ; Index =:= 2 -> set(Key, non)
        ; fail
        )
    ).

print_options([], _).
print_options([Value-Label|Rest], N) :-
    format("~d) ~w~n", [N, Label]),
    N2 is N + 1,
    print_options(Rest, N2).


read_choice(Index) :-
    repeat,
    write("Choix: "),
    read_line_to_string(user_input, S),
    normalize_space(string(T), S),
    (   T = "" ->
        writeln("Entrée vide, réessaie."),
        fail
    ;   catch(number_string(N, T), _, fail) ->
        Index is integer(N),
        Index > 0
    ;   writeln("Entrée invalide, tape un numéro."),
        fail
    ),
    !.
