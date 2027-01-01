# shellcheck shell=bash

######################################################################
#<
#
# Function: p6df::core::dev::graph([modules=$P6_DFZ_MODULES])
#
#  Args:
#	OPTIONAL modules - [$P6_DFZ_MODULES]
#
#  Environment:	 P6_DFZ_MODULES
#>
######################################################################
p6df::core::dev::graph() {
  local modules="${1:-$P6_DFZ_MODULES}"

  cat <<EOF
digraph p6m7g8_dotfiles {
 rankdir=LR;
# size="11,8.5";
# layout=neato;
# overlap=false;
# splines=true;
# pack=true;
# start="random";
# sep=0.1;
# edge [len=2];
# node[shape=oval,style=filled,fillcolor="#FFFFFF"];
EOF

  local module
  for module in $(p6_vertical "$modules"); do
    p6df::core::internal::recurse "$module" "DIR" "p6df::core::dev::dot"
  done

  p6_echo "}"
}

######################################################################
#<
#
# Function: p6df::core::dev::dot(module, dep)
#
#  Args:
#	module -
#	dep -
#
#>
######################################################################
p6df::core::dev::dot() {
  local module="$1"
  local dep="$2"

  module=$(p6_string_sanitize_dot_id "$module")
  dep=$(p6_string_sanitize_dot_id "$dep")

  p6_echo "$module -> $dep;"
}
