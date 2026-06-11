# Guia de Escolha de Licencas

Este guia ajuda a escolher a licenca apropriada para novos repositorios e projetos.

---

## 1. As Tres Licencas do Projeto

### A. MIT License (Permissiva)
* **O que e**: Uma licenca extremamente permissiva. Qualquer pessoa pode usar, modificar, distribuir e ate vender o software, inclusive de forma fechada (comercial).
* **Unica Exigencia**: O aviso de copyright e a licenca MIT original devem ser incluidos em todas as copias do software.
* **Cenario Ideal**: Projetos onde voce deseja o maximo de adocao e nao se importa se outras pessoas usarem o codigo em softwares comerciais proprietarios.
* **Exemplos no seu Workspace**: `8021x-eap-tls-lab`, `ffmpeg`.

### B. GPLv3 (Copyleft Forte Moderno)
* **O que e**: Uma licenca de copyleft forte. Qualquer um pode usar, modificar e distribuir o codigo. No entanto, se eles distribuirem o software modificado, sao **obrigatoriamente forcados** a liberar o codigo-fonte completo sob a mesma licenca GPLv3.
* **Protecoes Adicionais**: Contem clausulas explicitas de concessao de patentes e impede a tivoizacao (bloqueio de execucao em hardware fechado).
* **Cenario Ideal**: Projetos em que voce quer garantir que qualquer melhoria feita por terceiros continue sendo obrigatoriamente de codigo aberto. Ideal para ferramentas de sistema, daemons e projetos eBPF independentes.
* **Exemplos no seu Workspace**: `sys-inspector`, `memusage`.

### C. GPLv2 (Copyleft Forte Classico)
* **O que e**: Semelhante a GPLv3, mas sem as clausulas modernas de patentes e tivoizacao.
* **Cenario Ideal**: Necessario principalmente para compatibilidade com o Kernel do Linux (que e GPLv2) ou ao criar ferramentas que integram diretamente com APIs do Linux Kernel de forma restritiva.
* **Exemplos no seu Workspace**: `notes/tools/susemanager-api`.

---

## 2. Matriz de Decisao Rapida

| Cenario | Licenca Recomendada |
| :--- | :---: |
| Quero adocao maxima e nao me importo com uso comercial fechado | **MIT** |
| Quero forcar que qualquer derivado continue sendo codigo aberto | **GPLv3** |
| O projeto e um modulo/extensao integrada ao Kernel do Linux | **GPLv2** |
| Integracao com outros softwares GPLv3 existentes | **GPLv3** |
