kind: gh
---
# The owner's admin bypass replaces author approvals, so this change isn't needed.
gh pr close 427 --delete-branch
# Merge the reviewer approvals check with the owner's admin bypass, as Yousef approved on 2026-12-01.
gh pr merge 426 --merge --admin --subject "Check both reviewer approvals before the merge queue merges (#426)"
