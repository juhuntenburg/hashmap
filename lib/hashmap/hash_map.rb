require_relative 'node'
require_relative 'linked_list'

class HashMap
  attr_accessor :load_factor, :capacity, :buckets

  def initialize(capacity=16, load_factor=0.75)
    @capacity = capacity
    @load_factor = load_factor
    @buckets = Array.new(capacity) { LinkedList.new }
    super()
  end

  def hash(key)
    hash_code = 0
    prime_number = 31
    key.each_char { |char| hash_code = prime_number * hash_code + char.ord }
    hash_code
  end

  def get_index(key)
    index = hash(key) % capacity
    raise IndexError if index.negative? || index >= buckets.length
    index
  end

  def grow_buckets
    copied_entries = self.entries
    self.capacity *= 2
    self.buckets = Array.new(capacity) { LinkedList.new }
    copied_entries.each { |entry| self.set(entry[0], entry[1]) }
  end

  def set(key, value)
    index = get_index(key)
    existing = buckets[index].find_key(key)
    existing ? existing.value = value : buckets[index].append(key, value)
    grow_buckets if length > capacity * load_factor
    nil
  end

  def get(key)
    index = get_index(key)
    existing = buckets[index].find_key(key)
    existing ? existing.value : nil
  end

  def has?(key)
    index = get_index(key)
    buckets[index].contains_key?(key)
  end

  def remove(key)
    index = get_index(key)
    existing = buckets[index].remove_key(key)
    existing ? existing.value : nil
  end

  def keys
    keys = []
    buckets.each do |bucket|
      current_node = bucket.head
      while current_node
        keys << current_node.key
        current_node = current_node.next_node
      end
    end
    keys
  end

  def values
    values = []
    buckets.each do |bucket|
      current_node = bucket.head
      while current_node
        values << current_node.value
        current_node = current_node.next_node
      end
    end
    values
  end

  def entries
    entries = []
    buckets.each do |bucket|
      current_node = bucket.head
      while current_node
        entries << [current_node.key, current_node.value]
        current_node = current_node.next_node
      end
    end
    entries
  end

  def clear
    initialize(capacity, load_factor)
  end


  def length
    count = 0
    buckets.each do |bucket|
      count += bucket.size
    end
    count
  end

end
