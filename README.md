# Biblioteca de Automacoes Git e GitHub

Esta pasta contem scripts de automacao e templates para padronizar e agilizar tarefas do Git e GitHub.

## Conteudo

1. **new_repo.bash**: Script para criar novos repositorios locais e remotos.
2. **push_folder_to_github.bash**: Script para sincronizar e enviar pastas locais para o GitHub.
3. **update_git.bash**: Script unificado de sincronizacao do Git (add, commit, pull, push, tags) com suporte a hooks.
4. **templates/**:
   - **hook_pylint_flake8.bash**: Modelo para rodar testes estaticos (Flake8/Pylint).
   - **hook_pypi_publish.bash**: Modelo para compilar e enviar pacotes ao PyPI.

---

## Guia de Teste Rapido e Uso

### 1. Testando os Scripts Gerais

#### new_repo.bash
Este script cria um repositorio. Para testar:
1. Garanta que o arquivo `.github_token` exista na pasta pai.
2. Execute o script:
   ```bash
   bash new_repo.bash
   ```
3. Digite um nome temporario (ex: `teste-tmp-123`).
4. O script criara o repositorio remoto e a pasta local.
5. Se o teste passar, voce pode deletar a pasta local e o repositorio remoto no GitHub.

#### push_folder_to_github.bash
Este script envia uma pasta para o GitHub. Para testar:
1. Crie uma pasta de teste: `mkdir teste-pasta`.
2. Adicione um arquivo: `echo "teste" > teste-pasta/arquivo.txt`.
3. Execute o script:
   ```bash
   bash push_folder_to_github.bash
   ```
4. Informe `teste-pasta` como a pasta.
5. A pasta sera sincronizada com um repositorio de mesmo nome no GitHub.

---

### 2. Testando o Sistema de Hooks com update_git.bash

Para testar o funcionamento dos hooks locais de um projeto:

1. Copie o script unificado `update_git.bash` para a pasta do seu projeto.
2. Crie a pasta `scripts/` dentro da pasta do seu projeto.
3. **Para testar pre_commit (pylint/flake8)**:
   - Copie `templates/hook_pylint_flake8.bash` para `scripts/pre_commit.bash` no seu projeto.
   - Rode o script localmente no projeto:
     ```bash
     bash update_git.bash "Mensagem de teste"
     ```
   - O script executara os linters automaticamente antes de realizar o commit. Se o pylint/flake8 falhar, o commit sera abortado.
   - Caso queira ignorar os testes temporariamente, rode com o parametro `-T`:
     ```bash
     bash update_git.bash -T "Mensagem de teste"
     ```

4. **Para testar post_push (PyPI)**:
   - Copie `templates/hook_pypi_publish.bash` para `scripts/post_push.bash` no seu projeto.
   - O hook sera executado automaticamente logo apos o push do git ser concluido com sucesso.

---

## Regras Importantes

1. **Extensao de arquivos**: Sempre utilize `.bash` para scripts de automacao e hooks.
2. **Caracteres especiais**: Nao utilize acentos ou cedilhas em comentarios, variaveis ou mensagens internas para manter compatibilidade universal de terminal.
