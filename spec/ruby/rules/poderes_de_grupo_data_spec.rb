# frozen_string_literal: true

require_relative "../spec_helper"

# Poderes de grupo — Heróis de Arton, p. 92–95 (Tabela 1-23).
RSpec.describe "dados dos poderes de grupo" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" && r["type"] != "group_power" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")

  let(:poderes) { Tormenta20::Models::Poder.where(type: "poder_de_grupo").to_a }

  it "são 20, todos com a regra do grupo" do
    expect(poderes.size).to eq(20)
    expect(poderes.reject { |p| Array(p.prerequisites).any? { |r| r["type"] == "group_power" } }).to be_empty
  end

  it "pré-requisitos da Tabela 1-23" do
    com = poderes.to_h { |p| [p.id, hard(p.id).map { |r| [r["type"], r["skill"] || r["label"] || r["id"]] }] }.reject { |_, v| v.empty? }
    expect(com).to eq(
      "abrir_a_guarda" => [["skill_training", %w[luta pontaria]]],
      "bote_coletivo" => [%w[skill_training iniciativa]],
      "espirito_de_uniao" => [%w[feature exercito_de_um_grupo_so], ["feature", "Outro poder de grupo"]],
      "exercito_de_um_grupo_so" => [%w[skill_training guerra]],
      "uma_mao_lava_a_outra" => [%w[feature mao_amiga]]
    )
  end

  it "Espírito de União: o outro poder de grupo não é ele mesmo nem o Exército" do
    outros = hard("espirito_de_uniao").last["id"]
    expect(outros.size).to eq(18)
    expect(outros).not_to include("espirito_de_uniao", "exercito_de_um_grupo_so")
    expect(outros.reject { |id| poder(id)&.type == "poder_de_grupo" }).to be_empty
  end

  it "custos em PM" do
    expect(poderes.to_h { |p| [p.id, pm(p.id)] }.compact).to eq(
      "abrir_a_guarda" => 2, "apontar_fraqueza" => 2, "conselhos_salvadores" => 2, "defesa_do_martir" => 2, "escudo_vivo" => 2,
      "espirito_de_uniao" => 2, "exercito_de_um_grupo_so" => 2, "presenca_luminosa" => 2, "uma_mao_lava_a_outra" => 1
    )
  end
end
