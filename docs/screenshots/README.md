# Capturas de tela

Imagens usadas nos READMEs. Foram tiradas no tema ORBI, em modo escuro, com a barra de status
e a de navegação recortadas e arquivos de exemplo no lugar de arquivos pessoais.

| Arquivo | Tela |
|---|---|
| `home.png` | Tela inicial |
| `drawer.png` | Menu lateral |
| `browser.png` | Pasta com miniaturas |
| `search.png` | Busca com resultados |
| `viewer.png` | Visualizador de imagens |
| `analyzer.png` | Analisador de armazenamento |
| `settings.png` | Configurações |
| `themes.png` | Escolha de tema |

Para tirar um print novo com o celular conectado e recortar as barras do sistema:

```sh
adb exec-out screencap -p > raw.png
adb shell dumpsys window | grep -E 'type=(statusBars|navigationBars).*frame'
magick raw.png -crop LARGURAxALTURA+0+TOPO +repage docs/screenshots/nome.png
```
