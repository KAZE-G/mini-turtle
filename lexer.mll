
(* Lexical analyser for mini-Turtle *)

{
  open Lexing
  open Parser

  (* raise exception to report a lexical error *)
  exception Lexing_error of string

  (* note : remember to call the Lexing.new_line function
at each carriage return ('\n' character) *)

}

rule token = parse
  (* ignore space / tab / rn *)
  | [' ' '\t' '\r' '\n']  { token lexbuf }
  (* ignore single line comment *)
  | "//" [^ '\n']*        { token lexbuf }
  (* block comment *)
  | "(*"                  { comment lexbuf }

  | '{'  { LBRACE }
  | '}'  { RBRACE }
  | '('  { LPAREN }
  | ')'  { RPAREN }
  | ','  { COMMA }

    (* const int *)
  | ['0'-'9']+
      { INT (int_of_string (Lexing.lexeme lexbuf)) }
  | '+'  { PLUS }
  | '-'  { MINUS }
  | '*'  { TIMES }
  | '/'  { DIV }

  (* key word *)
  | "forward"   { FORWARD }
  | "penup"     { PENUP }
  | "pendown"   { PENDOWN }
  | "turnleft"  { TURNLEFT }
  | "turnright" { TURNRIGHT }

  | "color" { COLOR }
  | "black" { BLACK }
  | "white" { WHITE }
  | "red"   { RED }
  | "green" { GREEN }
  | "blue"  { BLUE }

  | "repeat"  { REPEAT }
  | "if"    { IF }
  | "else"  { ELSE }

  | "def"  { DEF }

  (* kw var *)
  | ['a'-'z' 'A'-'Z']['a'-'z' 'A'-'Z' '0'-'9' '_']*
      { IDENT (Lexing.lexeme lexbuf) }

  (* ret EOF token *)
  | eof                   { EOF }

  (* others *)
  | _ as c                { raise (Lexing_error ("Unexpected character: " ^ String.make 1 c)) }

and comment = parse
  | "*)"                  { token lexbuf }      (* return to main lexer *)
  | eof                   { raise (Lexing_error "Unterminated comment") }
  | _                     { comment lexbuf }
