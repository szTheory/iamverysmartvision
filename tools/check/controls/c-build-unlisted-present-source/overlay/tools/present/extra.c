/* SPDX-License-Identifier: MIT */
/* Control c-build-unlisted-present-source (plan 23-02, TOOL-10): a tracked tools/present C source that the build's
 * ivs-present-sources.txt does not list. The c-build unlisted-source guard must report it. */
int ivs_extra_present_value(void);

int ivs_extra_present_value(void)
{
  return 23;
}
