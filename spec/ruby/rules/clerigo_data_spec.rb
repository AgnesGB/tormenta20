# frozen_string_literal: true

require_relative "../spec_helper"

# Clérigo — Tormenta20 Jogo do Ano, p. 56–58 e Heróis de Arton, p. 64–66.
RSpec.describe "dados do Clérigo" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def nivel(valor) = { "type" => "character_lvl", "sub_type" => "hard", "value" => valor }
  def requer(id) = { "type" => "feature", "sub_type" => "hard", "id" => id }
  def magia(id) = { "type" => "spell_known", "sub_type" => "hard", "spell" => id }
  def energia(tipo) = { "type" => "channel_energy", "sub_type" => "hard", "energy" => tipo }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]

  let(:clerigo) { Tormenta20::Models::Classe.find_by(id: "clerigo") }
  let(:missas) { clerigo.powers.grep(/\Amissa_/) }

  it "lista os 18 poderes do Jogo do Ano e os 20 do Heróis de Arton, todos existentes" do
    expect(clerigo.powers.size).to eq(38)
    expect(clerigo.powers).to include("abencoar_arma", "acolito_escudeiro", "solo_sagrado", "missa_mente_abencoada")
    expect(clerigo.powers.reject { |id| poder(id) }).to be_empty
  end

  it "nomes como no livro" do
    expect(poder("devoto_clerigo").name).to eq("Devoto Fiel")
    expect(poder("missa_bencao_da_vida").name).to eq("Missa: Bênção da Vida")
    expect(poder("simbolo_sagrado_abencoado").name).to eq("Símbolo Sagrado Energizado")
  end

  it "custo e ação dos poderes ativos" do
    expect([pm("mao_da_divindade"), acao("mao_da_divindade")]).to eq([15, ["acao_completa"]])
    expect([pm("abencoar_arma"), acao("abencoar_arma")]).to eq([3, ["acao_de_movimento"]])
    expect([pm("expulsar_comandar_mortos_vivos"), acao("expulsar_comandar_mortos_vivos")]).to eq([3, ["acao_padrao"]])
    expect([pm("conversao_de_fe"), acao("conversao_de_fe")]).to eq([3, ["acao_completa"]])
    expect([pm("dizimar_infieis"), acao("dizimar_infieis")]).to eq([2, ["acao_padrao"]])
    expect([pm("liturgia_magica"), acao("liturgia_magica")]).to eq([nil, ["acao_de_movimento"]])
    expect([pm("liturgia_marcial"), acao("liturgia_marcial")]).to eq([nil, ["acao_de_movimento"]])
    expect([pm("simbolo_sagrado_abencoado"), acao("simbolo_sagrado_abencoado")]).to eq([1, ["acao_de_movimento"]])
  end

  it "toda Missa custa uma hora e T$ 25" do
    expect(missas.size).to eq(8)
    missas.each { |id| expect(poder(id).costs).to eq([{ "value" => 1, "type" => "hora" }, { "value" => 25, "type" => "tibares" }]), id }
  end

  it "pré-requisitos de devoção, Missa e energia" do
    expect(hard("autoridade_eclesiastica")).to contain_exactly(nivel(5), { "type" => "devotee_of_major_deity", "sub_type" => "hard" })
    expect(hard("mestre_celebrante")).to contain_exactly(nivel(12), { "type" => "any_feature_prefix", "sub_type" => "hard", "prefix" => "missa_" })
    canalizar = requer("canalizar_energia_positiva_negativa")
    expect(hard("canalizar_abencoado")).to contain_exactly(canalizar, nivel(11), energia("positiva"))
    expect(hard("canalizar_profanado")).to contain_exactly(canalizar, nivel(11), energia("negativa"))
    expect(hard("canalizar_poderoso")).to contain_exactly(requer("canalizar_amplo"), nivel(9))
  end

  it "poderes que pedem uma magia conhecida" do
    expect(hard("bencao_de_batalha")).to eq([magia("bencao")])
    expect(hard("egide_da_fe")).to eq([magia("escudo_da_fe")])
    expect(hard("solo_profanado")).to eq([magia("profanar")])
    expect(hard("solo_sagrado")).to eq([magia("consagrar")])
    %w[bencao escudo_da_fe profanar consagrar].each { |id| expect(Tormenta20::Models::Magia.find_by(id: id)).not_to be_nil, id }
  end

  it "Conhecimento Mágico ensina duas magias e pode ser escolhido várias vezes" do
    expect(poder("conhecimento_magico_clerigo").effects).to include(a_hash_including("type" => "learn_magic", "value" => 2))
    expect(poder("conhecimento_magico_clerigo").description).to include("quantas vezes quiser")
  end

  it "Conhecimento Mágico do frade também ensina duas magias (Deuses de Arton, p. 39)" do
    expect(poder("conhecimento_magico_frade").effects).to include(a_hash_including("type" => "learn_magic", "value" => 2))
  end

  it "descrições com os números do livro" do
    expect(poder("canalizar_energia_positiva_negativa").description).to include("1d6 PV", "Vontade CD Sab")
    expect(poder("expulsar_comandar_mortos_vivos").description).to include("CD Sab", "apavorados por 1d6 rodadas")
    expect(poder("mao_da_divindade").description).to include("três magias divinas", "atordoado por 1d4 rodadas")
    expect(poder("canalizar_poderoso").description).to include("d10")
  end
end
