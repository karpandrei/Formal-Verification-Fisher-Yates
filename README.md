# 🎲 Formal Verification of the Fisher–Yates Shuffle Algorithm in Dafny

An advanced Formal Methods project demonstrating the mathematical correctness of the Fisher–Yates (Knuth) shuffle algorithm. 

👥 **Research & Development Team:** Doltu Eliza Teodora, Cotin Mihai, Karp Andrei

## 📌 About the Project
Unlike deterministic algorithms like searching or sorting, shuffling introduces the unique challenge of modeling randomness. Our goal was to implement the algorithm in the Dafny verification language and mathematically prove that the resulting array is a valid, safe permutation of the input data.

## ✨ Key Achievements (Why this stands out)

* 🌌 **Nondeterminism over PRNG (Absolute Safety):** Dafny is a logic-based verification tool, not a probabilistic one. Instead of relying on a concrete pseudo-random number generator (PRNG), we used Dafny's "such that" operator (`:|`) to model nondeterministic choice. This allowed us to verify the safety and permutation properties for absolutely *any* possible sequence of random choices, providing a much stronger guarantee than checking a single run.
* ⚖️ **"Conservation of Mass" (Multiset Preservation):** We mathematically proved that no elements are lost, duplicated, or created during the shuffle. By utilizing Dafny's `multiset` concept, we guaranteed that `multisetOf(arr) == old(multisetOf(arr))` throughout the execution. This serves as the ultimate barrier against common bugs like "off-by-one" errors.
* 🛡️ **Suffix Stability:** We formally guaranteed that when shuffling a prefix of the array, the remaining elements (the suffix) are left completely untouched.

## 🧠 Engineering Solutions to Complex Challenges
One of the most significant challenges was dealing with the limitations of the Dafny verifier. Initially, leaving the swap logic inline inside the `while` loop caused verification timeouts and failures. Dafny struggled to re-prove the multiset property for the entire array at every single iteration. 

**Our Solution:** We decoupled and extracted the swap logic into an isolated, atomic helper method named `SwapInPrefix`. This architectural change allowed us to prove the "conservation of elements" property just *once* for a single swap, and elegantly reuse that proof inside the main loop.

## 🔬 Functional vs. Probabilistic Correctness
As detailed in our documentation, we successfully obtained and verified **functional correctness** (the output is guaranteed to be a valid permutation). However, verifying that it is a *uniformly random* permutation requires specialized frameworks (e.g., Probabilistic Hoare Logic) which are beyond standard Dafny capabilities. 

This was a deliberate design choice: by using nondeterminism, we successfully separated the abstract logic of the shuffle from the concrete implementation of a random number generator. Our mathematical proof remains perfectly valid regardless of whether a `LinearCongruentialGenerator` or a `SecureRandom` seed is used in the final compiled code.

## 🚀 How to Run & Compilation Note

**Prerequisites:** To view the formal verification in action, we recommend using **Visual Studio Code** and installing the official **Dafny extension**. 

Once installed, simply opening the `src/FisherYatesShuffle.dfy` file will trigger the Dafny verifier in the background, which will mathematically prove the assertions and loop invariants in real-time.

**Execution & Nondeterminism:** 
The project includes a `Main` method with an example run. However, please note a crucial compiler behavior: in a compiled target (such as C# or Java), Dafny's nondeterministic operator (`:|`) typically picks the first valid value (e.g., `0`). 

Because of this, the example run will appear deterministic unless a concrete Pseudo-Random Number Generator (PRNG) is substituted for the nondeterministic choice. Our verification proves the algorithm's safety independently of this final implementation detail.

## 📄 Source Code & Documentation

* 💻 **[Dafny Source Code](src/FisherYates.dfy):** The complete, formally verified implementation of the algorithm, including the atomic `SwapInPrefix` helper and the loop invariants.
* 📖 **[Research Paper Case Study (PDF)](docs/fisher_yates_case_study.pdf):** To see exactly how we mapped informal properties into formal specifications, constructed loop invariants, and handled the abstract semantics of the algorithm, please read our full research paper.

