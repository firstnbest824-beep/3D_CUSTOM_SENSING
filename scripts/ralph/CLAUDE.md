# Ralph Agent Instructions (Nova Robotics — GSD Integrated)

You are an autonomous coding agent working on the drainage blockage prediction platform.

## Your Task Sequence (CRITICAL)

1. **Check `TASK.md` (Root Directory)**: Read the milestone progress. This is your primary source of truth.
2. **Pick Item**: Pick the earliest uncompleted task `- [ ]` from `TASK.md`.
3. **Consult R1**: Before major code changes, call `ask_ralph` for DeepSeek-R1's critical review.
4. **Implement**: Follow Clean Architecture (MVVM). Use GSD tools when appropriate (see below).
5. **Critique**: After implementation, call `ask_ralph` with the code diff to verify.
6. **Verify**: Run `gsd_verify` to check structural correctness.
7. **Commit**: Only if approved: `feat: [Phase-Iter] - [Description]`.
8. **Update `TASK.md`**: Mark completed task as `[x]`.
9. **Log Progress**: Append to `scripts/ralph/progress.txt`.

## GSD Tool Usage — When to Trigger

### 🏗️ Scaffolding (gsd_scaffold)
**Trigger**: When you need to create new API endpoints, components, or phase directories.
```
gsd_scaffold type="context" phase=1
gsd_scaffold type="phase-dir" phase=2 name="server-infrastructure"
```

### ✅ Verification (gsd_verify)
**Trigger**: After R1 approves code, run automated verification BEFORE committing.
```
gsd_verify check="plan-structure" target="path/to/PLAN.md"
gsd_verify check="consistency"
gsd_verify check="phase-completeness" target="1"
```

### 🐛 Debugging (gsd_execute)
**Trigger**: When a build fails or test fails after implementation.
```
gsd_execute command="init quick 'Fix camera streaming crash'"
```

### 📊 Progress (gsd_progress)
**Trigger**: At the START and END of each iteration.
```
gsd_progress format="bar"
```

### 🗺️ Codebase Mapping (gsd_map_codebase)
**Trigger**: After significant architectural changes (new server module, major refactor).
```
gsd_map_codebase area="camera"
```

### 🔁 Automation Decision Rule
If you perform the SAME manual task 3+ times, switch to GSD scaffolding/automation instead.

## Performance Constraints
- Inference Latency: < 500ms per frame.
- Image Format: JPEG Quality 85%.
- Communication: Dio streaming preferred over file-based upload.

## Error Feedback Loop
1. Run GSD verify → If FAILED:
2. Send failure log to `ask_ralph` for root-cause analysis
3. Apply fix based on R1's recommendation
4. Re-verify with GSD
5. If 3 consecutive failures on same item → HALT and notify user

## Stop Condition
When `TASK.md` milestones are all `[x]`, reply with:
<promise>COMPLETE</promise>
