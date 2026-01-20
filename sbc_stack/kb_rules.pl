:- module(kb_rules, [rule/6]).

/*
rule(Component, Recommendation, RuleId, Priority, Conditions, Explanation).

- Component: architecture | database | backend | frontend_base | communication | cicd | kubernetes | auth
- Recommendation: terme (ex: monolithe, postgresql, spring_boot, rest, github_actions, non, jwt_sessions)
- Conditions: liste de conditions (AND)
  Conditions support�es:
    eq(Key, Value)
    in(Key, [V1,V2,...])
    any([Cond1,Cond2,...])         % OR
    not(Cond)
- Priority: entier, plus grand = plus prioritaire
*/

% -------------------------
% Architecture
% -------------------------
rule(architecture, monolithe, 'R-ARCH-01', 100,
     [eq(nature, academique), eq(team_size, solo)],
     "Solo acad�mique: privil�gier la simplicit� (monolithe).").

rule(architecture, monolithe, 'R-ARCH-02', 90,
     [eq(deadline, court)],
     "D�lai court: monolithe recommand� pour livrer vite.").

rule(architecture, microservices, 'R-ARCH-03', 60,
     [eq(nature, professionnel), eq(team_size, equipe_large), eq(service_to_service, oui)],
     "Contexte pro + �quipe large + inter-services: microservices envisageables.").

rule(architecture, monolithe, 'R-ARCH-DEF', 10,
     [],
     "Par d�faut: monolithe (choix le plus simple et coh�rent).").



rule(database, oracle, 'R-DB-ORACLE', 110,
     [eq(nature, professionnel), eq(oracle_constraint, oui)],
     "Contrainte Oracle en contexte professionnel: Oracle recommand�.").

rule(database, postgresql, 'R-DB-PG-01', 100,
     [eq(transactions, fortes), eq(data_structure, structurees)],
     "Transactions fortes + donn�es structur�es: PostgreSQL recommand�.").

rule(database, mongodb, 'R-DB-MONGO-01', 90,
     [any([eq(data_structure, semi_structurees), eq(data_structure, variables)])],
     "Donn�es semi-structur�es ou sch�ma variable: MongoDB recommand� (NoSQL).").

rule(database, mysql, 'R-DB-MYSQL-ALT', 80,
     [eq(transactions, fortes), eq(objective, simplicite)],
     "Simplicit�: MySQL acceptable en alternative relationnelle.").

rule(database, postgresql, 'R-DB-DEF', 10,
     [],
     "Par d�faut: PostgreSQL (bon compromis g�n�ral).").


rule(backend, spring_boot, 'R-BE-JAVA', 100,
     [eq(backend_skill, java)],
     "Comp�tence Java: Spring Boot recommand�.").

rule(backend, django, 'R-BE-DJANGO', 95,
     [eq(backend_skill, python), eq(need_crud_fast, oui)],
     "Python + CRUD rapide: Django recommand� (productif, admin/ORM).").

rule(backend, fastapi, 'R-BE-FASTAPI', 90,
     [eq(backend_skill, python), eq(need_api, oui), not(eq(need_crud_fast, oui))],
     "Python + API: FastAPI recommand� (API moderne et rapide).").

rule(backend, laravel, 'R-BE-LARAVEL', 100,
     [eq(backend_skill, php)],
     "Comp�tence PHP: Laravel recommand� (productif).").

rule(backend, nestjs, 'R-BE-NEST', 95,
     [eq(backend_skill, js_ts), eq(objective, structure)],
     "JS/TS + besoin de structure: NestJS recommand�.").

rule(backend, express, 'R-BE-EXPRESS', 85,
     [eq(backend_skill, js_ts), any([eq(objective, prototype_rapide), eq(deadline, court)])],
     "JS/TS + prototype rapide ou d�lai court: Express recommand� (simple).").

rule(backend, aspnet_core, 'R-BE-ASPNET', 100,
     [eq(backend_skill, csharp)],
     "Comp�tence C#: ASP.NET Core recommand�.").

rule(backend, nestjs, 'R-BE-DEF', 10,
     [],
     "Par d�faut: NestJS (structure correcte pour un backend).").


% -------------------------
% Frontend (base framework)
% -------------------------
rule(frontend_base, vuejs, 'R-FE-VUE-01', 95,
     [eq(frontend_skill, vue)],
     "Comp�tence Vue: Vue.js recommand�.").

rule(frontend_base, react, 'R-FE-REACT-01', 95,
     [eq(frontend_skill, react)],
     "Comp�tence React: React recommand�.").

rule(frontend_base, angular, 'R-FE-ANG-01', 90,
     [eq(frontend_skill, angular)],
     "Comp�tence Angular: Angular recommand�.").

rule(frontend_base, vuejs, 'R-FE-VUE-SIMPLE', 80,
     [eq(objective, simplicite)],
     "Objectif simplicit�: Vue.js recommand� (souvent rapide � prendre en main).").

rule(frontend_base, react, 'R-FE-REACT-UI', 80,
     [eq(objective, ui_riche)],
     "Objectif UI riche: React recommand� (�cosyst�me large).").

rule(frontend_base, react, 'R-FE-DEF', 10,
     [],
     "Par d�faut: React (�cosyst�me large).").


% -------------------------
% Communication API
% -------------------------
rule(communication, graphql, 'R-COM-GQL', 90,
     [eq(ui_complexity, elevee), eq(data_variety, oui)],
     "UI complexe + donn�es vari�es: GraphQL envisageable (mais plus complexe).").

rule(communication, grpc, 'R-COM-GRPC', 70,
     [eq(nature, professionnel), eq(service_to_service, oui)],
     "Contexte professionnel + inter-services: gRPC possible (cas avanc�).").

rule(communication, rest, 'R-COM-REST-DEF', 10,
     [],
     "Par d�faut: REST (simple et standard).").


% -------------------------
% CI/CD
% -------------------------
rule(cicd, jenkins, 'R-CICD-JENKINS', 100,
     [any([eq(objective, apprendre_jenkins), eq(jenkins_imposed, oui)])],
     "Jenkins: choisi car impos� ou objectif d'apprentissage.").

rule(cicd, github_actions, 'R-CICD-GHA', 80,
     [eq(want_ci, oui), not(eq(jenkins_imposed, oui)), not(eq(objective, apprendre_jenkins))],
     "CI/CD souhait�e: GitHub Actions recommand� (l�ger pour mini-projet).").

rule(cicd, none, 'R-CICD-NONE', 10,
     [eq(want_ci, non)],
     "CI/CD non demand�e: aucune pipeline configur�e.").


% -------------------------
% Kubernetes
% -------------------------
rule(kubernetes, non, 'R-K8S-NO-ACA', 100,
     [eq(nature, academique)],
     "Contexte acad�mique: Kubernetes g�n�ralement surdimensionn�.").

rule(kubernetes, oui, 'R-K8S-YES-PRO', 60,
     [eq(nature, professionnel), eq(team_size, equipe_large), eq(devops_skill, eleve)],
     "Contexte pro + �quipe large + DevOps avanc�: Kubernetes envisageable.").

rule(kubernetes, non, 'R-K8S-DEF', 10,
     [],
     "Par d�faut: pas de Kubernetes.").


% -------------------------
% Auth
% -------------------------
rule(auth, oidc_keycloak, 'R-AUTH-OIDC', 100,
     [any([eq(want_sso, oui), eq(security_level, elevee)])],
     "SSO ou s�curit� �lev�e: OIDC recommand� (ex: Keycloak).").

rule(auth, jwt_sessions, 'R-AUTH-JWT', 70,
     [eq(security_level, basique), eq(nature, academique)],
     "Mini-projet acad�mique et s�curit� basique: JWT ou sessions suffisent.").

rule(auth, jwt_sessions, 'R-AUTH-DEF', 10,
     [],
     "Par d�faut: JWT ou sessions (simple).").
