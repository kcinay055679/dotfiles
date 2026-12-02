# Code smell catalog

Source: codesmells.org (github.com/luzkan/smells, MIT). One entry per smell, grouped by obstruction. Full page with examples: `https://codesmells.org/smells/<slug>`.

Fields: **expanse** Within = visible inside one class/function, Between = only visible across classes/modules. **occurrence** = where it hides. **refactors** = the site's listed fixes. **related** = smells it causes/co-exists with — check them when this one fires.

## Bloaters

### Combinatorial Explosion (`combinatorial-explosion`)

Dozens of methods that do almost the same thing, each differing by one small detail. Add a new feature and the count multiplies again. Good luck remembering which variant handles which edge case.
- expanse: Within; occurrence: Responsibility
- refactors: Replace Inheritance with Delegation, Tease Apart Inheritance
- related: Conditional Complexity, Parallel Inheritance Hierarchies

### Data Clump (`data-clump`)

red, green, and blue passed separately to every function that needs a color. The same variables travel together everywhere, never packaged into the object they're quietly begging to become.
- expanse: Between; occurrence: Data
- refactors: Extract Class, Introduce Parameter Object
- related: Mutable Data

### Large Class (`large-class`)

The God Class. Too many methods, too many fields, too many reasons to exist. Reading it takes a morning, testing it takes a sprint, and changing it is a gamble that affects everything it touches.
- expanse: Within; occurrence: Measured Smells
- aka: Blob, Brain Class, Complex Class, God Class, God Object, Schizophrenic Class, Ice Berg Class
- refactors: Extract Class, Extract Subclass, Extract Interface, Extract Domain Object, Replace Data Value with object
- related: Dubious Abstraction, Long Method, Long Parameter List, Temporary Field

### Long Method (`long-method`)

A method so long you scroll past the beginning before reaching the end. Every change requires re-reading the whole thing, every piece of logic is trapped inside, and the side effects could be hiding three screens away.
- expanse: Within; occurrence: Measured Smells
- aka: Complex Method, God Method, Brain Method
- refactors: Extract Method, Replace Conditional with Polymorphism, Replace Method with Command, Introduce Parameter Object, Preserve the Whole Object, Split Loop
- related: Large Class, Side Effects, Dubious Abstraction, Side Effects, Long Parameter List, Flag Arguments

### Long Parameter List (`long-parameter-list`)

Five arguments. Six. Seven. At some point the function signature becomes a riddle, the caller needs a cheat sheet, and the method is clearly trying to do more than one thing.
- expanse: Within; occurrence: Measured Smells
- refactors: Replace Parameter with Query, Preserve the Whole Object, Introduce Parameter Object, Remove Flag Argument, Combine Methods into Class
- related: Long Method, Message Chain, Large Class, Flag Arguments, Temporary Field, Global Data

### Null Check (`null-check`)

Defensive null checks scattered everywhere like a nervous tic — each one a band-aid over a missing Null Object, and each a reminder that Tony Hoare called his invention a billion-dollar mistake.
- expanse: Between; occurrence: Conditional Logic
- refactors: Introduce Null Object, Introduce Maybe, Introduce Optional
- related: Special Case, Afraid To Fail, Flag Argument, Conditional Complexity

### Oddball Solution (`oddball-solution`)

Same problem, two solutions, different files. One uses an adapter, the other rolls its own socket logic, and you can't tell which approach is the correct one. Or if either is.
- expanse: Between; occurrence: Duplication
- aka: Inconsistent Solution
- refactors: Unify Interfaces with Adapter
- related: Duplicated Code, Alternative Classes with Different Interfaces, Dubious Abstraction, Shotgun Surgery

### Primitive Obsession (`primitive-obsession`)

A phone number stored as a string. A price stored as a float. Concepts that deserve their own types get crammed into primitives, losing validation, scattering logic, and pretending a bare string is something it's not.
- expanse: Between; occurrence: Data
- refactors: Replace Data Value with Object, Extract Class, Introduce Parameter Object, Replace Array with Object, Replace Type Code with Class, Replace Type Code/Conditional Logic with State/Strategy, Move Embellishment to Decorator
- related: Type Embedded In Name, Obscured Intent, Lazy Element

### Required Setup or Teardown Code (`required-setup-or-teardown-code`)

Close the socket when you're done. Check the environment variables before you start. Reset the state after every call. The object could handle all of this internally. Instead, it made it your problem.
- expanse: Between; occurrence: Responsibility
- refactors: Replace Constructor with Factory Method, Introduce Parameter Object
- related: Afraid To Fail, Dubious Abstraction, Hidden Dependencies, Duplicated Code

## Change Preventers

### Callback Hell (`callback-hell`)

Nested callbacks indented so deep the closing brackets cascade like a staircase to nowhere. The actual logic hides somewhere around indent level five.
- expanse: Within; occurrence: Conditional Logic
- aka: Hierarchy of Callbacks, Pyramid of Doom
- refactors: Extract Methods, Use Asynchronous Functions, Use Promises
- related: Conditional Complexity

### Divergent Change (`divergent-change`)

A class that changes for database reasons on Monday, calculation reasons on Wednesday, and display reasons on Friday. Same file, different reasons, and the merge conflicts pile up every sprint.
- expanse: Within; occurrence: Responsibility
- refactors: Extract Superclass, Extract Subclass, Extract Class, Extract Function, Move Function
- related: Shotgun Surgery

### Dubious Abstraction (`dubious-abstraction`)

A method that orchestrates a business workflow but also opens its own database connection, mixing strategy with plumbing until you can't tell what level of abstraction you're reading.
- expanse: Within; occurrence: Responsibility
- aka: Inconsistent Abstraction Levels, Functions Should Descend Only One Level of Abstraction, Code at Wrong Level of Abstraction, Choose Names at the Appropriate Level of Abstraction
- refactors: Extract Superclass, Extract Subclass, Extract Class
- related: Speculative Generality, Long Method, Large Class, Refused Bequest, Oddball Solution, Required Setup/Teardown Code, Side Effects, Speculative Generality

### Flag Argument (`flag-argument`)

A boolean parameter that forces the caller to write book(marcel, false) — and everyone who reads it to wonder: false what?
- expanse: Within; occurrence: Conditional Logic
- aka: Boolean in Method Parameter
- refactors: Remove Flag Argument, Extract Method
- related: Binary Operator in Name, Long Method, Long Parameter List, Conditional Complexity, Loops, Null Check, Side Effects

### Parallel Inheritance Hierarchies (`parallel-inheritance-hierarchies`)

Add a BasicUser, and you need a BasicFunctions. Add a PremiumUser, and here comes PremiumFunctions. Every subclass in one hierarchy demands a mirror in the other, and the cost of every new feature doubles.
- expanse: Between; occurrence: Responsibility
- refactors: Move Method, Move Field, Create Partial, Fold Hierarchy into One
- related: Shotgun Surgery, Combinatorial Explosion, Duplicated Code

### Shotgun Surgery (`shotgun-surgery`)

One small feature change. A dozen files to edit. You submit the PR, then find two more files you missed.
- expanse: Between; occurrence: Responsibility
- aka: Solution Sprawl
- refactors: Extract Method, Combine Functions into Class, Combine Functions into Transform, Split Phase, Move Method and Move Field, Inline Function/Class
- related: Divergent Change, Parallel Inheritance Hierarchies, Oddball Solution, Base Class Depends on Subclass

### Special Case (`special-case`)

The if-statement that handles "one weird edge case" before the real logic begins. It was a hotfix once. It was never properly refactored. Now every future reader has to hold that branch in their head alongside everything else.
- expanse: Within; occurrence: Conditional Logic
- aka: Complex Conditional
- refactors: Consolidate Conditional Expression, Replace Conditional with Polymorphism, Introduce Null Object, Replace Exception with Test
- related: Null Check, Temporary Field

## Couplers

### Afraid To Fail (`afraid-to-fail`)

Every caller has to check whether things actually worked, because this code returns status codes instead of throwing exceptions. The defensive ifs cascade up the entire call chain.
- expanse: Within; occurrence: Responsibility
- refactors: Move Method
- related: Null Check, Required Setup or Teardown Code

### Binary Operator in Name (`binary-operator-in-name`)

If a method has "and" or "or" in its name, it's confessing to doing two things, and that confession is an invitation to split it in half.
- expanse: Within; occurrence: Names
- refactors: Extract Method
- related: Flag Arguments, Status Variable, Side Effects

### Fate over Action (`fate-over-action`)

A class that holds data but owns none of the behavior operating on it. External code reaches in, pulls values out, and makes decisions the object never learned to make for itself.
- expanse: Between; occurrence: Responsibility
- aka: Data Class
- refactors: Move Method, Extract method, Freeze Variables
- related: Mutable Data, Feature Envy, Data Clump, Primitive Obsession

### Feature Envy (`feature-envy`)

A method that touches another class's fields more than its own. It was written in the wrong place and belongs closer to the data it can't stop reaching for.
- expanse: Between; occurrence: Responsibility
- refactors: Move Method, Move Field, Extract Method
- related: Fate over Action, Insider Trading

### Indecent Exposure (`indecent-exposure`)

Everything's public. Nothing's hidden. Other modules couple to implementation details they were never meant to see, and now you can't change a private algorithm without breaking six callers who shouldn't have known it existed.
- expanse: Within; occurrence: Data
- aka: Excessive Exposure
- refactors: Choose Proper Access Control, Encapsulate Field, Encapsulate Collection, Hide Behind Method, Hide Behind Abstract Class, Hide Behind Interface
- related: Insider Trading, Feature Envy, Message Chain, Mutable Data

### Type Embedded in Name (`type-embedded-in-name`)

playerName, dateString, userList: the type is already in the annotation, and now it's in the name too. Redundant today, misleading tomorrow when the type changes but the name doesn't.
- expanse: Within; occurrence: Names
- aka: Attribute Name and Attributes Type are Opposite
- refactors: Extract Class, Rename Method, Rename Variable
- related: Primitive Obsession, Uncommunicative Name, Duplicated Code

## Data Dealers

### Global Data (`global-data`)

Any code, anywhere, can read and write these variables. When something breaks, every function in the codebase is a suspect.
- expanse: Between; occurrence: Data
- aka: Global Variables
- refactors: Encapsulate Variable
- related: Middle Man, Hidden Dependencies, Inappropriate Static, Tramp Data, Long Parameter List, Message Chain

### Hidden Dependencies (`hidden-dependencies`)

The class works perfectly in the developer's environment and crashes in production. You read the stack trace, search every constructor, and find nothing. The dependency was silently resolved from the environment.
- expanse: Between; occurrence: Data
- refactors: Inject Dependencies
- related: Global Data, Required Setup or Teardown Code, Long Parameter List

### Insider Trading (`insider-trading`)

Two classes exchanging private implementation details they shouldn't have access to — the kind of under-the-table knowledge sharing that makes either one impossible to change without breaking the other.
- expanse: Between; occurrence: Responsibility
- aka: Inappropriate Intimacy
- refactors: Move Method, Move Field, Encapsulate Field, Replace Inheritance with Delegation, Change Bidirectional Association to Unidirectional
- related: Fate over Action, Feature Envy

### Message Chain (`message-chain`)

object.getA().getB().getC().getD() — the caller knows the entire relationship chain, and every intermediate link becomes a dependency that breaks when any relationship changes.
- expanse: Between; occurrence: Message Calls
- refactors: Hide Delegate, Extract Method, Move Method
- related: Tramp Data, Long Parameter List, Fate over Action, Indecent Exposure, Middle Man, Global Data

### Middle Man (`middle-man`)

Half its methods just call the same method on another class. It exists, it delegates, and its author can't explain what it adds. Remove it, and nothing breaks.
- expanse: Between; occurrence: Message Calls
- refactors: Remove Middle Man, Inline Method, Replace Delegation with Inheritance, Replace Superclass with Delegate
- related: Global Data, Message Chain, Tramp Data

### Tramp Data (`tramp-data`)

Data hitchhiking through a chain of methods that never use it. Each function accepts the parameter, ignores it, and passes it along — just so the one at the end of the line can finally read it.
- expanse: Between; occurrence: Data
- refactors: Extract Method, Hide Delegate, Move Method
- related: Message Chain, Long Parameter List, Dubious Abstraction, Global Data

## Dispensables

### Dead Code (`dead-code`)

You read past it wondering if it's safe to delete. Unreachable branches, commented-out blocks, functions that last ran in 2019. They cost nothing at runtime but tax every developer who encounters them.
- expanse: Between; occurrence: Unnecessary Complexity
- refactors: Remove It
- related: Speculative Generality

### Duplicated Code (`duplicated-code`)

The same logic in five places. Change one, miss another, and watch the behavior quietly diverge. According to Fowler, this is the single worst smell in a codebase.
- expanse: Within; occurrence: Duplication
- aka: Clones, Code Clone, Duplicate Code, Common Methods in Sibling Class, External Duplication
- refactors: Extract Class, Extract Function, Pull Up Method, Slide Statement, Form Template Method
- related: Alternative Classes With Different Interfaces, Oddball Solution, Incomplete Library Class, Magic Number, Required Setup/Teardown Code, Type Embedded In Name

### Lazy Element (`lazy-element`)

The meeting that could have been an email — except it's a class. One field, one method that just delegates to another, an abstraction that costs more in complexity than it ever returns in clarity.
- expanse: Between; occurrence: Unnecessary Complexity
- aka: Lazy Class
- refactors: Inline Class, Inline Function, Collapse Hierarchy
- related: Dubious Abstraction, Speculative Generality, Primitive Obsession

### Speculative Generality (`speculative-generality`)

An abstract base class for a hierarchy that never grew. Three extra parameters for a feature you were sure someone would request. Abstractions built for a future that never arrived, cluttering the code with unused generality.
- expanse: Between; occurrence: Unnecessary Complexity
- refactors: Collapse Hierarchy, Inline Function, Inline Class, Rename Method
- related: Dubious Abstraction, Lazy Element, Dead Code

### "What" Comment (`what-comment`)

Comments that narrate what the code does instead of why — a deodorant sprayed over smelly code, where extracting a well-named method would eliminate both the smell and the comment.
- expanse: Within; occurrence: Names
- aka: Comment
- refactors: Extract Method, Rename Method, Introduce Assertion
- related: Fallacious Comment, Uncommunicative Name, Magic Number, Boolean Blindness, Complicated Regex Expression, Complicated Boolean Expression, Obscured Intent

## Functional Abusers

### Imperative Loops (`imperative-loops`)

for(i=0; i<len; i++) — the ceremony of manually tracking indexes, accumulating results, and handling off-by-one errors, when a map, filter, or built-in says the same thing in one line.
- expanse: Within; occurrence: Unnecessary Complexity
- aka: Explicitly Indexed Loops, Indexed Loops, Loops
- refactors: Replace Loop with Pipeline, Replace Loop with built-in
- related: Conditional Complexity, Temporary Field, Flag Arguments, Obscured Intent, Status Variable

### Mutable Data (`mutable-data`)

Data that anything can modify at any time. The bug reproduces instantly in production and vanishes in your debugger — by the time you pause execution, something else already changed the value.
- expanse: Between; occurrence: Data
- refactors: Remove Setting Method, Choose Proper Access Control, Separate Query from Modifier, Change Reference to Value, Replace Derived Variable with Query, Extract Method, Encapsulate Variable, Combine Methods into Class
- related: Fate Over Action, Side Effects

### Side Effects (`side-effects`)

set_gold(amount) sounds simple enough. Except it also triggers a dancing animation and resets the payday timer. Methods that do more than their name promises hide behavior callers never asked for and debuggers never suspect.
- expanse: Within; occurrence: Responsibility
- aka: Impure Functions
- refactors: Extract Method, Extract Field
- related: Mutable Data, Dubious Abstraction, Binary Operator in Name, Flag Arguments

## Lexical Abusers

### Boolean Blindness (`boolean-blindness`)

Does filter(true) mean take or drop? When a function operates on raw booleans, it destroys the information about what those values represent. The type system knows; the reader doesn't.
- expanse: Within; occurrence: Names
- refactors: Introduce New Type
- related: Uncommunicative Name, Magic Number, "What" Comments

### Fallacious Comment (`fallacious-comment`)

A comment that was true once but now lies. The code changed, the comment didn't, and there's no linter that catches the drift.
- expanse: Within; occurrence: Names
- aka: Comment, Attribute Signature and Comment are Opposite, Method Signature and Comment are Opposite
- refactors: Remove Inconsistency
- related: "What" Comment, Fallacious Method Name, Duplicated Code

### Fallacious Method Name (`fallacious-method-name`)

getItems() returns a single item. isValid() returns a string. setValue() quietly returns a value too. Method names that betray every convention programmers have built over decades.
- expanse: Within; occurrence: Names
- aka: "Set" Method returns, "Get" Method does not Return, "Get" Method - More than an Accessor, "Is" Method - More than a Boolean, Expecting but not getting a collection, Expecting but not getting a single instance, Not answered question, Validation method does not confirm, Use Standard Nomenclature Where Possible
- refactors: Rename Method
- related: Fallacious Comment, Obscured Intent

### Inconsistent Names (`inconsistent-names`)

The mental shortcuts that let developers navigate by pattern break when one class calls it store(), another says add(), and a third insists on put(). Same operation. Three names. Zero muscle memory.
- expanse: Within; occurrence: Names
- aka: Use Standard Nomenclature Where Possible
- refactors: Rename Method
- related: Inconsistent Style

### Magic Number (`magic-number`)

A bare 86400 in the code — is that seconds in a day, a timeout, or a config limit? Unnamed numbers hide intent, and when the same literal appears in five places, changing one means hunting for the rest.
- expanse: Within; occurrence: Names
- aka: Uncommunicative Number
- refactors: Replace with Symbolic Constant, Replace with Parameter
- related: Uncommunicative Name, Boolean Blindness, Obscured Intent, "What" Comment, Duplicated Code

### Uncommunicative Name (`uncommunicative-name`)

data, val, m1, temp, get_f(). The code compiles fine. Understanding it requires reverse-engineering every abbreviation the original author thought was self-evident.
- expanse: Within; occurrence: Names
- aka: Mysterious Name, Function Names Should Say What They Do, Choose Descriptive Names, Ambiguous Name
- refactors: Change Method Declaration, Rename Variable, Rename Field
- related: Magic Number, Boolean Blindness, Type Embedded In Name, Obscured Intent, "What" Comment

## Obfuscators

### Clever Code (`clever-code`)

Code that works but makes you feel stupid for not understanding it. Reinvented built-ins, abused language quirks, logic compacted into one-liners that nobody else can maintain.
- expanse: Within; occurrence: Unnecessary Complexity
- refactors: Replace with Built-In, Replace with Library
- related: Obscured Intent, Complicated Regex Expression, Incomplete Library Class

### Complicated Boolean Expression (`complicated-boolean-expression`)

Reading it feels like solving a discrete math problem. The if-statement just checks whether a timer expired, but between the negations and conjunctions, you'd never guess that at a glance.
- expanse: Within; occurrence: Conditional Logic
- refactors: Introduce Explaining Method or Variable, Use Guard Clauses, Simplify Conditional
- related: Complicated Regex Expression, Obscured Intent, Flag Argument, "What" Comments

### Complicated Regex Expression (`complicated-regex-expression`)

A regex pattern so dense it needs an online decomposer to parse. Named variables and a builder function would make the same expression self-documenting.
- expanse: Within; occurrence: Names
- refactors: Extract Method, Extract Variable
- related: Complicated Boolean Expression, Clever Code, "What" Comments

### Inconsistent Style (`inconsistent-style`)

Mixed formatting, flipped parameter orders, and clashing conventions in the same codebase. The code works, but the inconsistency saps trust. If they couldn't agree on style, what else didn't they agree on?
- expanse: Between; occurrence: Names
- aka: Sequence Inconsistency
- refactors: Introduce Linter Rules, Reorder Parameters
- related: Inconsistent Names

### Obscured Intent (`obscured-intent`)

You stare at the function for five minutes before realizing it calculates overtime pay. Between the single-letter variables, the magic numbers, and the missing whitespace, the intent is buried under layers of accidental obfuscation.
- expanse: Between; occurrence: Unnecessary Complexity
- refactors: Remove the Code Smells
- related: Clever Code, Uncommunicative Name, Magic Number, Loops, Complicated Boolean Expression, Primitive Obsession, Vertical Separation, "What" Comments

### Status Variable (`status-variable`)

found = False. Then a loop. Then found = True somewhere inside. Then a check after. Mutable flags that complicate control flow when a direct return or a built-in would express the same logic in a single line.
- expanse: Within; occurrence: Unnecessary Complexity
- refactors: Replace with Built-In, Extract Method, Remove Status Variables
- related: Special Case, Clever Code, Afraid to Fail, Mutable Data, Binary Operator in Name, Loops

### Vertical Separation (`vertical-separation`)

Variables declared at the top of a method, used fifty lines later. By the time you reach the logic that needs them, you've already forgotten what half the variables were for.
- expanse: Within; occurrence: Measured Smells
- aka: Regions
- refactors: Remove the Code Smells
- related: Obscured Intent

## Object Oriented Abusers

### Alternative Classes with Different Interfaces (`alternative-classes-with-different-interfaces`)

Two classes. Same job. Different spelling. One says hug_zombie(), the other says hug_snowman(), and neither realizes they're duplicating logic behind method names that could share a single interface.
- expanse: Between; occurrence: Duplication
- aka: Duplicate Abstraction
- refactors: Move Method
- related: Oddball Solution, Duplicated Code

### Base Class depends on Subclass (`base-class-depends-on-subclass`)

When a parent class reaches down to reference its own children, the inheritance tree grows upside down. Change a leaf, redeploy the trunk.
- expanse: Between; occurrence: Interfaces
- aka: Base Classes Depending on Their Derivatives
- related: Shotgun Surgery

### Conditional Complexity (`conditional-complexity`)

The if/else chain that grows a new branch with every feature. First it's readable. Then it's manageable. Then it's a 200-line switch statement, and suddenly the polymorphism refactor everyone avoided is the only option left.
- expanse: Within; occurrence: Conditional Logic
- aka: Repeated Switching, Switch Statement, Conditional Complexity, Prefer Polymorphism to if/else or switch/case
- refactors: Use a Guard Clause, Extract Conditional, Replace with Polymorphism, Use Strategy Pattern, Use Null Object, Use Functional Programming Based Solution
- related: Callback Hell, Combinatorial Explosion, Flag Arguments, Loops, Null Check, Long Parameter List

### Inappropriate Static (`inappropriate-static`)

Impossible to override. Painful to mock. Silently coupling everything that calls them. Static methods are convenient right up until the behavior needs to vary: then they're a dead end.
- expanse: Between; occurrence: Interfaces
- aka: Static Cling
- refactors: Inject Dependencies
- related: Global Data

### Refused Bequest (`refused-bequest`)

A Tower that extends Minion but throws NotImplemented on move(). The inheritance contract promises full support; the subclass delivers a runtime exception and an apology.
- expanse: Between; occurrence: Interfaces
- aka: Refused Parent Bequest
- refactors: Extract Subclass, Push Down Field, Push Down Method, Replace Inheritance with Delegation, Replace Superclass/Subclass with Delegate
- related: Dubious Abstraction

### Temporary Field (`temporary-field`)

A field that's null eleven months of the year and suddenly matters during one specific calculation. The object carries it everywhere, for one brief moment of relevance.
- expanse: Within; occurrence: Data
- refactors: Introduce Null Object, Extract Class, Move Function
- related: Binary Operator in Name, Long Parameter List, Large Class, Special Case

## Other

### Incomplete Library Class (`incomplete-library-class`)

A third-party library that does 95% of what you need. The missing 5% means building workarounds that duplicate effort, drift from the original, and never feel like first-class code.
- expanse: Between; occurrence: Interfaces
- refactors: Introduce Foreign Method, Introduce Local Extension
- related: Duplicated Code, Clever Code
