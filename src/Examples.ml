(*
 * Examples.ml
 *
 * This file is part of the OCamlFLAT library
 *
 * LEAFS project (partially supported by the OCaml Software Foundation) [2020/21]
 * FACTOR project (partially supported by the Tezos Foundation) [2019/20]
 *
 * NOVA LINCS - NOVA Laboratory for Computer Science and Informatics
 * Dept. de Informatica, FCT, Universidade Nova de Lisboa.
 *
 * This software is distributed under the terms of the GPLv3 license.
 * See the included LICENSE file for details.
 *
 *  Written by João Gonçalves (jg)
 *)

(*
 * ChangeLog:
 *
 * dec/2020 (amd) - Collected the examples in a single module.
 * sep/2019 (jg) - Initial version, each example in an individual file.
 *)

(*
 * Description: A set of good predefined examples.
 *
 * TODO: Check if these examples are really good and improve.
 *)

module type ExamplesSig =
sig
	val examples : string list
	val example : string -> string
	val jsonExample : string -> JSon.t
	val see : string -> unit
end

module Examples : ExamplesSig =
struct
	(* Entity definitions *)

	let dfa_1 = {| {
			kind : "finite automaton",
			description : "this is an example",
			name : "dfa_1",
			alphabet: ["a", "b"],
			states : ["START", "A", "B", "C"],
			initialState : "START",
			transitions : [
					["START", "a", "A"], ["A", "b", "B"], ["B", "a", "C"], ["C", "b", "B"],
					["C", "a", "A"]
				],
			acceptStates : ["START", "B", "C"]
		} |}

	let dfa_2 = {| {
			kind : "finite automaton",
			description : "this is an example",
			name : "dfa_2",
			alphabet: ["0", "1"],
			states : ["START", "1", "2", "3"],
			initialState : "START",
			transitions : [
				["START", "1", "1"], ["1", "1", "START"], ["1", "0", "2"], ["2", "0", "1"],
				["2", "1", "3"], ["3", "1", "2"], ["3", "0", "START"], ["START", "0", "3"]
			],
			acceptStates : ["1"]
			} |}

	let dfa_astar = {| {
			kind : "finite automaton",
			description : "this is an example",
			name : "dfa_astar",
			alphabet: ["a"],
			states : ["START"],
			initialState : "START",
			transitions : [
				["START", "a", "START"]
			],
			acceptStates : ["START"]
			} |}

	let fa_abc = {| {
			kind : "finite automaton",
			description : "this is an example",
			name : "fa_abc",
			alphabet : ["a", "b", "c", "d"],
			states : ["START", "A", "AB", "SUCCESS"],
			initialState : "START",
			transitions : [
					["START","a","A"], ["START","b","START"], ["START","c","START"], ["START","d","START"],
					["A","a","A"], ["A","b","AB"], ["A","c","START"], ["A","d","START"],
					["AB","a","A"], ["AB","b","START"], ["AB","c","SUCCESS"], ["AB","d","START"],
					["SUCCESS","a","SUCCESS"], ["SUCCESS","b","SUCCESS"], ["SUCCESS","c","SUCCESS"], ["SUCCESS","d","SUCCESS"]
				],
			acceptStates : ["SUCCESS"]
		} |}

	let fa_error = {| {
			kind : "finite automaton",
			description : "this is an example",
			name : "fa_error",
			alphabet : ["a"],
			states : ["A"],
			initialState : "START",
			transitions : [],
			acceptStates : ["SUCCESS"]
		} |}

	let nfa_1 = {| {
			kind : "finite automaton",
			description : "this is an example",
			name : "nfa_1",
			alphabet: ["a", "b"],
			states : ["START", "A", "B"],
			initialState : "START",
			transitions : [
					["START", "a", "A"], ["A", "b", "B"], ["A", "b", "START"], ["B", "a", "START"]
				],
			acceptStates : ["START"]
			} |}

	let nfa_2 = {| {
			kind : "finite automaton",
			description : "this is an example",
			name : "nfa_2",
			alphabet : ["a", "b", "c", "d", "e"],
			states : ["START", "A", "AB", "SUCCESS", "UNREACHABLE", "UNPRODUCTIVE"],
			initialState : "START",
			transitions : [
					["START","a","A"], ["START","b","START"], ["START","c","START"], ["START","d","START"],
					["A","a","A"], ["A","b","AB"], ["A","c","START"], ["A","d","START"],
					["AB","a","A"], ["AB","b","START"], ["AB","c","SUCCESS"], ["AB","d","START"],
					["SUCCESS","a","SUCCESS"], ["SUCCESS","b","SUCCESS"], ["SUCCESS","c","SUCCESS"], ["SUCCESS","d","SUCCESS"], ["A","a","AB"], ["UNREACHABLE", "a", "SUCCESS"],
					["SUCCESS", "e", "UNPRODUCTIVE"], ["UNPRODUCTIVE", "a", "UNPRODUCTIVE"]
				],
			acceptStates : ["SUCCESS"]
		} |}

	let re_abc = {| {
			kind : "regular expression",
			description : "this is an example",
			name : "re_abc",
			re : "((a+b)*(cd)*)*"
		} |}

	let re_complex = {| {
			kind : "regular expression",
			description : "this is a complex example",
			name : "re_complex",
			re : "(a+(b(c+d)+ea))*f*g"
		} |}

	let re_convoluted = {| {
			kind : "regular expression",
			description : "this is a convoluted example",
			name : "re_convoluted",
			re : "((((a+b)*(cd)*)*+(e(f+gh*i)*jk)*+lmn)op+q)"
		} |}

	let re_simple = {| {
			kind : "regular expression",
			description : "this is a simple example",
			name : "re_simple",
			re : "a+a*+bc*"
		} |}

	let re_astar = {| {
			kind : "regular expression",
			description : "this is a simple example",
			name : "re_astar",
			re : "a*"
		} |}

	let fe_colors = {| {
		kind : "finite enumeration",
		description : "this is an example",
		name : "fe_colors",
		words : ["Red", "Yellow", "Blue"]
	} |}

	(* ---------------- Turing Machines ---------------- *)

	let tm_astar = {| {
		kind : "turing machine",
		description : "TM decider for a* (including empty). Scans right; accepts on blank.",
		name : "tm_astar",
		alphabet: ["a"],
		states : ["Q0", "ACC"],
		initialState : "Q0",
		transitions : [
			["Q0", "a", "Q0", "a", "R"],
			["Q0", "~", "ACC", "~", "R"]
		],
		acceptStates : ["ACC"]
	} |}

	let tm_even_as = {| {
		kind : "turing machine",
		description : "TM decider for even number of a's. Accepts on blank in state Q0; rejects on blank in Q1.",
		name : "tm_even_as",
		alphabet: ["a"],
		states : ["Q0", "Q1", "ACC", "REJ"],
		initialState : "Q0",
		transitions : [
			["Q0", "a", "Q1", "a", "R"],
			["Q1", "a", "Q0", "a", "R"],
			["Q0", "~", "ACC", "~", "R"],
			["Q1", "~", "REJ", "~", "R"]
		],
		acceptStates : ["ACC"]
	} |}

	let tm_unary_inc = {| {
		kind : "turing machine",
		description : "Unary incrementer: on input 1^n writes one more 1 at the end and halts accepting.",
		name : "tm_unary_inc",
		alphabet: ["1"],
		states : ["Q0", "ACC"],
		initialState : "Q0",
		transitions : [
			["Q0", "1", "Q0", "1", "R"],
			["Q0", "~", "ACC", "1", "R"]
		],
		acceptStates : ["ACC"]
	} |}

	let tm_loop = {| {
		kind : "turing machine",
		description : "Non-halting TM (demo). Always moves right on blank; will hit step limit (did not halt).",
		name : "tm_loop",
		alphabet: ["a"],
		states : ["Q0"],
		initialState : "Q0",
		transitions : [
			["Q0", "~", "Q0", "~", "R"]
		],
		acceptStates : []
	} |}

	let cfg_simple = {| {
			kind : "context free grammar",
			description : "this is an example",
			name : "cfg_simple",
			alphabet : ["0", "1"],
			variables : ["S", "P"],
			initial : "S",
			rules : [	"S -> 1S0 | P",
						"P -> 0P1 | ~" ]
		} |}
		
	let cfg_balanced = {| {
			kind : "context free grammar",
			description : "CFG: Language of balanced square bracket parentheses",
			name : "cfg_balanced",
			alphabet : ["[", "]"],
			variables : ["S"],
			initial : "S",
			rules : [	"S -> [S] | SS | ~"]
		} |}

	let exer_balanced_cfg = {| {
			kind : "exercise",
			description : "CFG: Language of balanced square bracket parentheses",
			name : "exer_balanced_cfg",
			problem : "CFG for the language of balanced parentheses",
			inside : ["","[]","[[]]","[][]","[[][][][[]]][]"],
			outside : ["[","][","[[]","[[]]]"],
			properties : []
		} |}

	let exer_astar_fa = {| {
			kind : "exercise",
			description : "FA: all sequences of 'a's",
			name : "exer_astar_fa",
			problem : "Finite automaton for all sequences of 'a's",
			inside : ["","a","aa","aaa","aaaaaaa"],
			outside : ["d","b","ava"],
			properties : []
		} |}

	let exer_astar_re = {| {
			kind : "exercise",
			description : "RE: all sequences of 'a's",
			name : "exer_astar_re",
			problem : "Regular expression for all sequences of 'a's",
			inside : ["","a","aa","aaa","aaaaaaa"],
			outside : ["d","b","ava"],
			properties : []
		} |}

	let exer_abcd = {| {
			kind : "exercise",
			description : "this is an example",
			name : "exer_abcd",
			problem : "Convert the regular expression (a+b)*(c+d) to finite automaton.",
			inside : ["abc","c","ab","b","abac"],
			outside : ["","aba","bab","abba","baab","abcd"],
			properties : []
		} |}

	let exer_ab = {| {
			kind : "exercise",
			description : "this is an example",
			name : "exer_ab",
			problem : "Convert the regular expression ab*+ba* to finite automaton.",
			inside : ["a","ab","abb","abbbbbbbb","b","ba","baa","baaaaaa"],
			outside : ["","aba","bab","abba","baab","c"],
			properties : []
		} |}

	let exer_re2fa = {| {
			kind : "exercise",
			description : "this is an example",
			name : "exer_re2fa",
			problem : "Converta o autómato finito com alfabeto: [x, y, z], estados: [S, T, V], estado inicial: S, transições [[S, x, S], [S, y, T], [S, z, V], [T, x, T], [T, z, T], [T, y, V], [V, x, T]], e estados finais: [V] em expressão regular.",
			inside : ["z", "xz", "yy", "yzy", "xyy", "zxxy"],
			outside : ["x","y","xy", "xyz", "yyx", "xzxz", "xyxz"],
			properties : []
		} |}

	let exer_readwrite = {| {
			kind : "exercise",
			description : "this is an example",
			name : "exer_readwrite",
			problem : "open,close,read,write",
			inside : ["","orc","owc","orwc","owwrwrrc","ocorwc"],
			outside : ["or","oo","o","w","r","c","orw","owrrww","corwc"],
			properties : []
		} |}



	(* Examples table *)

	let oflatExamplesTable = [
		("dfa_1", dfa_1);
		("dfa_2", dfa_2);
		("dfa_astar", dfa_astar);
		("fa_abc", fa_abc);
		("nfa_1", nfa_1);
		("nfa_2", nfa_2);

		("re_abc", re_abc);
		("re_complex", re_complex);
		("re_convoluted", re_convoluted);
		("re_simple", re_simple);
		("re_astar", re_astar);

		("fe_colors", fe_colors);

		("tm_astar", tm_astar);
		("tm_even_as", tm_even_as);
		("tm_unary_inc", tm_unary_inc);
		("tm_loop", tm_loop);

		("cfg_simple", cfg_simple);
		("cfg_balanced", cfg_balanced);

		("exer_balanced_cfg", exer_balanced_cfg);
		("exer_astar_fa", exer_astar_fa);
		("exer_astar_re", exer_astar_re);
		("exer_abcd", exer_abcd);
		("exer_ab", exer_ab);
		("exer_re2fa", exer_re2fa);
		("exer_readwrite", exer_readwrite)
	]

	let examples =
		List.map fst oflatExamplesTable

	let example name =
		List.assoc name oflatExamplesTable

	let jsonExample name =
		let j = JSon.parse (example name) in
			if JSon.isNull j then
				Error.show "example" name;
			j

	let see name =
		Util.println [example name]

	let validate () =
		List.iter (fun n -> ignore (jsonExample n)) examples

	let _ =
		if false then
			validate ()

end
