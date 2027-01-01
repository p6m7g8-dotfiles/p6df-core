# shellcheck shell=bash

######################################################################
#<
#
# Function: p6df::core::completions::module::init(module, dir)
#
#  Args:
#	module -
#	dir -
#
#>
######################################################################
p6df::core::completions::module::init() {
  local module="$1"
  local dir="$2"

  # %repo
  p6df::core::module::parse "$module"
  local completions_func=${repo[completion]}
  unset repo

  if type -f "$completions_func" >/dev/null 2>&1; then
    p6_run_yield "$completions_func $module $dir"
  fi

  p6_return_void
}
