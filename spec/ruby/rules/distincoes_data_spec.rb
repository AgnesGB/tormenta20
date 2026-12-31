# frozen_string_literal: true

require_relative "../spec_helper"

# Distinções (Heróis de Arton, p. 104–213; Deuses de Arton, p. 68–141).
RSpec.describe "dados das distinções" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def poderes(distincao) = Tormenta20::Models::Poder.where(distincao_id: distincao).pluck(:id).sort

  it "são 36 de Heróis de Arton e 23 de Deuses de Arton, todas do 5º nível e com marca" do
    distincoes = Tormenta20::Models::Distincao.all.to_a
    expect(distincoes.group_by(&:livro_id).transform_values(&:size)).to eq("herois_de_arton" => 36, "deuses_de_arton" => 23)
    expect(distincoes.map(&:nivel_minimo).uniq).to eq([5])
    expect(distincoes.reject { |d| d.marca_nome.to_s.empty? || d.marca_descricao.to_s.empty? }.size).to eq(59)
  end

  it "toda distinção tem poderes e todo poder de distinção aponta para uma distinção" do
    ids = Tormenta20::Models::Distincao.pluck(:id)
    ligados = Tormenta20::Models::Poder.where(type: "poder_distincao").pluck(:distincao_id)
    expect(ligados.uniq.sort).to eq(ids.sort)
    expect(ligados.size).to eq(307)
  end

  it "Amazona tem os seis poderes de Heróis de Arton, p. 113" do
    expect(poderes("amazona")).to eq(%w[arquearia_montada bencao_de_hippion estilo_da_amazona nunca_ceder predadora rainha_amazona])
    expect(poder("bencao_de_hippion").prerequisites).to eq(%w[Ginete Predadora])
    expect(poder("bencao_de_hippion").description).to include("essa montaria fornece +2 em sua Destreza")
    expect(poder("rainha_amazona").description).to include("+1 em Carisma")
  end

  it "Golpe Concentrado pede a habilidade Briga e General Rubro fala em lefou" do
    expect(poder("golpe_concentrado").prerequisites).to eq(["Sab 2", "Briga"])
    expect(poder("general_rubro").description).to include("(lefou, pessoas com poderes da Tormenta")
  end

  it "Estou Bem, Pessoal! tem a redução de dano no formato lido pela ficha" do
    reducao = poder("estou_bem_pessoal").effects.find { |e| e["type"] == "damage_reduction" }
    expect(reducao).to include("damage_type" => %w[fogo impacto], "value" => 5)
  end
end
