# SPDX-License-Identifier: MIT
# Hook for kind profile-discharge (plan 25-01, TOOL-12, W22).
# In plan 25-01 this hook COUNTS and refuses nothing beyond what the schema DSL already proves: the
# three value refusals, the derived rule set, the named debt pair and the three resolvers are plan
# 25-02's. Landing the skeleton here keeps A7 atomic -- the schema, the inventory, the record and the
# kind's dispatch land in one commit -- and claims no check that does not exist yet.
# Failure tokens: none of this hook's own. The generic record tokens apply and are named by
#   records.cmake (profile-discharge-file-missing, -file-empty, -parse, -empty, -duplicate-id,
#   -unknown-key, -missing, -type, -id-missing, -id-extra), and the id inventory is compared to
#   data/expected/discharge-rules.ids in both directions.
# Stats: discharge-rows=<n>, the rows this kind read.
cmake_minimum_required(VERSION 3.25)

function(hook_record id rec)
  gate_incr(pd-discharge-rows)
endfunction()

function(hook_finish)
  gate_count(pd_dn pd-discharge-rows)
  gate_stat(discharge-rows "${pd_dn}")
endfunction()
