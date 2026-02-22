# frozen_string_literal: true

# Autocomplete Engine
#
# A trie-based autocomplete system with prefix search, frequency ranking,
# and KMP substring matching.
#
# Hint: Implement in this order:
#   1. TrieNode (provided), insert, search, starts_with
#   2. autocomplete (collect all words under a prefix node)
#   3. insert_with_frequency, top_suggestions (frequency-ranked)
#   4. kmp_build_table, kmp_search (KMP string matching)
#   5. delete, size, word_count

class Autocomplete
  # A node in the trie. Provided — do not modify.
  TrieNode = Struct.new(:children, :end_of_word, :frequency) do
    def initialize
      super({}, false, 0)
    end
  end

  # Initialize an empty trie.
  def initialize
    raise NotImplementedError, "Implement initialize"
  end

  # Insert a word into the trie.
  #
  # @param word [String] the word to insert (non-empty)
  # @return [self]
  # @raise [ArgumentError] if word is empty
  #
  # Examples:
  #   insert("hello")
  #   insert("help")
  def insert(word)
    raise NotImplementedError, "Implement insert"
  end

  # Insert a word with a frequency count (for ranking suggestions).
  #
  # @param word [String] the word to insert
  # @param frequency [Integer] usage frequency (positive)
  # @return [self]
  #
  # Examples:
  #   insert_with_frequency("the", 1000)
  #   insert_with_frequency("hello", 50)
  def insert_with_frequency(word, frequency)
    raise NotImplementedError, "Implement insert_with_frequency"
  end

  # Check if a word exists in the trie.
  #
  # @param word [String]
  # @return [Boolean]
  #
  # Examples:
  #   search("hello") => true (if inserted)
  #   search("hell")  => false (prefix exists but not a complete word)
  def search(word)
    raise NotImplementedError, "Implement search"
  end

  # Check if any word in the trie starts with the given prefix.
  #
  # @param prefix [String]
  # @return [Boolean]
  def starts_with(prefix)
    raise NotImplementedError, "Implement starts_with"
  end

  # Return all words that start with the given prefix.
  #
  # @param prefix [String]
  # @return [Array<String>] matching words (sorted alphabetically)
  #
  # Examples:
  #   After inserting "hello", "help", "world":
  #   autocomplete("hel") => ["hello", "help"]
  def autocomplete(prefix)
    raise NotImplementedError, "Implement autocomplete"
  end

  # Return top N suggestions for a prefix, ranked by frequency (highest first).
  # Break ties alphabetically.
  #
  # @param prefix [String]
  # @param n [Integer] max number of suggestions
  # @return [Array<String>] top N words by frequency
  #
  # Examples:
  #   After inserting "the" (freq 1000), "them" (freq 500), "then" (freq 300):
  #   top_suggestions("the", 2) => ["the", "them"]
  def top_suggestions(prefix, n = 10)
    raise NotImplementedError, "Implement top_suggestions"
  end

  # Delete a word from the trie. Returns true if the word existed, false otherwise.
  # Only unmarks end_of_word — does not remove nodes (simplifies implementation).
  #
  # @param word [String]
  # @return [Boolean] true if word was found and deleted
  def delete(word)
    raise NotImplementedError, "Implement delete"
  end

  # Return the number of nodes in the trie.
  #
  # @return [Integer]
  def size
    raise NotImplementedError, "Implement size"
  end

  # Return the number of complete words stored in the trie.
  #
  # @return [Integer]
  def word_count
    raise NotImplementedError, "Implement word_count"
  end

  # Build the KMP failure table for a pattern.
  #
  # @param pattern [String]
  # @return [Array<Integer>] failure table
  #
  # Examples:
  #   kmp_build_table("ABABAC") => [0, 0, 1, 2, 3, 0]
  def kmp_build_table(pattern)
    raise NotImplementedError, "Implement kmp_build_table"
  end

  # Search for all occurrences of pattern in text using KMP.
  #
  # @param text [String] the text to search in
  # @param pattern [String] the pattern to find
  # @return [Array<Integer>] starting indices of all matches
  #
  # Examples:
  #   kmp_search("ABABABABAC", "ABABAC") => [4]
  #   kmp_search("aaaaaa", "aa")         => [0, 1, 2, 3, 4]
  def kmp_search(text, pattern)
    raise NotImplementedError, "Implement kmp_search"
  end
end
