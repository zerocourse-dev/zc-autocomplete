# Autocomplete Engine

A ZeroCourse project for Course 4.4: String Algorithms and Complexity Theory (Weeks 11-12).

## What You'll Build

Build a trie-based autocomplete system with prefix search, frequency-ranked suggestions, and KMP substring matching.

| Method | Description |
|--------|-------------|
| `insert(word)` | Insert a word into the trie |
| `insert_with_frequency(word, frequency)` | Insert with usage frequency |
| `search(word)` | Check if exact word exists |
| `starts_with(prefix)` | Check if any word has this prefix |
| `autocomplete(prefix)` | All words with prefix (sorted) |
| `top_suggestions(prefix, n)` | Top N words by frequency |
| `delete(word)` | Remove a word from the trie |
| `size` | Number of nodes in the trie |
| `word_count` | Number of complete words stored |
| `kmp_build_table(pattern)` | Build KMP failure table |
| `kmp_search(text, pattern)` | Find all pattern occurrences |

## Getting Started

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Run the tests (they will all fail initially):
   ```bash
   bundle exec rspec
   ```

3. Open `lib/autocomplete.rb` and implement each method.

4. Run the tests again to check your progress.

## Tips

- Start with `insert` and `search` — they're the foundation.
- A trie node has a hash of children (keyed by character), an `end_of_word` flag, and a `frequency`.
- `autocomplete` does a DFS from the prefix node to collect all complete words below it.
- `top_suggestions` is `autocomplete` but sorted by frequency instead of alphabetically.
- KMP is independent of the trie — implement it separately.
- The failure table tells you: "if there's a mismatch at position i, jump back to position table[i-1]."

## Running Tests

```bash
bundle exec rspec                         # Run all tests
bundle exec rspec --format doc            # Verbose output
bundle exec rspec spec/ -e "kmp_search"   # Run only specific tests
```
