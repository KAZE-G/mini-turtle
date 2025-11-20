
/* Parsing for mini-Turtle */

%{
  open Ast

%}

/* Declaration of tokens */

%token EOF
%token FORWARD

%token <int> INT
%token PLUS MINUS TIMES DIV
%token LPAREN RPAREN
%token LBRACE RBRACE

%token PENUP PENDOWN
%token TURNLEFT TURNRIGHT
%token COLOR
%token BLACK WHITE RED GREEN BLUE

%token <string> IDENT
%token REPEAT
%token DEF
%token COMMA
%token IF ELSE

/* To be completed */

/* Priorities and associativity of tokens */
%left PLUS MINUS
%left TIMES DIV
%right UMINUS

/* To be completed */

/* Axiom of the grammar */
%start prog

/* Type of values ​​returned by the parser */
%type <Ast.program> prog

%%

/* Production rules of the grammar */

prog:
  defs stmts EOF
    { { defs = $1; main = Sblock $2 } }
;

defs:
  | /* 空 */      { [] }
  | def defs      { $1 :: $2 }
;

def:
  DEF IDENT LPAREN formals_opt RPAREN stmt
    { { name = $2; formals = $4; body = $6 } }
;

formals_opt:
  | /* 空 */        { [] }
  | formal_list      { $1 }
;

formal_list:
  | IDENT                    { [$1] }
  | IDENT COMMA formal_list  { $1 :: $3 }
;

stmts:
  | /* 空 */              { [] }
  | stmt stmts            { $1 :: $2 }
;

stmt:
  | FORWARD expr
      { Sforward $2 }
  | PENUP
      { Spenup }
  | PENDOWN
      { Spendown }
  | TURNLEFT expr
      { Sturn $2 }          /* 以左轉為正 */
  | TURNRIGHT expr
      { Sturn (Ebinop (Sub, Econst 0, $2)) }
  | COLOR color
      { Scolor $2 }
  | LBRACE stmts RBRACE
      { Sblock $2 }
  | REPEAT expr stmt
      { Srepeat ($2, $3) }

  (* repeat *)
  | REPEAT expr stmt           { Srepeat ($2, $3) }

  (* if / if-else *)
  | IF expr stmt               { Sif ($2, $3, Sblock []) }
  | IF expr stmt ELSE stmt     { Sif ($2, $3, $5) }
  
  | IDENT LPAREN actuals_opt RPAREN
      { Scall ($1, $3) }
;

actuals_opt:
  | /* 空 */        { [] }
  | actual_list     { $1 }
;

actual_list:
  | expr                    { [$1] }
  | expr COMMA actual_list  { $1 :: $3 }
;

expr:
  | INT
      { Econst $1 }
  | IDENT
      { Evar $1 }
  | expr PLUS expr
      { Ebinop (Add, $1, $3) }
  | expr MINUS expr
      { Ebinop (Sub, $1, $3) }
  | expr TIMES expr
      { Ebinop (Mul, $1, $3) }
  | expr DIV expr
      { Ebinop (Div, $1, $3) }
  | MINUS expr %prec UMINUS
      { Ebinop (Sub, Econst 0, $2) }
  | LPAREN expr RPAREN
      { $2 }
;

color:
  | BLACK  { Turtle.black }
  | WHITE  { Turtle.white }
  | RED    { Turtle.red }
  | GREEN  { Turtle.green }
  | BLUE   { Turtle.blue }
;

/* To be completed */
