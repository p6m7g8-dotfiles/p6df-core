######################################################################
#<
#
# Function: p6df::core::path::if(dir)
#
#  Args:
#	dir -
#
#>
######################################################################
p6df::core::path::if() {
  local dir="$1"

  if [[ -d "$dir" ]]; then
    path+=($dir)
  fi
}

######################################################################
#<
#
# Function: p6df::core::path::cd::if(dir)
#
#  Args:
#	dir -
#
#>
######################################################################
p6df::core::path::cd::if() {
  local dir="$1"

  if [[ -d "$dir" ]]; then
    cdpath+=($dir)
  fi
}

######################################################################
#<
#
# Function: p6df::core::path::init(dir)
#
#  Args:
#	dir -
#
#>
######################################################################
p6df::core::path::init() {
  local dir="$1"

  path=()
  path+=($dir/bin)
  path+=($dir/../p6common/bin)
  p6df::core::path::if /opt/X11/bin
  p6df::core::path::if /opt/homebrew/bin # m1
  p6df::core::path::if /opt/homebrew/sbin # m1
  p6df::core::path::if /usr/local/bin
  p6df::core::path::if /usr/local/sbin
  p6df::core::path::if /usr/bin
  p6df::core::path::if /usr/sbin
  p6df::core::path::if /bin
  p6df::core::path::if /sbin
}

######################################################################
#<
#
# Function: p6df::core::path::module::init(module, dir)
#
#  Args:
#	module -
#	dir -
#
#>
######################################################################
p6df::core::path::module::init() {
  local module="$1"
  local dir="$2"

  # %repo
  p6df::core::module::parse "$module"
  local path_func=${repo[path_init]}
  unset repo

  if type -f "$path_func" >/dev/null 2>&1; then
    p6_run_yield "$path_func $module $dir"
  fi

  p6_return_void
}

######################################################################
#<
#
# Function: p6df::core::path::cd::init()
#
#  Environment:	 P6_DFZ_SRC_DIR P6_DFZ_SRC_FOCUSED_DIR P6_DFZ_SRC_GH_DIR P6_DFZ_SRC_P6M7G8_ACTIONS_DIR P6_DFZ_SRC_P6M7G8_AUTOMATION_DIR P6_DFZ_SRC_P6M7G8_DIR P6_DFZ_SRC_P6M7G8_DOTFILES_DIR P6_DFZ_SRC_WORK_ARKESTRO_DIR P6_DFZ_SRC_WORK_DIR
#>
######################################################################
p6df::core::path::cd::init() {

  PYTHONPATH=
  cdpath=()
  p6df::core::path::cd::if $P6_DFZ_SRC_GH_DIR
  p6df::core::path::cd::if $P6_DFZ_SRC_DIR
  p6df::core::path::cd::if $P6_DFZ_SRC_P6M7G8_DIR
  p6df::core::path::cd::if $P6_DFZ_SRC_P6M7G8_DOTFILES_DIR
  p6df::core::path::cd::if $P6_DFZ_SRC_P6M7G8_AUTOMATION_DIR
  p6df::core::path::cd::if $P6_DFZ_SRC_P6M7G8_ACTIONS_DIR
  p6df::core::path::cd::if $P6_DFZ_SRC_FOCUSED_DIR
  p6df::core::path::cd::if $P6_DFZ_SRC_WORK_DIR
  p6df::core::path::cd::if $P6_DFZ_SRC_WORK_ARKESTRO_DIR
}

######################################################################
#<
#
# Function: p6df::core::cdpath::module::init(module, dir)
#
#  Args:
#	module -
#	dir -
#
#>
######################################################################
p6df::core::cdpath::module::init() {
  local module="$1"
  local dir="$2"

  # %repo
  p6df::core::module::parse "$module"
  local cdpath_func=${repo[cdpath_init]}
  unset repo

  if type -f "$cdpath_func" >/dev/null 2>&1; then
    p6_run_yield "$cdpath_func $module $dir"
  fi

  p6_return_void
}

######################################################################
#<
#
# Function: p6df::core::fpath::module::init(module, dir)
#
#  Args:
#	module -
#	dir -
#
#>
######################################################################
p6df::core::fpath::module::init() {
  local module="$1"
  local dir="$2"

  # %repo
  p6df::core::module::parse "$module"
  local fpath_func=${repo[fpath_init]}
  unset repo

  if type -f "$fpath_func" >/dev/null 2>&1; then
    p6_run_yield "$fpath_func $module $dir"
  fi

  p6_return_void
}
