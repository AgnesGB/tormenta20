# frozen_string_literal: true

require_relative "../spec_helper"

# Bárbaro — Tormenta20 Jogo do Ano, p. 40–42; Heróis de Arton, p. 32–33 e 56–57.
RSpec.describe "dados do Bárbaro" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]

  let(:barbaro) { Tormenta20::Models::Classe.find_by(id: "barbaro") }
  let(:brados) { %w[brado_assustador brado_assombroso brado_retardante brado_sismico] }

  it "lista os 20 poderes do livro básico e os 20 do Heróis de Arton, todos existentes" do
    expect(barbaro.powers.size).to eq(40)
    expect(barbaro.powers.reject { |id| poder(id) }).to be_empty
    expect(barbaro.powers).to include("enigma_do_aco", "espiritualista", "revide")
    expect(barbaro.powers).not_to include("tanga_de_peles", "furia_primitiva", "resiliencia_primal")
  end

  it "números do Jogo do Ano: Fúria +1 PM por passo, Pele de Ferro +4, Pele de Aço +8, Superstição +5, Investida +1d12" do
    expect(poder("furia").description).to include("pode gastar +1 PM para aumentar os bônus em +1")
    expect(poder("pele_de_ferro").description).to include("+4 na Defesa")
    expect(poder("pele_de_aco").description).to include("+8")
    expect(poder("supersticao").description).to include("resistência a magia +5")
    expect(poder("investida_imprudente").description).to include("+1d12")
    expect(poder("alma_de_bronze").description).to include("igual a seu nível + sua Força")
    expect(poder("instinto_selvagem").description).to include("rolagens de dano, Percepção e Reflexos")
    expect(poder("resistencia_a_dano").name).to eq("Redução de Dano")
  end

  it "pré-requisitos do Jogo do Ano" do
    expect(hard("critico_brutal")).to eq([{ "type" => "character_lvl", "sub_type" => "hard", "value" => 6 }])
    expect(hard("destruidor_barbaro")).to eq([{ "type" => "attr_value", "sub_type" => "hard", "attr" => "for", "value" => 1 }])
    expect(hard("totem_espiritual").map { |r| r["value"] }).to eq([1, 4])
    expect(hard("pele_de_aco").map { |r| r["id"] || r["value"] }).to eq(["pele_de_ferro", 8])
    expect(hard("brado_sismico").first["id"]).to eq(brados - ["brado_sismico"])
    expect(hard("recuperacao_gutural").map { |r| r["id"] }).to eq(["alma_de_bronze", brados])
  end

  it "brados custam uma ação de movimento e 1 PM; o Assombroso tem PM à escolha" do
    expect(%w[brado_assustador brado_retardante brado_sismico].map { |id| [pm(id), acao(id)] }.uniq).to eq([[1, ["acao_de_movimento"]]])
    expect([pm("brado_assombroso"), acao("brado_assombroso")]).to eq([nil, ["acao_de_movimento"]])
  end

  it "custo e ação dos demais poderes ativos" do
    expect([pm("vigor_primal"), acao("vigor_primal")]).to eq([nil, ["acao_de_movimento"]])
    expect([pm("invocar_os_ancestrais"), acao("invocar_os_ancestrais")]).to eq([2, ["acao_completa"]])
    expect([pm("manifestar_totem"), acao("manifestar_totem")]).to eq([3, ["acao_de_movimento"]])
    expect([pm("frenesi"), pm("revide"), pm("golpe_poderoso"), pm("furia_raivosa")]).to eq([2, 2, 1, 1])
  end
end
