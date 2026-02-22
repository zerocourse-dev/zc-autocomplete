# frozen_string_literal: true

require "spec_helper"

RSpec.describe Autocomplete do
  subject(:ac) { described_class.new }

  # ── Insert & Search ──

  describe "#insert and #search" do
    it "finds inserted words" do
      ac.insert("hello")
      expect(ac.search("hello")).to be true
    end

    it "returns false for words not inserted" do
      ac.insert("hello")
      expect(ac.search("world")).to be false
    end

    it "distinguishes prefixes from complete words" do
      ac.insert("hello")
      expect(ac.search("hell")).to be false
    end

    it "handles overlapping words" do
      ac.insert("app")
      ac.insert("apple")
      expect(ac.search("app")).to be true
      expect(ac.search("apple")).to be true
    end

    it "raises ArgumentError for empty word" do
      expect { ac.insert("") }.to raise_error(ArgumentError)
    end

    it "returns self for chaining" do
      expect(ac.insert("hello")).to eq(ac)
    end
  end

  # ── starts_with ──

  describe "#starts_with" do
    before do
      ac.insert("hello")
      ac.insert("help")
    end

    it "returns true for valid prefix" do
      expect(ac.starts_with("hel")).to be true
    end

    it "returns true for exact word" do
      expect(ac.starts_with("hello")).to be true
    end

    it "returns false for non-existent prefix" do
      expect(ac.starts_with("xyz")).to be false
    end

    it "returns true for empty prefix (always matches)" do
      expect(ac.starts_with("")).to be true
    end
  end

  # ── Autocomplete ──

  describe "#autocomplete" do
    before do
      %w[hello help heap hero world].each { |w| ac.insert(w) }
    end

    it "returns words matching the prefix" do
      expect(ac.autocomplete("hel")).to contain_exactly("hello", "help")
    end

    it "returns all words for empty prefix" do
      expect(ac.autocomplete("")).to contain_exactly("hello", "help", "heap", "hero", "world")
    end

    it "returns empty array for non-matching prefix" do
      expect(ac.autocomplete("xyz")).to eq([])
    end

    it "returns exact word if prefix is a complete word" do
      expect(ac.autocomplete("hello")).to eq(["hello"])
    end

    it "results are sorted alphabetically" do
      result = ac.autocomplete("he")
      expect(result).to eq(result.sort)
    end
  end

  # ── insert_with_frequency & top_suggestions ──

  describe "#insert_with_frequency and #top_suggestions" do
    before do
      ac.insert_with_frequency("the", 1000)
      ac.insert_with_frequency("them", 500)
      ac.insert_with_frequency("then", 300)
      ac.insert_with_frequency("there", 200)
      ac.insert_with_frequency("these", 100)
    end

    it "returns top N by frequency" do
      result = ac.top_suggestions("the", 3)
      expect(result).to eq(["the", "them", "then"])
    end

    it "returns all if fewer than N matches" do
      result = ac.top_suggestions("thes", 10)
      expect(result).to eq(["these"])
    end

    it "breaks ties alphabetically" do
      ac.insert_with_frequency("alpha", 50)
      ac.insert_with_frequency("able", 50)
      result = ac.top_suggestions("a", 2)
      expect(result).to eq(["able", "alpha"])
    end

    it "returns empty for non-matching prefix" do
      expect(ac.top_suggestions("xyz")).to eq([])
    end
  end

  # ── Delete ──

  describe "#delete" do
    before do
      ac.insert("hello")
      ac.insert("help")
    end

    it "returns true and removes the word" do
      expect(ac.delete("hello")).to be true
      expect(ac.search("hello")).to be false
    end

    it "does not affect other words" do
      ac.delete("hello")
      expect(ac.search("help")).to be true
    end

    it "returns false for non-existent word" do
      expect(ac.delete("world")).to be false
    end

    it "deleted word no longer appears in autocomplete" do
      ac.delete("hello")
      expect(ac.autocomplete("hel")).to eq(["help"])
    end
  end

  # ── Size & Word Count ──

  describe "#size" do
    it "returns 1 for empty trie (root node)" do
      expect(ac.size).to eq(1)
    end

    it "counts all nodes including root" do
      ac.insert("ab")
      # root -> a -> b = 3 nodes
      expect(ac.size).to eq(3)
    end

    it "shares nodes for common prefixes" do
      ac.insert("abc")
      ac.insert("abd")
      # root -> a -> b -> c, b -> d = 5 nodes
      expect(ac.size).to eq(5)
    end
  end

  describe "#word_count" do
    it "returns 0 for empty trie" do
      expect(ac.word_count).to eq(0)
    end

    it "counts all inserted words" do
      ac.insert("hello")
      ac.insert("help")
      ac.insert("world")
      expect(ac.word_count).to eq(3)
    end

    it "does not double-count re-inserted words" do
      ac.insert("hello")
      ac.insert("hello")
      expect(ac.word_count).to eq(1)
    end

    it "decreases after delete" do
      ac.insert("hello")
      ac.insert("world")
      ac.delete("hello")
      expect(ac.word_count).to eq(1)
    end
  end

  # ── KMP ──

  describe "#kmp_build_table" do
    it "builds correct failure table for ABABAC" do
      expect(ac.kmp_build_table("ABABAC")).to eq([0, 0, 1, 2, 3, 0])
    end

    it "builds correct table for AABAAAB" do
      expect(ac.kmp_build_table("AABAAAB")).to eq([0, 1, 0, 1, 2, 2, 3])
    end

    it "returns [0] for single character" do
      expect(ac.kmp_build_table("A")).to eq([0])
    end

    it "returns all zeros for no repeats" do
      expect(ac.kmp_build_table("ABCD")).to eq([0, 0, 0, 0])
    end
  end

  describe "#kmp_search" do
    it "finds pattern in text" do
      expect(ac.kmp_search("ABABABABAC", "ABABAC")).to eq([4])
    end

    it "finds all overlapping occurrences" do
      expect(ac.kmp_search("aaaaaa", "aa")).to eq([0, 1, 2, 3, 4])
    end

    it "returns empty for no match" do
      expect(ac.kmp_search("hello world", "xyz")).to eq([])
    end

    it "finds pattern at start" do
      expect(ac.kmp_search("hello world", "hello")).to eq([0])
    end

    it "finds pattern at end" do
      expect(ac.kmp_search("hello world", "world")).to eq([6])
    end

    it "handles pattern longer than text" do
      expect(ac.kmp_search("hi", "hello")).to eq([])
    end

    it "finds multiple non-overlapping occurrences" do
      expect(ac.kmp_search("abcabcabc", "abc")).to eq([0, 3, 6])
    end
  end
end
