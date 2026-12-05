# ORBI — Guia de identidade visual

## 1. Ideia central

**ORBI** é um explorador de arquivos que transforma o armazenamento do dispositivo em um espaço simples de explorar e organizar. A identidade combina a ideia de órbita — tudo conectado em um só lugar — com uma linguagem de produto Android moderna.

**Assinatura:** “Seus arquivos, em órbita.”  
**Descriptor:** “File Explorer”  
**Personalidade:** simples, organizado, confiável e tecnológico.

## 2. Símbolo e logotipo

O símbolo combina três elementos:

- **Anel violeta:** representa o núcleo e a organização.
- **Órbita ciano:** representa navegação e conexão entre arquivos.
- **Núcleo claro e satélite:** dão ao símbolo um ponto focal e uma silhueta fácil de reconhecer.

### Arquivos principais

- `logos/orbi-mark.svg`: símbolo isolado.
- `logos/orbi-wordmark-dark.svg`: logotipo horizontal para fundos escuros.
- `logos/orbi-wordmark-light.svg`: logotipo horizontal para fundos claros.
- `logos/orbi-stacked-dark.svg`: composição vertical para capas e materiais institucionais.
- `icons/orbi-app-icon.svg`: ícone completo com fundo.

### Área de proteção

Mantenha ao redor do símbolo uma margem mínima equivalente a 20% da largura do próprio símbolo. Não comprima, estique, incline ou altere as proporções dos elementos. Não troque as cores do anel e da órbita sem criar uma variação oficial.

Para ícones adaptativos Android, mantenha os elementos essenciais dentro dos 66% centrais da área para reduzir o risco de cortes por máscaras diferentes. O arquivo de primeiro plano não inclui o fundo.

## 3. Cores

| Nome | Hex | Uso |
|---|---|---|
| Space Navy | `#111522` | Fundo principal do tema escuro |
| Orbit Violet | `#8B7CFF` | Cor primária da marca e ações principais |
| Cosmic Cyan | `#55D6E8` | Destaques, indicadores e detalhes |
| Lunar White | `#F4F5FA` | Fundo claro e texto de alto contraste no escuro |
| Dark Surface | `#191E2D` | Cards e superfícies escuras |
| Surface Variant | `#242D42` | Superfícies elevadas no tema escuro |
| Text Secondary | `#AAB2C7` | Texto secundário no tema escuro |

Cores semânticas: sucesso `#66D6A5`, atenção `#F6C86A` e erro `#FF7185`.

Use violeta para ação primária e ciano com moderação. Evite usar as duas cores saturadas em grandes áreas simultaneamente.

## 4. Tipografia

- **Manrope ExtraBold:** nome ORBI e títulos de destaque.
- **Manrope SemiBold:** títulos de seção e navegação.
- **Roboto:** corpo de texto e componentes Android.
- **JetBrains Mono:** caminhos, tamanhos, hashes e metadados técnicos.

Não inclua arquivos de fontes neste pacote. Use fontes licenciadas/disponíveis no projeto e mantenha uma família sans-serif como fallback.

## 5. Interface do produto

### Direção

- Material 3 como base de componentes.
- Dark mode como expressão principal da marca; light mode igualmente completo.
- Cantos arredondados consistentes: 10 dp (pequeno), 16 dp (médio), 24 dp (grande).
- Ícones lineares, simples e com espessura consistente.
- Animações curtas e discretas; priorize resposta rápida e acessibilidade.

### Navegação sugerida

- **Recentes:** acesso rápido aos últimos arquivos.
- **Arquivos:** navegação por pastas e categorias.
- **Armazenamento:** visão de uso, espaço livre e análise.

### Princípios

1. Conteúdo antes de decoração: arquivos e pastas devem ser o foco.
2. Hierarquia clara: nome, localização e metadados não devem competir.
3. Ações previsíveis: copiar, mover, compartilhar, renomear e excluir precisam de estados claros.
4. Acessibilidade: contraste adequado, alvos de toque confortáveis e suporte a tamanho de fonte do sistema.
5. Confiança: ações destrutivas devem ser explícitas e reversíveis quando possível.

## 6. Acessibilidade e contraste

As cores de marca são acentos, não substitutos automáticos para cores de texto acessível. Sempre teste contraste de texto e estados interativos nos dois temas. Em particular, não use ciano claro como texto pequeno sobre fundo branco.

## 7. Tom de voz

Direto, útil e tranquilo. Prefira rótulos claros como “Mover”, “Renomear”, “Armazenamento” e “Arquivos recentes”. Evite frases exageradamente futuristas dentro da interface.

## 8. Checklist antes de publicar

- [ ] Confirmar disponibilidade do nome ORBI e de marcas similares.
- [ ] Verificar package name, domínio e identificadores nas lojas.
- [ ] Testar ícone adaptativo com máscaras circular, squircle e quadrada.
- [ ] Validar contraste e escalabilidade de texto nos temas claro e escuro.
- [ ] Criar screenshots reais do produto; não usar o brand board como captura de tela de funcionalidades.
