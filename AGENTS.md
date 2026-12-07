# AGENTS.md

## Allocator Handling Policy

- **Passing Allocator as Parameter:**  
  Whenever a function requires an allocator, it must receive it as a parameter.  
  - **Do not store the allocator globally or as a member variable** unless absolutely necessary.
  - **Only store the allocator** if it is impossible to pass it as a parameter (e.g., when the function is called from a listener or callback where you cannot inject the allocator).
- **Listener Functions:**  
  - Listener/callback functions should not perform allocations directly.
  - If allocation is required, the listener should call a separate function that takes the allocator as a parameter.
  - If the allocator cannot be passed into the listener, retrieve it from the stored allocator (as a last resort).
- **Separation of Concerns:**  
  - Functions that perform allocations must be clearly separated from those that do not.
  - Allocation logic should always be explicit and testable.

## Testing Requirements

- **Tests for All Functions:**  
  - Every function, especially those involving allocators, must have corresponding tests.
  - If a function cannot be tested directly, document the reason in the test file.
  - Tests should cover normal, edge, and error cases.
- **Test Location:**  
  - Place all tests in the appropriate test directory for the module.
  - If user-specific or scratch/test documentation is needed, use the `scratchpad/` folder.

## AI Workflow for Code Changes

1. **Planning:**  
   - Before making changes, plan the task in detail.
   - If the task is large, break it into smaller subtasks.
   - For large tasks, spawn multiple agents, each with its own branch.
2. **Branching:**  
   - For every AI-driven change, create a separate branch.
   - Name branches clearly to reflect the task or subtask.
   - The main agent coordinates, reviews, and merges all child agent branches.
3. **Implementation:**  
   - Implement the planned changes according to the allocator policy and testing requirements.
4. **Testing:**  
   - Write tests for every function, especially those involving allocators.
   - Run and verify all tests before reporting completion.
5. **Reporting:**  
   - Summarize what was changed, which files were affected, and the results of test runs.
   - If the task was split, report on the status and results of each sub-branch.
6. **User Review:**  
   - After reporting, the user will review and decide whether to merge the branch.

## User-Specific Documentation

- For user-specific notes, temporary docs, or planning artifacts, use the `scratchpad/` directory.

---

**Summary:**  
- Always pass allocators as parameters unless impossible; only store as a last resort.
- Listener functions do not allocate directly; they delegate to functions that accept allocators.
- Every function must have tests.
- All AI work is done on separate branches, with planning, implementation, testing, and reporting as standard steps.
- Use `scratchpad/` for user-specific or temporary documentation.
