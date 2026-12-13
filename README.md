# Uptime Kuma modificado

> **Download pendente:** o pacote de instalação desta versão ainda não está disponível publicamente. Acompanhe a [página de versões](https://github.com/thisis-rodrigo/Uptime-modificado/releases). Os ZIPs automáticos de código-fonte do GitHub não incluem a imagem Docker.

Projeto independente baseado no [Uptime Kuma](https://github.com/louislam/uptime-kuma), criado por [Louis Lam](https://github.com/louislam) com a contribuição de [toda a comunidade](https://github.com/louislam/uptime-kuma/graphs/contributors).

Distribuição independente baseada no **Uptime Kuma 2.5.13**, com relatórios de desempenho, diagnóstico de rota e exportação de perda de pacotes ICMP. O objetivo é ajudar equipes de TI a investigar quedas e lentidão usando o histórico de cada monitor.

**Plataforma** Linux AMD64 · **Implantação** Docker Compose · **Acesso local** [http://localhost:3022](http://localhost:3022)

[Instalação](#instalação) · [Investigação de incidentes](#investigação-de-incidentes) · [Operação](#operação) · [Backup e restauração](#backup-e-restauração) · [Solução de problemas](#solução-de-problemas)

## O que esta versão acrescenta

| Recurso | Como usar |
| --- | --- |
| Relatórios de rede | Escolha um intervalo de até 31 dias, ajuste o limite de latência em ms e filtre por nome, tipo ou monitores afetados. Exporte a tabela em CSV. |
| Comparação de monitores | Ordene por quedas, tempo indisponível, falhas, medições lentas, latência máxima, média, P95 ou perda. Confira disponibilidade e cobertura. |
| Diagnóstico de rota | Inicie uma coleta ao vivo, acompanhe os saltos e exiba também os que ficaram sem resposta. Exporte o resultado em CSV. |
| Histórico de rota | Reproduza e pause as coletas disponíveis nas últimas 24 horas para comparar caminhos em momentos diferentes. |
| Resumo rápido de perda | Selecione um único monitor Ping e consulte as janelas de 24 horas, 7 dias e 30 dias. |
| Exportação de perda | Selecione até 200 monitores Ping e até 366 dias. Escolha amostras brutas, agregação por hora ou por dia. |

Os limites de consulta não garantem que existam dados por todo o período. O histórico depende das medições registradas e da retenção da instância.

## Instalação

As instruções abaixo dependem do **pacote completo**. Quando ele estiver disponível na [página de versões](https://github.com/thisis-rodrigo/Uptime-modificado/releases), baixe o ZIP anexado à versão e extraia-o antes de continuar. Não use o botão **Code → Download ZIP**: os arquivos deste repositório não incluem a imagem Docker personalizada. O pacote completo inclui a imagem Docker e a interface compilada, sem necessidade de compilação local.

| Arquivo ou pasta | Finalidade |
| --- | --- |
| `compose.yaml` | Define serviço, portas, volume e montagem da interface. |
| `uptime-kuma-image.tar.gz` | Imagem `uptime-kuma-custom:distribuicao` de aproximadamente 593 MiB. |
| `frontend/` | Interface completa, incluindo `index.html`, `assets/`, ícones e arquivos pré-comprimidos. |
| `install.sh` e `install.ps1` | Carregam a imagem e iniciam o Compose. |
| `SHA256SUMS` | Manifesto de integridade dos arquivos distribuídos. |

### Pré-requisitos

- Docker com suporte a contêineres Linux AMD64 e Compose v2 (`docker compose`).
- Linux com Bash e gzip ou Windows com PowerShell e Docker Desktop ativo em modo Linux.
- Espaço para o arquivo compactado, a imagem carregada e o crescimento dos dados.
- Porta TCP 3022 livre e permissão para acessar o Docker.

Abra o terminal na pasta que contém `compose.yaml`. Confirme o ambiente antes de iniciar.

```sh
docker version
docker compose version
docker compose config
```

> O mapeamento padrão `3022:3001` publica a porta nas interfaces do host. Para uso exclusivo no próprio computador, troque por `127.0.0.1:3022:3001` após verificar a integridade. Restrinja o acesso durante a criação do administrador.

### Linux

```bash
sha256sum -c SHA256SUMS && bash install.sh
```

### Windows

Execute no PowerShell. A verificação interrompe o processo se algum arquivo estiver ausente ou alterado.

```powershell
$ErrorActionPreference = 'Stop'
foreach ($linha in Get-Content -LiteralPath .\SHA256SUMS) {
    $hash, $arquivo = $linha -split '\s+', 2
    if ((Get-FileHash -LiteralPath $arquivo -Algorithm SHA256).Hash -ne $hash) {
        throw "Arquivo divergente $arquivo"
    }
}
.\install.ps1
```

### Instalação manual

Como alternativa aos scripts, execute os comandos abaixo em sequência. Prossiga apenas se o comando anterior terminar com sucesso.

```sh
docker load -i uptime-kuma-image.tar.gz
docker compose up -d
```

### Primeiro acesso

1. Confira o estado com `docker compose ps` e acompanhe a inicialização com `docker compose logs --tail 100 -f uptime-kuma`. Use Ctrl+C para sair dos logs.
2. Abra [http://localhost:3022](http://localhost:3022) no host ou `http://IP_DO_SERVIDOR:3022` em uma rede autorizada.
3. Em um volume vazio, crie o administrador. O pacote foi preparado para começar sem o banco do servidor original. Um volume existente mantém usuários, monitores e histórico.
4. Cadastre um monitor Ping para um destino autorizado que responda a ICMP. Aguarde algumas verificações e confira se existem medições antes de exportar.
5. Para validar a interface personalizada, abra os relatórios e procure **Exportar perda de pacotes**. Gere um CSV curto e compare os horários com o painel.

## Investigação de incidentes

Imagine que uma unidade relatou lentidão entre 9h e 10h.

1. Em Relatórios, selecione o intervalo e defina um limite compatível com a latência habitual daquela conexão. Ordene pelo P95. Esse valor indica o tempo que cerca de 95% das medições não ultrapassaram.
2. Compare a quantidade de quedas com o tempo total indisponível. Uma única interrupção longa pode ter impacto maior que várias falhas breves. Confira a cobertura antes de comparar os resultados.
3. No monitor afetado, consulte as rotas registradas perto do incidente. Compare com uma coleta em horário normal. Uma coleta iniciada agora descreve o caminho atual.
4. Em **Exportar perda de pacotes**, informe as datas no horário local. Use amostras brutas para investigar minutos específicos ou agregação por hora para identificar recorrência.
5. Compare os horários com outros destinos que usam o mesmo link. Guarde os CSVs com o período, fuso e limite de latência utilizados.

Um salto intermediário pode limitar respostas ICMP e continuar encaminhando tráfego. Se os saltos seguintes e o destino respondem normalmente, o silêncio isolado não identifica o responsável pela falha. Cruze os resultados com registros do equipamento e da aplicação.

## Operação

Execute os comandos na mesma pasta do Compose.

| Ação | Comando |
| --- | --- |
| Ver estado e portas | `docker compose ps -a` |
| Consultar logs recentes | `docker compose logs --tail 150 uptime-kuma` |
| Parar | `docker compose stop` |
| Retomar | `docker compose start` |
| Reiniciar | `docker compose restart uptime-kuma` |
| Aplicar alterações do Compose | `docker compose up -d` |
| Remover contêiner e rede preservando o volume nomeado | `docker compose down` |

O serviço `uptime-kuma` cria o contêiner `uptime-kuma-custom` com política `unless-stopped`. A aplicação escuta na porta interna 3001. Para usar outra porta externa, altere apenas o primeiro número em `3022:3001` e atualize a URL. Os instaladores continuam imprimindo a porta original.

O volume lógico `kuma_distribuicao_data` é montado em `/app/data`. O Compose normalmente acrescenta o nome do projeto ao nome físico do volume. Mudar a pasta ou o nome do projeto pode fazer a aplicação abrir com outro volume. Confira as montagens com o comando abaixo.

```sh
docker inspect uptime-kuma-custom --format '{{json .Mounts}}'
```

A pasta `./frontend` cobre `/app/dist` em modo somente leitura. Mantenha a pasta junto do Compose. A imagem e o frontend precisam ser compatíveis para que relatórios e diagnósticos funcionem.

## Backup e restauração

**Não execute `docker compose down -v` se quiser preservar os dados.** A imagem de distribuição não substitui o backup da instância.

Para uma cópia consistente, programe uma pausa no monitoramento. Os comandos abaixo usam Bash e a imagem auxiliar `alpine:3.20`. Baixe-a antes da parada. Em ambiente offline, disponibilize essa imagem previamente.

```bash
set -e
docker pull alpine:3.20
arquivo="kuma-$(date +%Y%m%d-%H%M%S).tar.gz"
docker compose stop uptime-kuma
trap 'docker compose start uptime-kuma' EXIT
docker run --rm --volumes-from uptime-kuma-custom:ro \
  -v "$PWD:/backup" alpine:3.20 tar -czf "/backup/$arquivo" -C /app/data .
docker compose start uptime-kuma
trap - EXIT
tar -tzf "$arquivo" >/dev/null
echo "$arquivo"
```

Guarde o arquivo em local protegido fora da pasta de distribuição. Ele pode conter credenciais e configurações privadas. Preserve também a versão correspondente da imagem, do frontend e do Compose.

### Restaurar em uma instalação nova

Use outro host com o pacote correspondente e volume vazio. Coloque o backup na pasta do Compose com o nome `restaurar.tar.gz`. Execute em Bash. A verificação impede misturar o backup com dados existentes.

```bash
set -e
tar -tzf restaurar.tar.gz >/dev/null
docker load -i uptime-kuma-image.tar.gz
docker compose create uptime-kuma
docker run --rm --volumes-from uptime-kuma-custom \
  -v "$PWD:/backup:ro" alpine:3.20 sh -ec '
    test -z "$(ls -A /app/data)" || { echo "Volume ocupado"; exit 1; }
    tar -xzf /backup/restaurar.tar.gz -C /app/data'
docker compose up -d
docker compose ps
```

Confira login, monitores, histórico e notificações. Ao testar uma cópia, evite disparar alertas duplicados.

### Atualizar ou voltar à versão anterior

1. Faça o backup e preserve o pacote anterior. Registre o volume em uso.
2. Verifique o novo pacote em uma pasta separada. Pare o serviço e substitua a imagem distribuída e a pasta `frontend/` como um conjunto. Revise as configurações locais antes de trocar o Compose.
3. Na pasta original, carregue a nova imagem com `docker load -i uptime-kuma-image.tar.gz` e execute `docker compose up -d --force-recreate`.
4. Valide os logs, o painel, a coleta e a exportação. Se precisar retornar após uma migração de banco, use a versão anterior com o backup correspondente em volume vazio.

## Solução de problemas

| Sintoma | Verificação |
| --- | --- |
| Porta ocupada | Confira `docker ps` e ajuste a porta externa no Compose. |
| Nome de contêiner em uso | Verifique `docker ps -a`. Identifique a instalação existente e seu volume antes de alterar qualquer coisa. |
| Compose tenta baixar a imagem personalizada | Confira `docker image inspect uptime-kuma-custom:distribuicao` e repita o carregamento local se necessário. |
| Página vazia ou recursos ausentes | Verifique `frontend/index.html`, a pasta de assets e as montagens. Depois recarregue a página sem cache. |
| Tela de cadastro inesperada | Confira o projeto Compose e o volume montado antes de cadastrar outro administrador. |
| CSV vazio ou indisponível | Verifique o tipo Ping, o intervalo, a retenção e a existência de amostras ICMP. Reduza o período se a consulta expirar. |
| Diagnóstico sem resposta | Confira se o destino responde a partir da rede do contêiner e consulte os logs. Compare com a disponibilidade do serviço monitorado. |
| SHA-256 divergente | Confira se houve edição local ou conversão de finais de linha. Recupere o arquivo original antes de instalar. |

## Distribuição e privacidade

- Distribua a imagem grande como arquivo de release junto com os demais componentes do pacote. Preserve os caminhos relativos do manifesto.
- Não inclua volumes, backups operacionais, credenciais nem relatórios com endereços internos em uma publicação pública.
- Para acesso remoto, prefira uma rede privada ou um proxy reverso com HTTPS e suporte a WebSocket.
- Esta entrega contém artefatos compilados. Para desenvolver ou reproduzir a compilação das personalizações, são necessários os fontes modificados e as instruções de build correspondentes.

## Créditos e licença

Meu agradecimento a **[Louis Lam](https://github.com/louislam)**, criador do [Uptime Kuma](https://github.com/louislam/uptime-kuma), e a todos que contribuem com o projeto. A base aberta que vocês construíram permitiu adaptar o monitoramento às necessidades de quem investiga falhas de rede no dia a dia.

Esta distribuição é independente. Consulte as [versões oficiais](https://github.com/louislam/uptime-kuma/releases) e a [licença MIT do projeto original](https://github.com/louislam/uptime-kuma/blob/master/LICENSE). Ao redistribuir, preserve o aviso de direitos autorais e o texto da licença original. O pacote não declara uma licença separada para as modificações.
