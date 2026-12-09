# ⚗️ Quimagic

> 🧪 *Onde a magia da alquimia encontra o poder da química!*

**Quimagic** é um protótipo 2D de aventura educativa feito na **Godot 4.7**. Acompanhe **Hidra**, monitora de Química, em uma jornada pelo Reino de Quimagic para ajudar o mago **Mendeleev** a completar a Tabela Periódica.

---

## 📜 A História

A aventura começa na aula da **professora Miriam**, com uma conversa sobre a molécula da água e atividades sobre vidrarias, equipamentos e segurança no laboratório. Um acidente durante um experimento com dicromato de amônio transporta Hidra e Miriam para o Reino de Quimagic.

Hidra desperta na oficina de Mendeleev e reencontra Miriam, agora transformada em fada. Juntas, elas realizam dois experimentos guiados na bancada e revelam **hidrogênio (H)**, **sódio (Na)** e **zinco (Zn)** na Tabela Periódica do mago. Depois de receber o mapa do reino, Hidra parte em busca dos elementos que faltam.

---

## 🎮 Jogabilidade

No menu principal, selecione **Jogar** para acompanhar a história desde a sala de aula ou **Continuar** para ir direto ao mapa.

1. **Experimentos guiados**. No reencontro com Miriam, interaja com o zinco e o sódio na bancada. Conclua os dois experimentos para ver as cartas de descoberta do **gás hidrogênio (H₂)** e do **hidróxido de sódio (NaOH)** e avançar na história.
2. **Exploração e coleta**. Controle Hidra em oito direções em um mapa procedural. Passe sobre os coletáveis de hidrogênio, oxigênio, sódio, cloro e carbono para adicioná-los ao inventário.
3. **Síntese na Bancada de Mendeleev**. Na bancada em primeira pessoa, clique nos reservatórios ou arraste amostras até o caldeirão. Ajuste o forno e clique em **Sintetizar**. Cada síntese bem-sucedida abre uma carta e adiciona o composto ao inventário. O **Grimório** reúne as receitas e o guia de temperatura, e o **Kit Teste** fornece amostras para experimentar.
4. **Passagem para a caverna**. Use uma unidade de água do inventário para dissolver a barreira de sal. Entrar na caverna encerra a demonstração.

---

## ⚛️ Receitas da bancada no mapa

As proporções e os níveis de calor abaixo são regras do jogo.

| Composto | Amostras no caldeirão | Calor mínimo |
| :--- | :--- | :--- |
| Água (H₂O) | 2 H + 1 O | Fogo baixo |
| Cloreto de sódio (NaCl) | 1 Na + 1 Cl | Temperatura ambiente |
| Dióxido de carbono (CO₂) | 1 C + 2 O | Fogo médio |

Com apenas água no caldeirão, é possível observar a solidificação com gelo, o estado líquido em temperatura ambiente ou fogo baixo e a vaporização com fogo médio ou alto. Na simulação, misturar sódio e água em fogo médio ou alto provoca uma explosão e zera o inventário.

---

## 🕹️ Controles

| Ação | Tecla ou entrada |
| :--- | :--- |
| Movimentar Hidra no mapa | `W` `A` `S` `D` ou setas direcionais |
| Dissolver a barreira de sal quando estiver perto dela | `E`, com água no inventário |
| Abrir ou fechar a bancada no mapa | `B` ou o botão na tela |
| Adicionar reagentes e ajustar o forno | Mouse, com clique ou arraste |
| Avançar nos diálogos da introdução | Botão **Próximo** ou reprodução automática nas cenas que oferecem essa opção |

---

## 🛠️ Tecnologias e Estrutura

* **Engine:** Godot 4.7 (`GL Compatibility`)
* **Linguagem:** GDScript

```text
quimagic-prototype/
├── assets/          # Sprites, tilesets, fontes e elementos visuais
├── docs/            # GDD, decisões de design e especificações
├── scenes/          # Cenas (.tscn) de UI, intro, mundo, player, props e bancada
│   ├── bench/       # Bancada alquímica em primeira pessoa
│   ├── intro/       # Cenas da introdução, da sala de aula à entrega do mapa
│   ├── player/      # Personagem jogável (Hidra)
│   ├── props/       # Cristais de sal, árvores, cavernas e objetos do mapa
│   ├── ui/          # Menu principal e telas de encerramento
│   └── world/       # Mundo, gerador procedural de mapa e coletáveis
├── scripts/         # Lógica em GDScript (química, estado do jogo, mundo e UI)
└── project.godot    # Configurações principais do projeto
```

O projeto usa o autoload `GameState` para gerenciar o inventário e as descobertas da bancada no mapa.

---

## ▶️ Como Executar

1. Baixe ou clone este repositório.
2. Abra a **Godot 4.7**.
3. Clique em **Importar** e selecione o arquivo `project.godot` na raiz do projeto.
4. Pressione **F5** (ou clique no botão **Play**) para iniciar a partir da cena principal (`scenes/ui/main_menu.tscn`).

---

## 📄 Direitos Autorais e Uso

Copyright © 2026 **Equipe Commit** (Bruna, Caio, Danillo, Hiago, Mariane, Mayrom e Ravel). Todos os direitos reservados.

Este projeto é disponibilizado publicamente apenas para fins de **avaliação acadêmica e portfólio dos integrantes da equipe**. Não é permitida a cópia, modificação, distribuição ou uso comercial deste código e de seus recursos sem autorização prévia por escrito. Para mais detalhes, consulte o arquivo [LICENSE](./LICENSE).