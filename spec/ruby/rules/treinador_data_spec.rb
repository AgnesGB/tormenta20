# frozen_string_literal: true

require_relative "../spec_helper"

# Treinador — Heróis de Arton, p. 15–21 (Tabela 1-1).
RSpec.describe "dados do Treinador" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]

  let(:treinador) { Tormenta20::Models::Classe.find_by(id: "treinador") }

  it "lista os 21 poderes do livro, todos existentes" do
    expect(treinador.powers.size).to eq(21)
    expect(treinador.powers.uniq.size).to eq(21)
    expect(treinador.powers.reject { |id| poder(id) }).to be_empty
    expect(treinador.powers).to include("asas_aliadas", "aumento_de_atributo", "veterinario_de_campo")
  end

  it "características e Tabela 1-1" do
    expect(treinador.hit_points).to include("initial" => 12, "per_level" => 3)
    expect(treinador.mana_points).to include("per_level" => 4)
    expect(treinador.skills["mandatory"].map { |s| s["name"] }).to eq(%w[Adestramento Vontade])
    expect(treinador.skills["choose_amount"]).to eq(4)
    expect(treinador.skills["choose_from"].size).to eq(14)
    expect(treinador.proficiencies).to include("weapons" => [], "armors" => [], "shields" => false)
    niveis = treinador.progression.to_h { |p| [p["level"], p["abilities"] - ["poder_de_treinador"]] }.reject { |_, v| v.empty? }
    expect(niveis).to eq(1 => %w[direcionar melhor_amigo], 2 => ["domar_criatura"], 5 => ["treino_especializado"],
                         6 => ["sincronia_de_combate"], 20 => ["sincronia_perfeita"])
    expect(treinador.progression.select { |p| p["abilities"].include?("poder_de_treinador") }.map { |p| p["level"] }).to eq((2..20).to_a)
  end

  it "pré-requisitos dos poderes" do
    com_requisito = treinador.powers.select { |id| hard(id).any? }
    expect(com_requisito).to match_array(%w[bom_garoto convocar_enxame domador_lendario ensinar_truque lider_da_matilha trabalho_em_equipe
                                            treinador_ecletico])
    expect(hard("bom_garoto").map { |r| r["value"] }).to eq([11])
    expect(hard("convocar_enxame").map { |r| r["value"] }).to eq([5])
    expect(hard("domador_lendario").map { |r| r["id"] || r["value"] }).to eq(["domador_cativante", 17])
    expect(hard("lider_da_matilha")).to eq([{ "type" => "power_option", "sub_type" => "hard", "power" => "treino_especializado",
                                              "option" => "conquistar_pelos_numeros" }])
    expect(hard("trabalho_em_equipe").map { |r| r["value"] }).to eq([5])
    expect(hard("treinador_ecletico").map { |r| r["value"] }).to eq([6])
  end

  it "custos" do
    custos = %w[amigo_divino asas_aliadas comando_defensivo direcionar domador_lendario domar_criatura investida_conjunta petisco_merecido
                protecao_fraterna sincronia_de_combate sincronia_perfeita].to_h { |id| [id, pm(id)] }
    expect(custos).to eq("amigo_divino" => 2, "asas_aliadas" => 1, "comando_defensivo" => 2, "direcionar" => 2, "domador_lendario" => 2,
                         "domar_criatura" => 1, "investida_conjunta" => 2, "petisco_merecido" => 2, "protecao_fraterna" => 2,
                         "sincronia_de_combate" => 2, "sincronia_perfeita" => 6)
    expect(%w[amigo_divino domar_criatura sincronia_perfeita].map { |id| acao(id) }.uniq).to eq([["acao_de_movimento"]])
    expect(acao("veterinario_de_campo")).to eq(["acao_completa"])
    expect(pm("veterinario_de_campo")).to be_nil
  end

  it "Domar Criatura: 2d8 no 2º nível e +2d8 a cada quatro níveis" do
    expect(poder("domar_criatura").effects.first["damage_by_level"]).to eq("2" => "2d8", "6" => "4d8", "10" => "6d8", "14" => "8d8", "18" => "10d8")
  end
end
