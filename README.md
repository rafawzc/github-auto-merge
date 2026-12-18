# github-auto-merge

Auto-merge de PRs depois que o CI passa, reaproveitável em qualquer repo.

## Como funciona

1. Toda PR que não é rascunho (e não vem de fork) recebe o auto-merge ligado.
2. A branch principal é protegida exigindo os checks de CI do repo.
3. Quando todos os checks passam, o GitHub faz o merge sozinho e apaga a branch.

Para segurar uma PR: abra como **rascunho** ou rode `gh pr merge --disable-auto <número>`.

## Conteúdo

| Arquivo | Para quê |
|---|---|
| `.github/workflows/auto-merge.yml` | Workflow reutilizável (`workflow_call`), entrada `metodo`: `squash` (padrão), `merge` ou `rebase`. |
| `exemplo/.github/workflows/auto-merge.yml` | Arquivo curto que cada repo copia para chamar o reutilizável. |
| `configurar-repo.sh` | Liga o auto-merge no repo e protege a branch principal exigindo os checks. |

## Publicar (uma vez)

Publique esta pasta como um repositório no GitHub, por exemplo `<dono>/github-auto-merge`.
Repositório **público** pode ser chamado por qualquer repo. Se ficar **privado**, ative em
*Settings → Actions → General → Access* o acesso para os seus outros repos privados.

## Usar num repo

1. O repo precisa de um workflow de CI próprio (testes, lint...). Os `name:` dos jobs são os checks.
2. Copie `exemplo/.github/workflows/auto-merge.yml` para `.github/workflows/` do repo e troque `<dono>`.
3. Rode (precisa de `gh` logado como admin do repo e `jq`):

   ```bash
   ./configurar-repo.sh dono/repo "Testes" "Lint"
   ```

## Cuidados

- `enforce_admins` fica ligado: nem o dono faz push direto na branch principal, tudo passa por PR.
- `strict: true` exige a PR atualizada com a branch principal antes do merge.
- Merge feito pelo `GITHUB_TOKEN` não dispara outros workflows de `push` na branch principal.
- Se nenhum check for exigido, o auto-merge faz o merge na hora; por isso o script pede ao menos um.
