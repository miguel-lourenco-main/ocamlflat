#ifdef ALL

(*
 * TuringMachine.ml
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
 *  Written by Miguel Lourenço (ml)
 *)

(*
 * ChangeLog:
 *
 * ???/2022 (ml) - ???.
 * jun/2022 (amd) - Initial skeleton.
 *)

(*
 * Description: Turing machine functionality.
 *)

open BasicTypes

module TurMachTypes =
struct
	type transition = state * symbol * state * symbol * direction
	type transitions = transition set
	type tx = {
		alphabet : symbol list;
		states : state list;
		initialState : state;
		transitions : transition list;
		acceptStates : state list
	}
	type t = {
		alphabet : symbols;
		states : states;
		initialState : state;
		transitions : transitions;
		acceptStates : states
	}
end

open TurMachTypes

module type TuringMachineSig = sig
	type outcome = Accepted | Rejected | DidNotHalt
	type config = {
		state : state;
		left : symbol list;		(* reversed *)
		head : symbol;
		right : symbol list
	}

	val modelDesignation : string
	val outcomeToString : outcome -> string
	val configState : config -> state
	val configTapeToString : config -> string

	(* Evaluation helpers.
	   Halting semantics:
	   - Accepted: halts in an accept state
	   - Rejected: halts in a non-accept state (including no transition applicable)
	   - DidNotHalt: did not halt within [max_steps] *)
	val evalWithTrace : max_steps:int -> t -> word -> outcome * config list
	val eval : max_steps:int -> t -> word -> outcome

	class model :
		(t,tx) Arg.alternatives ->
			object
				method id: Entity.t
				method errors : string list
				method handleErrors : unit
				method toJSon: JSon.t
				method representation : t
				method representationx : tx
				method validate : unit
				
				method tracing : unit

				method accept : word -> bool
				method generate : int -> words	
			
			(* Exercices support *)
				method checkProperty : string -> bool
				method checkExercise : Exercise.exercise -> bool
				method checkExerciseFailures : Exercise.exercise
											-> words * words * properties

			(* Learn-OCaml support *)
				method moduleName : string
				method xTypeName : string
				method xTypeDeclString : string
				method toDisplayString : string -> string
				method example : JSon.t			end
end

module TuringMachine : TuringMachineSig =
struct
	let modelDesignation = "turing machine"

	type outcome = Accepted | Rejected | DidNotHalt
	type config = {
		state : state;
		left : symbol list;		(* reversed *)
		head : symbol;
		right : symbol list
	}

	let outcomeToString = function
		| Accepted -> "accepted"
		| Rejected -> "rejected"
		| DidNotHalt -> "did not halt"

	let configState (c: config) : state =
		c.state

	let configTapeToString (c: config) : string =
		(* Display: left_of_head | head right_of_head *)
		let left = List.rev c.left in
		(word2str left) ^ "|" ^ (symb2str c.head) ^ (word2str c.right)

	let transitionReadWriteOk (alph: symbols) (sy: symbol) : bool =
		(* allow blank (~) in transitions; alphabet is the "input alphabet" *)
		sy = epsilon || Set.belongs sy alph

	let isDeterministic (trns: transitions) : bool =
		(* deterministic iff for each (state, read_symbol) there is at most one transition *)
		let keys = Set.map (fun (s,r,_,_,_) -> (s,r)) trns in
		Set.size keys = Set.size trns

	let findTransition (tm: t) (st: state) (read_symb: symbol) : transition option =
		let candidates = Set.filter (fun (s,r,_,_,_) -> s = st && r = read_symb) tm.transitions in
		if candidates = Set.empty then None
		else if Set.size candidates = 1 then Some (Set.nth candidates 0)
		else
			(* Should be prevented by #validate, but keep it explicit. *)
			failwith "Non-deterministic Turing machine: multiple transitions for the same (state, read_symbol)"

	let applyTransition (write_symb: symbol) (dir: direction) (left: symbol list) (head: symbol) (right: symbol list)
		: (symbol list * symbol * symbol list) =
		ignore head;
		match dir with
			| R ->
				let left' = write_symb :: left in
				begin match right with
					| [] -> (left', epsilon, [])
					| x::xs -> (left', x, xs)
				end
			| L ->
				let right' = write_symb :: right in
				begin match left with
					| [] -> ([], epsilon, right')
					| x::xs -> (xs, x, right')
				end

	let evalWithTrace ~(max_steps:int) (tm: t) (input: word) : outcome * config list =
		let init_head, init_right =
			match input with
				| [] -> (epsilon, [])
				| x::xs -> (x, xs)
		in
		let rec loop remaining (cfg: config) (acc: config list) =
			(* Accepting states are halting accepting states by convention in this model. *)
			if Set.belongs cfg.state tm.acceptStates then
				(Accepted, List.rev (cfg::acc))
			else if remaining <= 0 then
				(DidNotHalt, List.rev (cfg::acc))
			else
				match findTransition tm cfg.state cfg.head with
					| None ->
						(Rejected, List.rev (cfg::acc))
					| Some (_s, _r, st', write_symb, dir) ->
						let (left', head', right') =
							applyTransition write_symb dir cfg.left cfg.head cfg.right
						in
						let cfg' = { state = st'; left = left'; head = head'; right = right' } in
							loop (remaining-1) cfg' (cfg::acc)
		in
		let startCfg = { state = tm.initialState; left = []; head = init_head; right = init_right } in
			loop max_steps startCfg []

	let eval ~(max_steps:int) (tm: t) (input: word) : outcome =
		let (outcome, _trace) = evalWithTrace ~max_steps tm input in
			outcome

	let internalize (tm: tx): t = {
		alphabet = Set.make tm.alphabet;
		states = Set.make tm.states;
		initialState = tm.initialState;
		transitions = Set.make tm.transitions;
		acceptStates = Set.make tm.acceptStates
	}

	let externalize (tm: t): tx = {
		alphabet = Set.toList tm.alphabet;
		states = Set.toList tm.states;
		initialState = tm.initialState;
		transitions = Set.toList tm.transitions;
		acceptStates = Set.toList tm.acceptStates
	}

	let fromJSon (j: JSon.t): t =
		if JSon.isNull j || not (JSon.hasField j "kind") then {
			alphabet = Set.empty;
			states = Set.make [draftState];
			initialState = draftState;
			transitions = Set.empty;
			acceptStates = Set.empty
		}
		else {
			alphabet = JSon.fieldSymbolSet j "alphabet";
			states = JSon.fieldStateSet j "states";
			initialState = JSon.fieldState j "initialState";
			transitions = JSon.fieldTMTransitionSet j "transitions";
			acceptStates = JSon.fieldStateSet j "acceptStates"
		}

	let toJSon (rep: t): JSon.t =
		JSon.makeAssoc [
			("alphabet", JSon.makeSymbolSet rep.alphabet);
			("states", JSon.makeStateSet rep.states);
			("initialState", JSon.makeState rep.initialState);
			("transitions", JSon.makeTMTransitionsSet rep.transitions);
			("acceptStates", JSon.makeStateSet rep.acceptStates)
		]	
			
	class model (arg: (t,tx) Arg.alternatives) =
		object(self) inherit Model.model arg modelDesignation as super
			val representation: t =
				match arg with
				| Arg.Representation r -> r
				| Arg.RepresentationX r -> internalize r
				| _ -> fromJSon (Arg.fromAlternatives arg)

			initializer self#handleErrors	(* placement is crucial - after representation *)

			method representation: t =
				representation

			method representationx: tx =
				externalize representation

			method toJSon: JSon.t =
				JSon.append (super#toJSon) (toJSon representation)

			method validate: unit =
				(* alphabet must not contain blank *)
				let validAlphabet = not (Set.belongs epsilon representation.alphabet) in

				(* initial state must be part of states *)
				let validInitSt = Set.belongs representation.initialState representation.states in

				(* accept states must be part of states *)
				let validAccSts = Set.subset representation.acceptStates representation.states in

				(* all transitions must use known states and symbols *)
				let fromSt = Set.map (fun (a,_,_,_,_) -> a) representation.transitions in
				let toSt = Set.map (fun (_,_,c,_,_) -> c) representation.transitions in
				let readSy = Set.map (fun (_,b,_,_,_) -> b) representation.transitions in
				let writeSy = Set.map (fun (_,_,_,d,_) -> d) representation.transitions in
				let validStatesInTrns = Set.subset fromSt representation.states && Set.subset toSt representation.states in
				let validReadWrite =
					Set.for_all (transitionReadWriteOk representation.alphabet) readSy
					&& Set.for_all (transitionReadWriteOk representation.alphabet) writeSy
				in

				(* determinism: at most one transition for each (state, read_symbol) *)
				let validDeterministic = isDeterministic representation.transitions in

				if not validAlphabet then
					Error.error self#id.Entity.name
						"The alphabet contains blank '~', and it should not" ()
				;
				if not validInitSt then
					Error.error self#id.Entity.name
						"The initial state does not belong to the set of all states" ()
				;
				if not validAccSts then
					Error.error self#id.Entity.name
						"Some accept states do not belong to the set of all states" ()
				;
				if not (validStatesInTrns && validReadWrite) then
					Error.error self#id.Entity.name
						"Some transitions are invalid" ()
				;
				if not validDeterministic then
					Error.error self#id.Entity.name
						"The Turing machine is non-deterministic (multiple transitions for the same (state, read symbol))" ()


			method tracing : unit = ()
						
			method accept(w: word): bool =
				let max_steps = 5000 in
					match eval ~max_steps representation w with
						| Accepted -> true
						| Rejected -> false
						| DidNotHalt -> false

			method generate (length: int): words =
				Set.empty	
		
		(* Learn-OCaml support *)
		(* incomplete *)
			method moduleName =
				"TuringMachine"

			method xTypeName =
				"turingMachine"
				
			method xTypeDeclString : string = ""

			method toDisplayString (name: string): string = ""

			method example : JSon.t =
				JSon.parse {|
				{
					kind : "turing machine"
				}
			|}
	end
end
	
module TuringMachineTests : sig end =
struct
	let active = true

	let tm_astar = {| {
		kind : "turing machine",
		description : "Decider for a* (including empty). Accepts by halting in ACC.",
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

	let tm_leftmove = {| {
		kind : "turing machine",
		description : "Tests a left move: on 'a' move left, then accept on blank.",
		name : "tm_leftmove",
		alphabet: ["a"],
		states : ["Q0", "Q1", "ACC"],
		initialState : "Q0",
		transitions : [
			["Q0", "a", "Q1", "a", "L"],
			["Q1", "~", "ACC", "~", "R"]
		],
		acceptStates : ["ACC"]
	} |}

	let check_bool name got expected =
		let msg =
			if got = expected then "OK" else "FAIL"
		in
			Util.println [msg; " - "; name]

	let check_outcome name got expected =
		let msg =
			if got = expected then "OK" else "FAIL"
		in
			Util.println [msg; " - "; name; " (got "; TuringMachine.outcomeToString got; ", expected "; TuringMachine.outcomeToString expected; ")"]

	let test_accept_and_reject () =
		let tm = new TuringMachine.model (Arg.Text tm_astar) in
		(* a* *)
		check_bool "a* accepts empty" (tm#accept []) true;
		check_bool "a* accepts a" (tm#accept (word "a")) true;
		check_bool "a* accepts aaa" (tm#accept (word "aaa")) true;
		(* not in alphabet -> should halt with no transition and reject *)
		check_outcome "a* rejects b (halts outside accept)" (TuringMachine.eval ~max_steps:50 tm#representation (word "b")) Rejected

	let test_trace_leftmove () =
		let tm = new TuringMachine.model (Arg.Text tm_leftmove) in
		let (outc, trace) = TuringMachine.evalWithTrace ~max_steps:10 tm#representation (word "a") in
		check_outcome "left-move machine accepts 'a'" outc Accepted;
		(* trace should include at least: start, after L move, final accept *)
		let len = List.length trace in
		Util.println ["trace length: "; string_of_int len];
		(match trace with
			| cfg0 :: cfg1 :: _ ->
				Util.println ["cfg0 tape: "; TuringMachine.configTapeToString cfg0];
				Util.println ["cfg1 tape: "; TuringMachine.configTapeToString cfg1];
				(* after moving left from the first cell, head should be blank, and right should start with 'a' *)
				let ok = (cfg1.head = epsilon) && (cfg1.right <> []) && (List.hd cfg1.right = symb "a") in
					check_bool "after L move: head blank and right begins with 'a'" ok true
			| _ ->
				check_bool "trace has at least 2 configs" false true)

	let runAll =
		if Util.testing active "TuringMachine" then begin
			Util.header "TuringMachineTests starting...";
			test_accept_and_reject ();
			test_trace_leftmove ()
		end
end

#endif
