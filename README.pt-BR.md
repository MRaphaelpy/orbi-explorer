<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/brand/logos/orbi-wordmark-dark.svg">
  <img src="docs/brand/logos/orbi-wordmark-light.svg" width="360" alt="ORBI">
</picture>

### File Explorer · *Seus arquivos, em órbita.*

Um gerenciador de arquivos rápido e privado para Android. **Sem anúncios, sem rastreamento, sem internet.**

[![CI](https://github.com/MRaphaelpy/orbi-explorer/actions/workflows/ci.yml/badge.svg)](https://github.com/MRaphaelpy/orbi-explorer/actions/workflows/ci.yml)
[![Licença: GPL-3.0](https://img.shields.io/badge/licen%C3%A7a-GPL--3.0-8B7CFF)](LICENSE)
![Flutter 3.47](https://img.shields.io/badge/Flutter-3.47-55D6E8?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-111522?logo=android&logoColor=55D6E8)
![Sem permissão de internet](https://img.shields.io/badge/internet-nenhuma-242D42)

[English](README.md) · **Português**

</div>

---

O ORBI traz de volta a experiência do ES File Explorer clássico, sem as partes que o estragaram.
A versão de release **não tem a permissão `INTERNET`**: ela é removida mesmo que algum plugin
tente adicioná-la (`android/app/src/release/AndroidManifest.xml`). Seus arquivos, buscas
e preferências nunca saem do aparelho.

## Capturas de tela

<div align="center">
<h3>Tema ORBI (padrão)</h3>
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/home.png" width="200" alt="Tela inicial"><br><sub>Início</sub></td>
    <td align="center"><img src="docs/screenshots/drawer.png" width="200" alt="Menu lateral"><br><sub>Menu lateral</sub></td>
    <td align="center"><img src="docs/screenshots/browser.png" width="200" alt="Pasta com miniaturas"><br><sub>Pastas</sub></td>
    <td align="center"><img src="docs/screenshots/search.png" width="200" alt="Resultados da busca"><br><sub>Busca</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/viewer.png" width="200" alt="Visualizador de imagens"><br><sub>Visualizador</sub></td>
    <td align="center"><img src="docs/screenshots/analyzer.png" width="200" alt="Analisador de armazenamento"><br><sub>Analisador</sub></td>
    <td align="center"><img src="docs/screenshots/settings.png" width="200" alt="Configurações"><br><sub>Configurações</sub></td>
    <td align="center"><img src="docs/screenshots/themes.png" width="200" alt="Escolha de tema"><br><sub>Temas</sub></td>
  </tr>
</table>
</div>

<div align="center">
<h3>Tema Material Expressive</h3>
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/home-expressive.png" width="200" alt="Tela inicial, tema Material Expressive"><br><sub>Início</sub></td>
    <td align="center"><img src="docs/screenshots/drawer-expressive.png" width="200" alt="Menu lateral, tema Material Expressive"><br><sub>Menu lateral</sub></td>
    <td align="center"><img src="docs/screenshots/settings-expressive.png" width="200" alt="Configurações, tema Material Expressive"><br><sub>Configurações</sub></td>
    <td align="center"><img src="docs/screenshots/themes-expressive.png" width="200" alt="Escolha de tema com cores de destaque"><br><sub>Temas e cores de destaque</sub></td>
  </tr>
</table>
</div>

## Funcionalidades

| | |
|---|---|
| 📁 **Navegação** | Armazenamento interno, cartão SD, Downloads e raiz (`/`). Várias janelas ao mesmo tempo, barra de caminho, lista ou grade, miniaturas, arquivos ocultos, ordenação por nome, tamanho, data ou tipo, e pastas favoritas. |
| ✂️ **Operações** | Copiar, recortar, colar, renomear e excluir, com tratamento de conflitos (substituir, pular, renomear, aplicar a todos). Lixeira própria, compactação em ZIP, extração, compartilhar, abrir com, copiar caminho e propriedades. |
| 🗂️ **Biblioteca** | Imagens, músicas, vídeos, documentos, APKs, compactados e recentes (últimos 7 dias). Usa o MediaStore do Android com cache: abre na hora e atualiza em segundo plano. |
| 🔍 **Busca** | Mesmo formato do ES: várias palavras, `"trecho exato"`, resultados ordenados por quantas palavras combinam. Filtros de tamanho, data, ocultos e subpastas. Busca rápida ou profunda (varredura completa), e histórico. |
| 🖼️ **Visualizadores** | Imagens (passando pelas da pasta), player de áudio e vídeo com fila, editor de texto e visualizador de ZIP/JAR. O resto abre em outro app. |
| 📦 **Gerenciador de apps** | Listar, abrir, fazer backup do APK (em `Orbi/Backups`), compartilhar o APK, abrir os detalhes do sistema e desinstalar apps do usuário. |
| 📊 **Analisador** | Espaço usado por pasta e por categoria, e os 50 maiores arquivos. |
| 🎨 **Temas** | **Clássico ES** (o visual do ES antigo) e **Material Expressive** (formas e progresso ondulado do Material 3 Expressive), cada um com tela inicial e menu lateral próprios. Modo claro, escuro ou do sistema, e cor de destaque à escolha. |
| 🌍 **Idiomas** | Português (Brasil), inglês e espanhol, ou o idioma do sistema. |

## Privacidade

- Sem as permissões `INTERNET` e `ACCESS_NETWORK_STATE` na versão de release.
- Sem anúncios, sem estatísticas, sem contas.
- Tudo o que o ORBI guarda (favoritos, histórico de busca, cache das categorias, configurações) fica no aparelho.

<details>
<summary><b>Permissões que o ORBI pede, e por quê</b></summary>

| Permissão | Para quê |
|---|---|
| `MANAGE_EXTERNAL_STORAGE` | Acesso a todos os arquivos (Android 11+) |
| `READ_EXTERNAL_STORAGE` / `WRITE_EXTERNAL_STORAGE` | Acesso a arquivos nos Androids antigos |
| `QUERY_ALL_PACKAGES` | Listar os apps instalados no gerenciador de apps |
| `REQUEST_DELETE_PACKAGES` | Desinstalar apps |
| `REQUEST_INSTALL_PACKAGES` | Enviar um APK ao instalador do Android quando você o abre |
| `READ_MEDIA_IMAGES` / `VIDEO` / `AUDIO` | Adicionadas pelo plugin `open_filex` |

Ao abrir pela primeira vez, o ORBI pede acesso a todos os arquivos e não mostra mais nada
até ele ser concedido.

</details>

## Compilar

Você precisa do Flutter **3.47.8** (fixado em `.fvmrc`; o `material_3_expressive` exige 3.47 ou mais)
e do Android SDK.

```sh
flutter pub get        # também gera as traduções
flutter run            # roda em modo debug no aparelho conectado
flutter build apk      # gera o APK de release, sem acesso à rede
```

Com FVM, use `fvm flutter ...` no lugar de `flutter ...`.

<details>
<summary><b>Problemas com caminhos acentuados</b></summary>

Algumas ferramentas falham quando o caminho do projeto tem acentos (como "Área de trabalho"):

- Se `flutter analyze` falhar com `FormatException`, rode-o a partir de uma cópia do
  projeto num caminho só com ASCII.
- `fvm use` grava a configuração na pasta pessoal. Para trocar de versão, edite o
  `.fvmrc` e o atalho `.fvm/flutter_sdk` à mão.

</details>

## Identidade visual

Logos, ícone do app, cores (Orbit Violet `#8B7CFF`, Cosmic Cyan `#55D6E8`, Space Navy `#111522`)
e o guia da marca estão em [`docs/brand/`](docs/brand/).

## Estrutura

```
lib/
  domain/     Entidades e interfaces (portas), sem Flutter
  data/       Implementações: Android (MethodChannel), dart:io e plugins
  features/   Uma pasta por funcionalidade: navegação, busca, ações, temas…
  app/        Composição (composition_root.dart), shell e tela de permissão
  l10n/       Traduções (.arb)
android/app/src/main/kotlin/…/MainActivity.kt   MediaStore, volumes e apps
```

A arquitetura, como estender o app (novos sistemas de arquivos, visualizadores, ações,
temas) e as convenções do código estão em [ARCHITECTURE.md](ARCHITECTURE.md).

## Contribuindo

Contribuições são bem-vindas. Algumas regras mantêm o código consistente:

- Importe o Material de `package:material_ui/material_ui.dart`, nunca de
  `package:flutter/material.dart`.
- Nas telas, use os componentes `App*` de `features/theming/components/`, para que
  a troca de tema troque também os componentes.
- Nenhum texto visível direto no código: adicione a chave nos três arquivos
  `lib/l10n/app_*.arb` e use `context.l10n.chave`.

## Licença

Copyright © 2026 mraphaelpy.

O ORBI é software livre, distribuído sob a [GNU General Public License v3.0](LICENSE).
Você pode usar, estudar, modificar e compartilhar; versões modificadas que você distribuir
também precisam sair sob a GPL-3.0, com o código-fonte.

<div align="center"><sub>Feito por <b>mraphaelpy</b> · Inspirado no ES File Explorer clássico, sem vínculo com ele.</sub></div>
