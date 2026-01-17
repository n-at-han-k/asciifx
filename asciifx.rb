#!/usr/bin/env ruby
# Minimal asciicast generator - iterates line by line, outputs asciicast v2 format
require 'json'

class AsciiFX
  def initialize(width: 80, height: 24, title: "asciifx", prompt: ">>> ")
    @width = width
    @height = height
    @title = title
    @prompt = prompt
    @time = 0.0
  end

  def generate(lines)
    events = []

    lines.each do |line|
      # Prompt
      events << event(@prompt)

      # Each character
      line.chomp.each_char do |char|
        events << event(char)
      end

      # Newline
      events << event("\r\n")
    end

    # Final pause
    @time += 3.0
    events << event("")

    output(events)
  end

  private

  def event(text)
    @time += rand(0.05..0.15)
    [@time.round(4), "o", text]
  end

  def output(events)
    header = {
      version: 2,
      width: @width,
      height: @height,
      title: @title
    }

    puts header.to_json
    events.each { |e| puts e.to_json }
  end
end

# Usage
if __FILE__ == $0
  lines = ARGF.readlines
  AsciiFX.new.generate(lines)
end
