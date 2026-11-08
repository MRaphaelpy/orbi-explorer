# Arquitetura

Gerenciador de arquivos inspirado no ES File Explorer, sem rastreamento: a versão
de release não tem a permissão `INTERNET` (`android/app/src/release/AndroidManifest.xml`).

## Camadas

```
lib/
  domain/          Regras puras, sem Flutter.
    entities/      FileEntry, StorageVolume, TrashItem, FileCategory…
    ports/         Interfaces: FileSystemProvider, MediaIndex, MediaScanner,
                   AppCatalog, TrashRepository, FileLauncher, KeyValueStore…
  data/            Implementações das portas.
    android/       MethodChannel → MainActivity.kt (MediaStore, volumes, apps)
    local/         dart:io (LocalFileSystem, CompositeFileSystem, lixeira)
    system/        Plugins (open_filex, share_plus, shared_preferences)
  features/        Um diretório por funcionalidade (estado + telas).
  app/             Composição: composition_root.dart, shell, tema.
```

Dependências apontam para dentro: `features` → `domain`; `data` → `domain`.
Só `app/composition_root.dart` conhece as classes concretas de `data/`.

## Onde estender

| Quero adicionar…                    | Faça                                                                   |
|-------------------------------------|------------------------------------------------------------------------|
| Sistema de arquivos (FTP, SMB…)     | Implemente `FileSystemProvider` e inclua no `CompositeFileSystem`      |
| Visualizador de arquivo             | Implemente `FileOpener` e inclua no `OpenerRegistry`                   |
| Ação na barra de seleção            | Estenda `FileAction` e inclua no `ActionRegistry`                      |
| Fonte de busca                      | Implemente `SearchSource`; use-a num `SearchPlanner`                   |
| Novo tipo de tela/local             | Novo `LocationKind` + entrada em `app/location_views.dart`             |
| Tema visual                         | Implemente `AppTheme` (com seu `ComponentKit`) e inclua no `ThemeRegistry` |
| Layout próprio de um tema           | Implemente `AppLayout` (menu lateral e tela inicial) e passe ao tema      |

Os registros ficam todos em `app/composition_root.dart`. A ordem das listas define
a prioridade (visualizadores) e a ordem na tela (ações).

## Temas e componentes

- Os imports do Material são `package:material_ui/material_ui.dart`, **nunca**
  `package:flutter/material.dart`. Misturar os dois causa conflito de `ThemeData`
  com o pacote `material_3_expressive`.
- Nas telas, use os componentes de `features/theming/components/app_components.dart`
  (`AppButton`, `AppFab`, `AppSwitch`, `AppSwitchTile`, `AppProgressBar`,
  `AppLoading`, `AppFilterChip`) em vez de `FilledButton`, `Switch`, `ChoiceChip`
  etc. Cada tema fornece um `ComponentKit` que decide como desenhá-los:
  `MaterialKit` (Clássico ES) ou `ExpressiveKit` (widgets `M3E*` do pacote
  `material_3_expressive`). Assim a troca de tema em Configurações troca também
  os componentes.
- Não defina `textStyle` nos temas de componentes do `ThemeData`. A ênfase vai no
  `textTheme`; senão a animação de troca entre temas falha (`inherit` diferente).

- Cada tema também tem um `AppLayout`: o Clássico ES usa `ClassicDrawer` e
  `ClassicHomeView`; o Material Expressive usa `ExpressiveDrawer`
  (`M3ENavigationDrawer`) e `ExpressiveHomeView` (formas e progresso ondulado
  do pacote). Os itens do menu ficam em `features/navigation/nav_destinations.dart`,
  compartilhados pelos dois menus.
- O código não tem comentários. Exceções ignoradas de propósito usam `catch (_) {}`.

## Traduções

- Os textos ficam em `lib/l10n/app_<idioma>.arb`: `app_pt.arb` é o modelo
  (português do Brasil), e há também `app_en.arb` e `app_es.arb`. O código
  `app_localizations*.dart` é gerado no `flutter pub get` e não vai para o git.
- Nas telas, use `context.l10n.chave` (de `lib/l10n/l10n.dart`). Nunca escreva
  texto visível direto no código.
- Domínio e serviços não produzem texto: devolvem tipos (`TaskKind`,
  `NameProblem`, `IntoItselfError`, `ItemError`…), e a interface traduz com
  `l10n.task(...)`, `l10n.nameProblem(...)` e `l10n.error(...)`.
- **Novo texto:** adicione a chave nos três `.arb`. Plurais seguem o formato ICU:
  `{count, plural, =1{1 item} other{{count} itens}}`.
- **Novo idioma:** crie `lib/l10n/app_<código>.arb` com todas as chaves, inclua o
  idioma em `supportedLanguages` (`lib/l10n/l10n.dart`) e, para os nomes de
  armazenamento dos Androids antigos, crie `android/app/src/main/res/values-<código>/strings.xml`.
- Datas e tamanhos (`core/format.dart`) seguem o idioma escolhido
  (`Intl.defaultLocale`, definido em `app/app.dart`).

## Busca (port do ES)

- `SearchQuery`: mesmo formato de padrão do ES (`searchPath=…&&keyword=…&&category=…`).
  Palavras separadas por espaço, `"trecho exato"` entre aspas, basta uma palavra
  combinar (OU), e a pontuação é quantas palavras o nome contém.
- `EsStylePlanner`: na busca normal, varre só o primeiro nível e consulta o
  MediaStore. Na busca profunda, faz a varredura completa (`FileWalkSource`, BFS num isolate,
  resultados em lotes).
- Categorias da biblioteca: cache em disco que aparece na hora e é atualizado em
  segundo plano (`CategoryRepository`, igual ao `SearchBasedFileSystem` do ES).

## Desenvolvimento

- Flutter **3.47.8** (fixado em `.fvmrc`). O pacote `material_3_expressive`
  exige Flutter ≥ 3.47.
- O FVM também se perde com caminhos acentuados: dentro de "Área de trabalho",
  `fvm use` grava a configuração na pasta pessoal. Para trocar de versão, edite o
  `.fvmrc` e o atalho `.fvm/flutter_sdk` à mão.

O analisador do Dart falha em caminhos com acentos (ex.: "Área de trabalho").
Se `flutter analyze` quebrar com `FormatException`, rode-o a partir de uma cópia
do projeto em um caminho só com ASCII.
