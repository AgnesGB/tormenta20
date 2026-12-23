# frozen_string_literal: true

require_relative "../spec_helper"

# Inventor — Tormenta20 Jogo do Ano, p. 67–71 (Tabela 1-14); Heróis de Arton, p. 23–25 (Alquimista) e 70–71.
RSpec.describe "dados do Inventor" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]
  def requisito(id) = hard(id).map { |r| r["id"] || r["skill"] || (r["attr"] ? [r["attr"], r["value"]] : r["value"]) }
  def efeitos(id) = Array(poder(id).effects).map { |e| e["type"] }

  let(:inventor) { Tormenta20::Models::Classe.find_by(id: "inventor") }
  let(:alquimista) { Tormenta20::Models::ClasseVariante.find_by(id: "alquimista") }
  let(:herois) do
    %w[alquimista_eximio alterar_programacao aparato_personalizado armadura_avancada armadura_mecanizada artesao_criativo
       automato_alquimico automato_engenhocado catalisador_experimental estilista explicacao_cientifica explorar_fraqueza
       farmacia_magica forcar_a_calibragem galvanizacao genio_inovador golpe_de_genio infusao_distante oficina_esoterica
       saraivada_alquimica]
  end

  it "lista os 30 poderes do livro básico e os 20 do Heróis de Arton, todos existentes" do
    expect(inventor.powers.size).to eq(50)
    expect(inventor.powers.uniq.size).to eq(50)
    expect(inventor.powers.reject { |id| poder(id) }).to be_empty
    expect(inventor.powers).to include("balistica", "alquimia_de_batalha", "sintese_rapida", *herois)
    expect(inventor.powers).not_to include("engenhosidade_inventor", "prototipo", "comerciante", "encontrar_fraqueza", "pedra_filosofal")
    expect(herois.map { |id| poder(id).livro_id }.uniq).to eq(["herois_de_arton"])
  end

  it "características: PV, PM, perícias e proficiências" do
    expect(inventor.hit_points).to include("initial" => 12, "per_level" => 3)
    expect(inventor.mana_points).to include("per_level" => 4)
    expect(inventor.skills["mandatory"].map { |s| s["name"] }).to eq(%w[Ofício Vontade])
    expect(inventor.skills["choose_amount"]).to eq(4)
    expect(inventor.skills["choose_from"].size).to eq(12)
    expect(inventor.proficiencies).to include("weapons" => [], "armors" => [], "shields" => false)
  end

  it "Tabela 1-14: habilidades de classe e níveis" do
    niveis = inventor.progression.to_h { |p| [p["level"], p["abilities"] - ["poder_de_inventor"]] }.reject { |_, v| v.empty? }
    expect(niveis).to eq(1 => %w[engenhosidade_inventor prototipo], 2 => ["fabricar_item_superior"], 3 => ["comerciante"], 7 => ["encontrar_fraqueza"],
                         9 => ["fabricar_item_magico"], 10 => ["olho_do_dragao"], 20 => ["obra_prima"])
    expect(inventor.progression.select { |p| p["abilities"].include?("poder_de_inventor") }.map { |p| p["level"] }).to eq((2..20).to_a)
    expect(niveis.values.flatten.reject { |id| poder(id) }).to be_empty
    expect(poder("fabricar_item_superior").prerequisites.first).to include("sub_type" => "soft", "value" => [2, 5, 8, 11])
    expect(poder("fabricar_item_magico").prerequisites.first).to include("sub_type" => "soft", "value" => [9, 13, 17])
    expect(requisito("olho_do_dragao")).to eq([10])
    expect(poder("obra_prima").name).to eq("Obra-Prima")
    expect(poder("obra_prima").description).to include("cinco melhorias e quatro encantos")
    expect(poder("fabricar_item_superior").description).to include("Nos níveis 5, 8 e 11", "duas, três e quatro melhorias")
  end

  it "pré-requisitos do Jogo do Ano" do
    expect(requisito("agite_antes_de_usar")).to eq(["oficio_alquimista"])
    expect(requisito("ajuste_de_mira")).to eq(["balistica"])
    expect(requisito("alquimia_de_batalha")).to eq(["alquimista_iniciado"])
    expect(requisito("alquimista_iniciado")).to eq([["int", 1], ["sab", 1], "oficio_alquimista"])
    expect(requisito("armeiro")).to eq(%w[luta oficio_armeiro])
    expect(requisito("ativacao_rapida")).to eq(["engenhoqueiro", 7])
    expect(requisito("automato")).to eq(["engenhoqueiro"])
    expect(requisito("automato_prototipado")).to eq(["automato"])
    expect(requisito("balistica")).to eq(%w[pontaria oficio_armeiro])
    expect(requisito("blindagem")).to eq(["couraceiro", 8])
    expect(requisito("cano_raiado")).to eq(["balistica", 5])
    expect(requisito("couraceiro")).to eq(["oficio_armeiro"])
    expect(requisito("engenhoqueiro")).to eq([["int", 3], "oficio_engenhoqueiro"])
    expect(requisito("farmaceutico")).to eq([["sab", 1], "oficio_alquimista"])
    expect(requisito("ferreiro")).to eq(["armeiro", 5])
    expect(requisito("granadeiro")).to eq(["alquimia_de_batalha"])
    expect(requisito("manutencao_eficiente")).to eq(["engenhoqueiro", 5])
    expect(requisito("mestre_alquimista")).to eq([["int", 3], ["sab", 3], "alquimista_iniciado", 10])
    expect(requisito("mestre_cuca")).to eq(["oficio_cozinheiro"])
    expect(requisito("mistura_fervilhante")).to eq(["alquimista_iniciado", 5])
    expect(requisito("oficina_de_campo")).to eq(["oficio_armeiro"])
    expect(requisito("pedra_de_amolar")).to eq(["armeiro"])
    so_iniciado = %w[catalisador_instavel conhecimento_de_formulas homunculo sintese_rapida]
    expect(so_iniciado.map { |id| requisito(id) }).to all(eq(["alquimista_iniciado"]))
    expect(requisito("chutes_e_palavroes")).to eq(["engenhoqueiro"])
    expect(%w[aumento_de_atributo_inventor invencao_potente maestria_em_pericia].map { |id| hard(id) }).to all(be_empty)
  end

  it "pré-requisitos do Heróis de Arton" do
    expect(requisito("alquimista_eximio")).to eq(["alquimista_iniciado"])
    expect(requisito("alterar_programacao")).to eq(["oficio_artesao"])
    expect(requisito("armadura_avancada")).to eq(["armadura_mecanizada", 7])
    expect(requisito("armadura_mecanizada")).to eq(["engenhoqueiro"])
    expect(requisito("artesao_criativo")).to eq(["oficio_artesao"])
    expect(requisito("automato_alquimico")).to eq(["automato"])
    expect(requisito("automato_engenhocado")).to eq(["automato_prototipado"])
    expect(requisito("catalisador_experimental")).to eq(["engenhoqueiro", 5])
    expect(requisito("estilista")).to eq([["car", 1], "oficio_alfaiate"])
    expect(requisito("explicacao_cientifica")).to eq([5])
    expect(requisito("explorar_fraqueza")).to eq(["encontrar_fraqueza"])
    expect(requisito("farmacia_magica")).to eq(%w[alquimista_iniciado farmaceutico])
    expect(requisito("galvanizacao")).to eq(["oficio_artesao"])
    expect(requisito("genio_inovador")).to eq([17])
    expect(requisito("golpe_de_genio")).to eq([11])
    expect(requisito("infusao_distante")).to eq(["alquimista_iniciado"])
    expect(requisito("oficina_esoterica")).to eq(%w[misticismo oficina_de_campo])
    expect(requisito("saraivada_alquimica")).to eq(["granadeiro", 7])
    expect(%w[aparato_personalizado forcar_a_calibragem].map { |id| requisito(id) }).to all(eq(["engenhoqueiro"]))
  end

  it "custos em PM e ações" do
    expect(%w[engenhosidade_inventor encontrar_fraqueza ativacao_rapida automato_prototipado catalisador_instavel].map { |id| pm(id) }).to eq([2, 2, 2, 2, 3])
    expect(%w[chutes_e_palavroes invencao_potente maestria_em_pericia mistura_fervilhante oficina_de_campo].map { |id| pm(id) }).to eq([1, 1, 1, 2, 2])
    expect(%w[alterar_programacao aplicacao_rapida bombardeio_eficiente infusao_distante saraivada_alquimica].map { |id| pm(id) }).to eq([3, 2, 1, 1, 2])
    variaveis = %w[agite_antes_de_usar ajuste_de_mira farmaceutico pedra_de_amolar explicacao_cientifica]
    expect(variaveis.map { |id| poder(id).costs.find { |c| c["type"] == "PM" }.values_at("value", "limit") }).to all(eq(%w[a_sua_escolha inteligencia]))
    expect([acao("ajuste_de_mira"), acao("pedra_de_amolar"), acao("explicacao_cientifica")]).to eq([["acao_padrao"], ["acao_de_movimento"], ["acao_de_movimento"]])
    expect([acao("encontrar_fraqueza"), acao("olho_do_dragao"), acao("catalisador_instavel")]).to eq([["acao_de_movimento"], ["acao_completa"], ["acao_completa"]])
    expect(%w[armeiro balistica couraceiro blindagem ferreiro cano_raiado alquimista_iniciado].map { |id| poder(id).costs }).to all(be_nil.or(be_empty))
  end

  it "textos do Jogo do Ano (e não os da edição anterior)" do
    expect(poder("alquimia_de_batalha").name).to eq("Alquimista de Batalha")
    expect(poder("conhecimento_de_formulas").name).to eq("Conhecimento de Fórmulas")
    expect(poder("ajuste_de_mira").description).to include("ação padrão")
    expect(poder("oficina_de_campo").description).to include("aumentam seu bônus na Defesa em +1")
    expect(poder("sintese_rapida").description).to include("dobro de doses no mesmo tempo")
    expect(poder("homunculo").description).to include("parceiro ajudante iniciante", "parceiro guardião iniciante")
    expect(poder("automato").description).to include("parceiro iniciante", "No 7º nível, ele muda para veterano")
    expect(poder("encontrar_fraqueza").description).to include("ignora a redução de dano dele")
    expect(poder("chutes_e_palavroes").description).not_to include("falho")
    expect(poder("manutencao_eficiente").description).to include("meio espaço")
    expect(poder("engenhosidade_inventor").description).to include("somar a sua Inteligência")
    # A habilidade de raça dos kliren tem o mesmo nome e outro texto: são dois registros.
    expect(poder("engenhosidade").description).to include("Caso receba esta habilidade novamente")
    descricoes = inventor.powers.map { |id| poder(id).description }
    expect(descricoes.grep(/modificador de|bônus de Inteligência|modificaç/)).to be_empty
  end

  it "efeitos lidos pela ficha" do
    expect(poder("armeiro").effects.map { |e| e["type"] }).to eq(%w[weapon_proficiency switch_skill_attr])
    expect(poder("armeiro").effects.last).to include("skill" => "luta", "attr" => "int", "applies_to" => %w[ataque dano])
    expect(poder("balistica").effects.first).to include("weapon" => %w[marciais_a_distancia armas_de_fogo], "choose" => 1)
    expect(poder("balistica").effects.last).to include("skill" => "pontaria", "attr" => "int", "applies_to" => ["ataque"])
    expect(poder("couraceiro").effects.first).to include("proficiency" => %w[armadura_pesada escudos])
    expect(efeitos("blindagem")).to eq(["use_defense_attr"])
    expect(poder("encontrar_fraqueza").effects.last).to include("type" => "attack_improvement", "value" => 2, "duration" => "cena")
    expect(poder("explorar_fraqueza").effects.first).to include("type" => "ignore_RD", "value" => 5)
    expect(poder("manutencao_eficiente").effects.first).to include("type" => "active_contraption_improvement", "value" => 3)
    expect(poder("automato").effects.first["options"]).to eq(%w[ajudante assassino atirador combatente guardiao montaria vigilante])
    expect(poder("automato").effects.first["tier_by_level"]).to eq("1" => "iniciante", "7" => "veterano", "15" => "mestre")
    expect(efeitos("aumento_de_atributo_inventor")).to eq(["attribute_improvement"])
    expect(poder("oficina_de_campo").effects.map { |e| [e["type"], e["value"]] }).to eq([["attack_improvement", 1], ["defense_improvement", 1]])
  end

  it "Alquimista: Tabela 1-3 do Heróis de Arton" do
    diffs = alquimista.diffs.to_h { |d| [d["nivel"], [d["remove"], d["adiciona"].map { |a| a["id"] }]] }
    expect(diffs).to eq(
      1 => [["prototipo"], ["laboratorio_pessoal"]], 2 => [["fabricar_item_superior"], ["alquimista_iniciado"]],
      3 => [["comerciante"], ["mistura_basica"]], 5 => [[], ["aplicacao_rapida"]], 7 => [["encontrar_fraqueza"], ["magia_engarrafada"]],
      8 => [[], ["odores_alquimicos"]], 9 => [["fabricar_item_magico"], ["fabricar_emulsao"]], 10 => [["olho_do_dragao"], ["mestre_alquimista"]],
      11 => [[], ["bombardeio_eficiente"]], 20 => [["obra_prima"], ["pedra_filosofal"]]
    )
    expect(diffs.values.flat_map(&:last).reject { |id| poder(id) }).to be_empty
    expect(alquimista.description).to include("seu Ofício inicial é alquimista", "Proficiências: nenhuma")
    expect(poder("laboratorio_pessoal").description).to include("instrumentos de alquimista aprimorados", "T$ 300")
    expect(poder("fabricar_emulsao").effects.first["table"].map { |r| r.values_at("enchantments", "cost", "cd") })
      .to eq([[1, 250, 25], [2, 750, 30], [3, 1500, 35]])
    expect(poder("pedra_filosofal").effects.map { |e| e["type"] }).to eq(%w[fast_healing roll_twice sacrifice_item])
    expect(requisito("bombardeio_eficiente")).to eq([11])
  end
end
