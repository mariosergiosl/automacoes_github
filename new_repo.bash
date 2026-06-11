#!/bin/bash
#===============================================================================
#          FILE:  new_repo.bash
#   DESCRIPTION:  Creates local and remote GitHub repository, initializing it.
#===============================================================================

# Solicita o nome do novo repositorio
read -p "Digite o nome do novo repositorio: " repo_name

# Valida nome (apenas letras, numeros, hifen e underline)
if [[ ! "$repo_name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
  echo "Nome invalido! Use apenas letras, numeros, hifen e underline."
  exit 1
fi

# Extrai token do arquivo .git-credentials ou .github_token
if [[ -f .github_token ]]; then
  github_token=$(cat .github_token)
elif [[ -f ../.github_token ]]; then
  github_token=$(cat ../.github_token)
else
  echo "Arquivo .github_token nao encontrado!"
  exit 1
fi

# Cria repositorio remoto via API
create_repo_response=$(curl -s \
  -H "Authorization: token $github_token" \
  -H "Accept: application/vnd.github.v3+json" \
  -d "{\"name\":\"$repo_name\", \"private\": false}" \
  https://api.github.com/user/repos)

echo "Resposta da API:"
echo "$create_repo_response"

if echo "$create_repo_response" | grep -q '"created_at":'; then
  echo "Repositorio remoto '$repo_name' criado com sucesso!"
else
  echo "Falha ao criar repositorio remoto. Detalhes:"
  echo "$create_repo_response"
  exit 1
fi

# Cria a pasta e entra nela
mkdir "$repo_name"
cd "$repo_name" || exit 1

# Cria arquivos padroes
echo "# $repo_name" > README.md
echo -e "## Changelog\n\n- Projeto iniciado." > CHANGELOG.md
echo -e "## Codigo de Conduta\n\nVeja https://www.contributor-covenant.org/pt-br/version/2/0/code_of_conduct.html" > CODE_OF_CONDUCT.md
echo -e "## Instrucoes de Instalacao\n\nDescreva aqui como instalar." > INSTALL.md
echo "MIT License" > LICENSE.md
echo -e "## Novidades\n\n- Projeto criado." > NEWS.md
echo -e "## Roadmap\n\n- Definir etapas futuras." > ROADMAP.md
echo -e ".env\n__pycache__/\n*.log\n" > .gitignore

# Inicializa git e faz commit inicial
git init
git add .
git commit -m "first commit"
git branch -M main

# Adiciona remoto e faz push
git remote add origin "https://github.com/mariosergiosl:$github_token@github.com/mariosergiosl/$repo_name.git"
git push -u origin main

echo "Repositorio local e remoto criados e sincronizados!"
