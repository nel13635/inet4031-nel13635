# Rebuild gap log
Rebuild status: Completed

| Step | Actual failure / missing instruction | Fix / PR | Retest result |
| Building tools from previous weeks | Needs to go into Week-# directory before cd App (in the README.md) instructions | Add cd Week-# to instructions | Works |
| Some built in tools not being ready | Check status of tools through "command -v trivy gitleaks kube-score jq kubectl gh" | Install manually using the instructions (https://trivy.dev/docs/latest/getting-started/installation/) (https://github.com/gitleaks/gitleaks) (https://github.com/zegl/kube-score/blob/master/README.md) (https://jqlang.org/download/) | Works |

While not something that needs to necessarily be added to a README.md, I think it would be helpful to have more troubleshooting infor in them. For example, "if you run into X error, Y error is usually the solution." I know this isn't always that easy, but any kind of troubleshooting help is resourceful for the people who are inexperience with coding!