module Nostr
  class Event
    class ValidationError < StandardError; end

    attr_reader :pubkey, :kind, :created_at, :tags, :content, :pow, :delegation, :errors
    attr_accessor :id, :sig

    def initialize(
      kind:,
      pubkey: nil,
      created_at: nil,
      tags: [],
      content: nil,
      id: nil,
      sig: nil,
      pow: nil,
      delegation: nil
    )
      @pubkey = pubkey
      @created_at = created_at || Time.now.utc.to_i
      @kind = kind
      @tags = tags
      @content = content
      @id = id
      @sig = sig
      @pow = pow
      @delegation = delegation
    end

    def pubkey=(value)
      return if @pubkey == value

      @pubkey = value
      reset!
    end

    def signable?
      @errors = []
      validate_presence
      validate_kind_and_pubkey
      validate_created_at
      validate_tags_and_content
      validate_signature

      raise ValidationError, @errors.join(', ') if @errors.any?

      true
    end

    # Serialization used to compute the event identifier, see NIP-01.
    def serialize
      [0, @pubkey, @created_at, @kind, @tags, @content]
    end

    # Event payload sent to relays, see NIP-01.
    def to_h
      {
        kind: @kind,
        pubkey: @pubkey,
        created_at: @created_at,
        tags: @tags,
        content: @content,
        id: @id,
        sig: @sig
      }
    end

    private

    def validate_presence
      @errors << 'Kind is missing' if @kind.nil?
      @errors << 'Created at is missing' if @created_at.nil?
    end

    def validate_kind_and_pubkey
      @errors << 'Pubkey must be a string' if @pubkey && !@pubkey.is_a?(String)
      @errors << 'Kind must be an integer' unless @kind.is_a?(Integer)
    end

    def validate_tags_and_content
      @errors << 'Tags must be an array' unless @tags.is_a?(Array)
      @errors << 'Content must be a string' if @content && !@content.is_a?(String)
    end

    def validate_signature
      @errors << 'ID must be a string' if @id && !@id.is_a?(String)
      @errors << 'Signature must be a string' if @sig && !@sig.is_a?(String)
      @errors << 'POW must be an integer' if @pow && !@pow.is_a?(Integer)
      @errors << 'Delegation must be an array' if @delegation && !@delegation.is_a?(Array)
    end

    def validate_created_at
      return unless @created_at

      timestamp = if @created_at.is_a?(Time)
                    @created_at.to_i
                  elsif @created_at.is_a?(Integer)
                    @created_at
                  elsif @created_at.respond_to?(:to_time)
                    @created_at.to_time.to_i
                  else
                    raise ArgumentError
                  end

      return if timestamp.is_a?(Integer) && timestamp >= 0

      @errors << 'Created at is not a valid timestamp'
    rescue ArgumentError
      @errors << 'Created at must be a valid datetime or Unix timestamp'
    end

    def reset!
      @id = nil
      @sig = nil
    end
  end
end
