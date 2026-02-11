---
description: Run Ralph (Autonomous AI Agent Loop)
---

To run Ralph, you first need to ensure the prerequisites are met:
1.  **Install jq for JSON parsing**:
    ```bash
    sudo apt-get install -y jq
    ```
2.  **Install & Authenticate Claude Code** (Required AI Engine):
    ```bash
    npm install -g @anthropic-ai/claude-code
    claude login
    ```

Once installed, you can run Ralph with this command:

```bash
/* turbo */
./scripts/ralph/ralph.sh --tool claude
```
