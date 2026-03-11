// Fisher–Yates Shuffle — Formal Methods Case Study (Abstract Specification)
// This version uses nondeterminism (:|) to model random choice, making it
// ideal for pure verification proofs without implementation details like RNGs, PRNGS.

// we have an array [0...n-1] which we want to shuffle
// we will prove that the output array is a permutation of the input array
// we have 2 main parts in that array [0...k-1] which we want to shuffle (the prefix)
// and [k...n-1] which we want to leave untouched (the suffix)

module FisherYatesShuffleAbstract {

  // --- 1. Multiset Helpers ---
  //we transform an array into a multiset for easier reasoning about permutations, for simplicity we assume arrays of integers

  function multisetOf(a: array<int>): multiset<int>
    reads a
  {
    multiset(a[..])
  }

  //we transform a subrange of an array into a multiset
  function multisetOfRange(a: array<int>, lo: int, hi: int): multiset<int>
    requires 0 <= lo <= hi <= a.Length //valid reange bounds
    reads a //we read the array
  {
    multiset(a[lo..hi]) //we convert this into a slice and then into a multiset
  }

  // a predicate that checks if an array is a permutation of a given multiset
  predicate IsPermutationOf(a: array<int>, m: multiset<int>)
    reads a
  {
    multisetOf(a) == m //does the multiset of a is equal to the multiset m
  }


  // --- 2. Atomic Operations ---

  // Swaps two elements and proves locally that the prefix multiset is preserved.
  method SwapInPrefix(a: array<int>, i: int, j: int, bound: int)
    requires 0 <= i < bound <= a.Length // having a valid range
    requires 0 <= j < bound <= a.Length
    modifies a

    ensures multisetOf(a) == old(multisetOf(a)) // the global multiset is preserved


    ensures forall idx :: bound <= idx < a.Length ==> a[idx] == old(a[idx])

    ensures multisetOfRange(a, 0, bound) == old(multisetOfRange(a, 0, bound))
  {
    //perform the swap
    var tmp := a[i];
    a[i] := a[j];
    a[j] := tmp;
    // Dafny can deduce the postconditions directly from the swap logic
    // because i and j are strictly inside [0, bound).
  }

  // --- 3. The Algorithm (Abstract) ---

  // Shuffles the prefix [0..k) using nondeterministic choice via ':|'
  method PartialShuffle(arr: array<int>, k: int)
    requires 0 <= k <= arr.Length //We have a valid range into the arrays
    modifies arr
    ensures multisetOf(arr) == old(multisetOf(arr)) // the permutation preserves the global multiset
    ensures forall i :: k <= i < arr.Length ==> arr[i] == old(arr[i]) // the suffix is untouched
    ensures multisetOfRange(arr, 0, k) == old(multisetOfRange(arr, 0, k)) // the prefix is a permutation of the initial prefix
  {
    if k <= 1 { return; } // No need to shuffle if k <= 1

    // Ghost snapshot to anchor the proof
    ghost var initialPrefix := old(multisetOfRange(arr, 0, k));


    var last_index := k - 1;

    while last_index > 0
      invariant 0 <= last_index < k
      // We maintain that the prefix remains a permutation of the initial prefix
      invariant multisetOfRange(arr, 0, k) == initialPrefix

      // We maintain that the suffix is untouched
      invariant forall i :: k <= i < arr.Length ==> arr[i] == old(arr[i])

      invariant multisetOf(arr) == old(multisetOf(arr)) // we say the multiset is preserved at each step
      decreases last_index
    {
      // ABSTRACT RANDOMNESS:
      // "Let rand_index be any value such that 0 <= rand_index <= last_index"
      //
      // NOTE ON EXECUTION:
      // While this validates mathematically for ANY choice, on compile and run,
      // the compiler must pick a specific value. It will typically pick the FIRST valid
      // value (e.g., 0) every time. It "runs", but it is not "random".
      var rand_index :| 0 <= rand_index && rand_index <= last_index; // considering a nondeteministic choice, truly random with 1/n change

      //we do the swap
      SwapInPrefix(arr, last_index, rand_index, k);

      //move to the next posistion
      last_index := last_index - 1;
    }
  }

  // Now having a shuffle method that shuffles the entire array
  //because the array is finite we can just call PartialShuffle with arr.Length
  method FisherYatesShuffle(arr: array<int>)
    modifies arr
    ensures IsPermutationOf(arr, old(multisetOf(arr)))
  {
    PartialShuffle(arr, arr.Length);
  }

  // --- 4. Example Run Method ---
  method Main() {
    var arr := new int[5];
    arr[0] := 10; arr[1] := 20; arr[2] := 30; arr[3] := 40; arr[4] := 50;

    print "Original: ";
    var i := 0;
    while i < arr.Length {
      print arr[i], " ";
      i := i + 1;
    }
    print "\n";

    FisherYatesShuffle(arr);

    print "Shuffled (Deterministic in Abstract Version): ";
    i := 0;
    while i < arr.Length {
      print arr[i], " ";
      i := i + 1;
    }
    print "\n";
  }
}