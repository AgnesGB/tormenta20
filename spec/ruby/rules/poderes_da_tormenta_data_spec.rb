# frozen_string_literal: true

require_relative "../spec_helper"

# Poderes da Tormenta — Jogo do Ano, p. 136–137; Heróis de Arton, p. 83 (Tabela 1-21).
RSpec.describe "dados dos poderes da Tormenta" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r.is_a?(Hash) && r["sub_type"] == "hard" }
  def outros(quantos) = { "type" => "tormenta_powers", "sub_type" => "hard", "count" => quantos }
  def exige(id) = { "type" => "feature", "sub_type" => "hard", "id" => id }

  let(:poderes) { Tormenta20::Models::Poder.where(type: "poder_tormenta").to_a }

  it "são 28: 22 do Jogo do Ano e 6 do Heróis de Arton" do
    expect(poderes.size).to eq(28)
    expect(poderes.select { |p| p.livro_id.to_s == "herois_de_arton" }.map(&:id))
      .to match_array(%w[bolsoes_insanos carapaca_corrompida repulsivo secrecao_cicatrizante simetria_radial tempo_mistico])
  end

  it "pré-requisitos estruturados, sem texto solto" do
    expect(poderes.flat_map { |p| Array(p.prerequisites) }.reject { |r| r.is_a?(Hash) }).to be_empty
    expect(poderes.select { |p| hard(p.id).any? }.to_h { |p| [p.id, hard(p.id)] }).to eq(
      "armamento_aberrante" => [outros(1)], "corpo_aberrante" => [outros(1)], "tempo_mistico" => [outros(2)],
      "asas_insetoides" => [outros(4)], "desprezar_a_realidade" => [outros(4)], "membros_extras" => [outros(4)], "simetria_radial" => [outros(4)],
      "legiao_aberrante" => [exige("anatomia_insana"), outros(3)], "carapaca_corrompida" => [exige("carapaca")],
      "larva_explosiva" => [exige("dentes_afiados")],
      "repulsivo" => [{ "type" => "attr_max", "sub_type" => "hard", "attr" => "car", "value" => -1 }]
    )
  end

  it "poderes exigidos existem" do
    ids = poderes.flat_map { |p| hard(p.id) }.select { |r| r["type"] == "feature" }.map { |r| r["id"] }
    expect(ids.reject { |id| poder(id) }).to be_empty
  end

  it "Fome de Mana vale contra qualquer habilidade mágica (Jogo do Ano)" do
    expect(poder("fome_de_mana").description).to include("para resistir a uma habilidade mágica, você recebe 1 PM temporário")
  end

  it "Olhos Vermelhos dá visão no escuro" do
    expect(poder("olhos_vermelhos").effects).to include("vision" => "visao_no_escuro")
  end

  it "armas naturais de Dentes Afiados e Membros Extras" do
    expect(poder("dentes_afiados").effects["grants_natural_weapon"]).to include("damage" => "1d4", "critical" => "x2", "damage_type" => "corte")
    expect(poder("membros_extras").effects["grants_natural_weapons"]).to include("quantity" => 2, "damage" => "1d4")
  end
end
