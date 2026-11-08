# Task 46 — revisão dos retratos

19 imagens geradas,19 candidatas selecionadas,0 descartadas. Uma chamada por lutador, pelo OpenAI image_gen integrado, sem API key, em09/11/2026. Aprovação do autor pendente.

Abra [a página de revisão](contact_sheet.html): cada busto aparece em192×192 e64×64 por CSS, com acesso ao original e ao corpo de referência. Os PNGs continuam no tamanho original de1254×1254, sem redução, limpeza ou quantização.

## Entregáveis

16 selecionáveis: guardian, shadow, bastion, wasp, mirror, lance, ember, forge, heron, reaper, echo, corsair, lynx, sovereign, elder e foretold. Adicionais: awakened_shadow, holster e foretold_eclipse. Para cada id, `<id>_01.png` preserva a tentativa e `<id>.png` é a cópia canônica byte a byte.

Prompts completos, referências e seleção em [prompts.md](prompts.md). Origem e termos de output em ASSETS.md. Seções Retrato preenchidas nos18 briefs; a variante Eclipse está no brief do Predestinado. PNGs fontes permanecem locais, conforme .gitignore.

## Conferência técnica

- 19 pares decodificados sem erro; dimensões1254×1254 em todos; igualdade byte a byte e SHA256 registrados em [validation.json](validation.json).
- 19 margens superiores livres; distância máxima observada do magenta na borda superior:27,18 em RGB, dentro da tolerância72 documentada. O fundo do gerador tem pequenas variações, apesar do pedido#FF00FF exato; nenhuma correção aplicada. A conversão deve remover o matte pela tolerância e preservar o rim rosa das duas Sombras.
- Inspeção individual: cabeça e rosto inteiros, busto em três quartos, sem texto, logo, emblema, insígnia ou símbolo identificados. Rim solicitado na cor padrão da lâmina. Inspeção da página no Chrome: principais traços reconhecíveis na exibição de64×64; não equivale à validação do arquivo final quantizado.
- Predestinado Eclipse mantém rosto, cabelo e túnica base areia; vinho#8a2a36 e rim#ff2b45 vêm dos dados da variante, com olhos âmbar de centro vermelho. Usa referências próprias da base, pois não há art/reference/foretold_eclipse/. Nenhum traje excluído foi descrito no prompt ou gerado.

## Continuidade

Fontes prontas para revisão do autor. A task46 permanece sem DONE_: aprovação humana e comparação com todos os lutadores integrados ainda pendentes. A integração de todo o elenco ainda consta como pendente nos briefs; os retratos foram preparados como candidatos a partir das fontes desenhadas, sem declarar as tasks35–45 concluídas.

Próximo: concluir/conferir integração correspondente, aprovar estes candidatos e converter para64×64 no processo responsável; depois usar na task50. Não houve alteração de rig, personagens, UI, simulação ou pipeline. Sem teste de jogo/editor nesta task de fontes, pois as imagens não foram integradas e esses módulos estão fora do escopo.
