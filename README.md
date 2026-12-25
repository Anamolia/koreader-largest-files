# Maiores arquivos: plugin para o KOReader

Lista os **100 maiores arquivos** do aparelho, do maior para o menor, com o tamanho de cada um. Serve para descobrir o que está ocupando o espaço.

O plugin **só mostra**: não apaga nem altera nada.

## ✅ Aparelhos testados

| Aparelho | Firmware | KOReader | Resultado |
|---|---|---|---|
| **Kindle Colorsoft** | 5.20.1 | v2026.07.2 | ✅ Lista aberta no aparelho; tamanhos iguais aos do `find`; cerca de 4 s para uns 15.800 arquivos |

*Teste feito em dezembro de 2026.* Deve funcionar em outros aparelhos com KOReader, mas isso não foi testado.

## Como usar

Abra **Ferramentas → Maiores arquivos**.

- **Durante a busca:** toque na tela para cancelar.
- **Na lista:** o título mostra a soma dos arquivos listados. Toque em um arquivo para ver o caminho completo e o tamanho.
- **O que entra na busca:** todo o armazenamento do usuário (`/mnt/us` no Kindle), incluindo pastas ocultas e as do próprio KOReader. Antes de apagar algo por outro meio, veja o caminho: a lista também mostra arquivos de que o aparelho precisa.

Para mudar a quantidade, edite `QUANTIDADE` no começo de `main.lua`. Os textos do plugin estão só em português.

## Instalação

1. Baixe este repositório (**Code → Download ZIP**).
2. Copie a pasta `maioresarquivos.koplugin` para `koreader/plugins/` no aparelho. No Kindle, o caminho é `/mnt/us/koreader/plugins/`.
3. Reinicie o KOReader.

Para desinstalar, apague a pasta `maioresarquivos.koplugin` e reinicie o KOReader.

## English

KOReader plugin that lists the **100 largest files** on the device, biggest first. Open **Tools → Maiores arquivos**; tap a file to see its full path and size, or tap during the scan to cancel. It is read-only: it never deletes or changes anything. The scan covers the whole user storage (`/mnt/us` on Kindle), hidden folders included. The interface is in Portuguese only. To install, copy `maioresarquivos.koplugin` to `koreader/plugins/` and restart KOReader. Tested on a Kindle Colorsoft (FW 5.20.1, KOReader v2026.07.2).

## Licença

[AGPL-3.0](LICENSE), a mesma do KOReader.
