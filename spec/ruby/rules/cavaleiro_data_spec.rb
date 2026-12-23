# frozen_string_literal: true

require_relative "../spec_helper"

# Cavaleiro — Tormenta20 Jogo do Ano, p. 52–55 (Tabela 1-10); Heróis de Arton, p. 41–43 (Vassalo) e 62–64.
RSpec.describe "dados do Cavaleiro" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]
  def requisito(id) = hard(id).map { |r| r["id"] || r["skill"] || r["prefix"] || r["accepts"] || r["value"] }
  def efeitos(id) = Array(poder(id).effects).map { |e| e["type"] }

  let(:cavaleiro) { Tormenta20::Models::Classe.find_by(id: "cavaleiro") }
  let(:vassalo) { Tormenta20::Models::ClasseVariante.find_by(id: "vassalo") }
  let(:posturas) { cavaleiro.powers.select { |id| id.start_with?("postura_de_combate_") } }
  let(:paixoes) { %w[paixao_amor paixao_honra paixao_hospitalidade paixao_lealdade] }

  it "lista os 20 poderes do livro básico e os 20 do Heróis de Arton, todos existentes" do
    expect(cavaleiro.powers.size).to eq(40)
    expect(cavaleiro.powers.uniq.size).to eq(40)
    expect(cavaleiro.powers.reject { |id| poder(id) }).to be_empty
    expect(cavaleiro.powers).to include("armadura_de_honra", "torre_armada", "cavaleiro_bandido", "presenca_de_muralha", *paixoes)
    expect(cavaleiro.powers).not_to include("baluarte", "duelo", "caminho_do_cavaleiro", "resoluto", "bravura_final", "montaria")
  end

  it "características: PV, PM, perícias e proficiências" do
    expect(cavaleiro.hit_points).to include("initial" => 20, "per_level" => 5)
    expect(cavaleiro.mana_points).to include("per_level" => 3)
    expect(cavaleiro.skills["mandatory"].map { |s| s["name"] }).to eq(%w[Fortitude Luta])
    expect(cavaleiro.skills["choose_amount"]).to eq(2)
    expect(cavaleiro.skills["choose_from"].size).to eq(10)
  end

  it "pré-requisitos do Jogo do Ano" do
    expect(requisito("autoridade_feudal_cavaleiro")).to eq([6])
    expect(requisito("especializacao_em_armadura_cavaleiro")).to eq([12])
    expect(requisito("estandarte")).to eq(["titulo_cavaleiro", 14])
    expect(requisito("montaria_corajosa")).to eq(["montaria"])
    expect(requisito("titulo_cavaleiro")).to eq(["autoridade_feudal_cavaleiro", 10])
    sem = %w[armadura_de_honra desprezar_os_covardes escudeiro etiqueta investida_destruidora pajem solidez torre_armada]
    expect(sem.map { |id| hard(id) }).to all(be_empty)
  end

  it "pré-requisitos do Heróis de Arton" do
    expect(requisito("armas_da_cavalaria")).to eq([5])
    expect(requisito("cavaleiro_bandido")).to eq(%w[codigo_de_honra duelo])
    expect(requisito("cavaleiro_das_paixoes")).to eq(["paixao_"])
    expect(requisito("cavaleiro_sagrado")).to eq(%w[religiao paladino])
    expect(requisito("grao_mestre")).to eq([17])
    expect(requisito("honra_compartilhada")).to eq(["armadura_de_honra"])
    expect(requisito("inercia_do_aco_cavaleiro")).to eq([5])
    expect(requisito("mestre_das_posturas")).to eq(["postura_de_combate_", 11])
    expect(hard("mestre_das_posturas").first).to include("type" => "any_feature_prefix", "count" => 2)
    expect(hard("cavaleiro_sagrado").last).to include("type" => "devotee_of_divinity", "divinity" => "qualquer")
    expect((%w[duelista_escudado duelo_irrecusavel investida_convicta investida_defensiva presenca_de_muralha] + paixoes).map { |id| hard(id) })
      .to all(be_empty)
  end

  it "posturas de combate: 2 PM e ação de movimento; a condição para assumir não é pré-requisito do poder" do
    expect(posturas.size).to eq(9)
    posturas.each { |id| expect([pm(id), acao(id), hard(id)]).to eq([2, ["acao_de_movimento"], []]) }
    expect(poder("postura_de_combate_armamento_pesado").prerequisites.map { |r| r["sub_type"] }).to eq(["soft"])
    expect(poder("postura_de_combate_sequencia_blindada").prerequisites.map { |r| r["sub_type"] }).to eq(["soft"])
    expect(poder("postura_de_combate_muralha_intrasponivel").name).to eq("Postura de Combate: Muralha Intransponível")
  end

  it "custos em PM" do
    expect(%w[baluarte duelo resoluto bravura_final].map { |id| pm(id) }).to eq([1, 2, 1, 3])
    expect(%w[autoridade_feudal_cavaleiro escudeiro etiqueta investida_destruidora torre_armada].map { |id| pm(id) }).to eq([2, 1, 1, 2, 1])
    expect(%w[inercia_do_aco_cavaleiro investida_convicta presenca_de_muralha].map { |id| pm(id) }).to eq([3, 1, 1])
    expect((%w[armadura_de_honra desprezar_os_covardes pajem solidez grao_mestre duelista_escudado] + paixoes).map { |id| poder(id).costs })
      .to all(be_nil.or(be_empty))
  end

  it "Baluarte e Duelo: bônus básico da Tabela 1-10, com os aumentos no texto" do
    expect(poder("baluarte").effects.map { |e| [e["type"], e["value"]] }).to eq([["defense_improvement", 2], ["saving_throw_improvement", 2]])
    expect(poder("baluarte").description).to include("A cada quatro níveis", "2 PM adicionais", "5 PM adicionais")
    expect(poder("duelo").effects.map { |e| [e["type"], e["value"], e["duration"]] })
      .to eq([["attack_improvement", 2, "cena"], ["damage_improvement", 2, "cena"]])
    expect(poder("duelo").description).to include("A cada cinco níveis")
    expect(poder("caminho_do_cavaleiro").effects.first).to include("type" => "choice", "options" => %w[bastiao montaria])
  end

  it "efeitos lidos pela ficha" do
    expect(poder("armadura_de_honra").name).to eq("Armadura da Honra")
    expect(efeitos("armadura_de_honra")).to eq(["temporary_PV"])
    expect(poder("armas_da_cavalaria").effects.first).to include("type" => "weapon_group_bonus", "attack" => 2, "damage" => 2)
    expect(poder("armas_da_cavalaria").effects.first["applies_to"])
      .to match_array(%w[espada_longa espada_bastarda escudo_leve escudo_pesado lanca_montada lanca_de_justa maca alabarda])
    expect(poder("escudeiro").effects.first(2).map { |e| [e["type"], e["value"]] }).to eq([["damage_improvement", 1], ["defense_improvement", 1]])
    expect(poder("etiqueta").effects.first).to include("type" => "skill_improvement", "value" => 2, "skill" => %w[diplomacia nobreza], "choose" => 1)
    expect(poder("pajem").effects.first).to eq("type" => "skill_improvement", "value" => 2, "skill" => "diplomacia")
    expect(poder("grao_mestre").effects.first(2).map { |e| [e["skill"], e["value"]] }).to eq([["diplomacia", 5], ["nobreza", 5]])
    expect(poder("investida_destruidora").effects.first).to include("value" => "2d8", "requirement" => "investida")
    expect(poder("torre_armada").effects.first).to include("type" => "damage_improvement", "value" => 5)
    expect(poder("desprezar_os_covardes").effects.first).to include("type" => "damage_reduction", "value" => 5)
    expect(poder("mestre_das_posturas").effects.first).to include("type" => "cost_reduction", "value" => 1)
  end

  it "bônus que dependem de uma condição não entram sempre na ficha" do
    condicionais = %w[desprezar_os_covardes especializacao_em_armadura_cavaleiro duelista_escudado montaria_corajosa]
    expect(condicionais.flat_map { |id| poder(id).effects.map { |e| e["condition"] || e["requirement"] } }).to all(be_a(String))
    expect(posturas.flat_map { |id| poder(id).effects.select { |e| e["type"].end_with?("_improvement") }.map { |e| e["duration"] } }.uniq).to eq(["cena"])
    expect(paixoes.map { |id| poder(id).effects.first.values_at("action", "test") }.uniq).to eq([%w[livre carisma]])
  end

  it "Vassalo: Tabela 1-15 do Heróis de Arton" do
    diffs = vassalo.diffs.to_h { |d| [d["nivel"], [d["remove"], d["adiciona"].map { |a| a["id"] }]] }
    expect(diffs.keys).to eq((1..20).to_a)
    expect(diffs.values.flat_map(&:first).uniq).to match_array(%w[duelo poder_de_cavaleiro caminho_do_cavaleiro resoluto bravura_final])
    expect(diffs.transform_values(&:last)).to eq(
      1 => %w[jovem_pajem suserano], 2 => ["valete"], 3 => ["escudeiro_aprendiz"], 4 => ["guarda_do_castelo"], 5 => ["vigilante_das_estradas"],
      6 => ["cavaleiro_do_reino"], 7 => ["sargento_do_reino"], 8 => ["capitao_do_reino"], 9 => ["lorde"], 10 => ["barao"], 11 => ["visconde"],
      12 => ["conde"], 13 => ["marques"], 14 => ["duque"], 15 => ["arquiduque"], 16 => ["conselheiro_real"], 17 => ["rei_mercenario"],
      18 => ["rei"], 19 => ["alto_rei"], 20 => ["imperador"]
    )
    expect(diffs.values.flat_map(&:last).reject { |id| poder(id) }).to be_empty
    expect(vassalo.description).to include("Proficiências: armas marciais e escudos.")
  end

  it "Vassalo: perícias treinadas pelas habilidades" do
    expect(poder("jovem_pajem").effects.first).to include("type" => "skill_training", "skill" => %w[adestramento oficio_armeiro], "choose" => 1)
    expect(poder("valete").effects.first).to include("type" => "skill_training", "skill" => %w[diplomacia nobreza], "choose" => 1)
    expect(poder("guarda_do_castelo").effects.first).to include("type" => "skill_training", "skill" => "intuicao")
    expect(poder("vigilante_das_estradas").effects.map { |e| e["feature"] || e["skill"] }).to eq(%w[montaria percepcao])
    expect(pm("arquiduque")).to eq(5)
  end
end
