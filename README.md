# Maiores arquivos: plugin para o KOReader

Lista os **100 maiores arquivos** do aparelho, do maior para o menor, com o tamanho de cada um. Tocando em um arquivo, dá para abrir, copiar, mover, renomear ou apagar. Serve para descobrir o que está ocupando o espaço e liberar o que não precisa.

## ✅ Aparelhos testados

| Aparelho | Firmware | KOReader | Resultado |
|---|---|---|---|
| **Kindle Colorsoft** | 5.20.1 | v2026.07.2 | ✅ Lista aberta no aparelho; tamanhos iguais aos do `find`; cerca de 4 s para uns 15.800 arquivos; menu de ações funcionando |

*Teste feito em dezembro de 2026.* Deve funcionar em outros aparelhos com KOReader, mas isso não foi testado.

## Como usar

Abra **Ferramentas → Maiores arquivos**.

- **Durante a busca:** toque na tela para cancelar.
- **Na lista:** o título mostra a soma dos arquivos listados. Toque em um arquivo para ver o caminho completo e as ações.
- **O que entra na busca:** todo o armazenamento do usuário (`/mnt/us` no Kindle), incluindo pastas ocultas e as do próprio KOReader.

### Ações

| Opção | O que faz |
|---|---|
| **Abrir** | Abre o arquivo, se o KOReader souber ler o formato |
| **Mostrar pasta** | Vai para a pasta do arquivo |
| **Copiar para… / Mover para…** | Navegue e **segure** a pasta de destino |
| **Renomear** | Troca o nome do arquivo |
| **Apagar** | Pede confirmação e apaga **de vez** (não há lixeira) |

As operações são as do próprio KOReader: ao mover ou renomear um livro, o progresso de leitura, o histórico e as coleções acompanham.

- **Livro aberto:** não pode ser movido, renomeado nem apagado.
- **Arquivos do KOReader ou do sistema:** aparecem com um aviso, mas não são bloqueados. A lista mostra arquivos de que o aparelho precisa; na dúvida, não apague.
- **Nome repetido no destino:** pergunta antes de substituir.
- **Cópia sem espaço livre suficiente:** não começa.
- **Destino:** só pastas dentro do armazenamento do usuário.

Para mudar a quantidade, edite `QUANTIDADE` no começo de `main.lua`. Os textos do plugin estão só em português.

## Instalação

1. Baixe este repositório (**Code → Download ZIP**).
2. Copie a pasta `maioresarquivos.koplugin` para `koreader/plugins/` no aparelho. No Kindle, o caminho é `/mnt/us/koreader/plugins/`.
3. Reinicie o KOReader.

Para desinstalar, apague a pasta `maioresarquivos.koplugin` e reinicie o KOReader.

## English

KOReader plugin that lists the **100 largest files** on the device, biggest first. Open **Tools → Maiores arquivos**; tap during the scan to cancel. Tap a file to open it, show its folder, copy, move, rename or delete it (deletion asks first and is permanent). File operations are KOReader's own, so reading progress, history and collections follow moved books. The open book cannot be moved, renamed or deleted, and KOReader/system files show a warning. The scan covers the whole user storage (`/mnt/us` on Kindle), hidden folders included. The interface is in Portuguese only. To install, copy `maioresarquivos.koplugin` to `koreader/plugins/` and restart KOReader. Tested on a Kindle Colorsoft (FW 5.20.1, KOReader v2026.07.2).

## Licença

[AGPL-3.0](LICENSE), a mesma do KOReader.
