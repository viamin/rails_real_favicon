# frozen_string_literal: true

# The test suite runs on the isolated harness in ci/ (see ci/test_helper.rb).
# This file keeps "require 'test_helper'" working for runners that put the
# "test" directory on the load path.
require File.expand_path('../ci/test_helper', __dir__)
