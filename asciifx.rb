#!/usr/bin/env ruby
# Minimal asciicast generator - executes Ruby code and captures output
require 'json'
require 'stringio'

class AsciiFX
  def initialize(width: 80, height: 24, title: "asciifx", prompt: ">> ")
    @width = width
    @height = height
    @title = title
    @prompt = prompt
    @time = 0.0
    @binding = TOPLEVEL_BINDING.dup
  end

  def generate(lines)
    events = []

    lines.each do |line|
      line = line.chomp
      next if line.empty?

      # Prompt
      events << event(@prompt)

      # Type each character
      line.each_char { |c| events << event(c) }
      events << event("\r\n")

      # Execute and capture output
      output = execute(line)
      unless output.empty?
        events << event(output)
      end
    end

    # Final pause
    @time += 3.0
    events << event("")

    output_cast(events)
  end

  private

  def execute(code)
    old_stdout = $stdout
    $stdout = StringIO.new

    begin
      result = eval(code, @binding)
      captured = $stdout.string
      # Show result if there's no printed output (like irb does)
      if captured.empty? && !result.nil?
        captured = "=> #{result.inspect}\r\n"
      elsif !captured.empty? && !captured.end_with?("\n")
        captured += "\r\n"
      else
        captured = captured.gsub("\n", "\r\n")
      end
      captured
    rescue => e
      "#{e.class}: #{e.message}\r\n"
    ensure
      $stdout = old_stdout
    end
  end

  def event(text)
    @time += rand(0.05..0.15)
    [@time.round(4), "o", text]
  end

  def output_cast(events)
    header = { version: 2, width: @width, height: @height, title: @title }
    puts header.to_json
    events.each { |e| puts e.to_json }
  end
end

if __FILE__ == $0
  lines = ARGF.readlines
  AsciiFX.new.generate(lines)
end
