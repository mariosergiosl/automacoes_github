#!/bin/bash
#===============================================================================
#          FILE:  push_folder_to_github.bash
#   DESCRIPTION:  Pushes local folder content to a new or existing GitHub repository.
#===============================================================================

# Solicita o nome da pasta local
read -p "Digite o nome da pasta local do repositorio: " repo_folder

# Verifica se a pasta existe
if [[ ! -d "$repo_folder" ]]; then
  echo "Pasta '$repo_folder' nao encontrada!"
  exit 1
fi

cd "$repo_folder" || exit 1

# Solicita o nome do repositorio remoto (padrao igual ao nome da pasta)
read -p "Digite o nome do repositorio remoto no GitHub (default: $repo_folder): " repo_name
repo_name=${repo_name:-$repo_folder}

# Le o token do arquivo .github_token
if [[ -f ../.github_token ]]; then
  TOKEN=$(tr -d '\n\r' < ../.github_token)
elif [[ -f ../../.github_token ]]; then
  TOKEN=$(tr -d '\n\r' < ../../.github_token)
else
  echo "Arquivo .github_token nao encontrado!"
  exit 1
fi

# Verifica se o repositorio existe no GitHub
repo_check=$(curl -s -H "Authorization: token $TOKEN" \
  https://api.github.com/repos/mariosergiosl/$repo_name)

if echo "$repo_check" | grep -q '"id":'; then
  echo "Repositorio remoto '$repo_name' existe no GitHub."
else
  echo "Repositorio remoto '$repo_name' NAO existe no GitHub!"
  echo "Criando repositorio remoto..."
  create_repo_response=$(curl -s \
    -H "Authorization: token $TOKEN" \
    -H "Accept: application/vnd.github.v3+json" \
    -d "{\"name\":\"$repo_name\", \"private\": false}" \
    https://api.github.com/user/repos)
  if echo "$create_repo_response" | grep -q '"id":'; then
    echo "Repositorio remoto '$repo_name' criado com sucesso!"
  else
    echo "Erro ao criar repositorio remoto!"
    exit 1
  fi
fi

# Inicializa git se necessario
if [[ ! -d .git ]]; then
  git init
fi

# Adiciona todos os arquivos e faz commit
git add .
git commit -m "Atualizando conteudo do repositorio $repo_name" || echo "Nenhuma alteracao para commitar."

# Adiciona o remoto e faz push usando token
git remote remove origin 2>/dev/null
git remote add origin "https://mariosergiosl:$TOKEN@github.com/mariosergiosl/$repo_name.git"
git branch -M main
git push -u origin main

echo "Repositorio '$repo_name' atualizado com sucesso!"
