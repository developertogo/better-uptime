# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::CacheStore do
  before do
    Storage::CacheStore.reset!
  end

  describe "SQLite Adapter" do
    it "writes, reads, and deletes cache values" do
      Storage::CacheStore.write("test_key", { user: "john", role: "admin" }, expires_in: 60)
      
      expect(Storage::CacheStore.exist?("test_key")).to be true
      expect(Storage::CacheStore.read("test_key")).to eq({ user: "john", role: "admin" })

      Storage::CacheStore.delete("test_key")
      expect(Storage::CacheStore.exist?("test_key")).to be false
    end

    it "handles multi operations" do
      Storage::CacheStore.write_multi({ "k1" => "v1", "k2" => "v2" })
      
      expect(Storage::CacheStore.read_multi("k1", "k2")).to eq({ "k1" => "v1", "k2" => "v2" })
      
      Storage::CacheStore.delete_multi("k1", "k2")
      expect(Storage::CacheStore.read("k1")).to be_nil
    end

    it "handles atomic increments" do
      expect(Storage::CacheStore.increment("counter", 5)).to eq(5)
      expect(Storage::CacheStore.increment("counter", 2)).to eq(7)
    end
  end
end
