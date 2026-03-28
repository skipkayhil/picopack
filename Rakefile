# frozen_string_literal: true

require "bundler/gem_tasks"
require "megatest/test_task"

Megatest::TestTask.create

require "rubocop/rake_task"

RuboCop::RakeTask.new

task default: %i[test rubocop]
