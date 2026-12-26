# frozen_string_literal: true

require_relative "../spec_helper"

# Poderes gerais de magia — Jogo do Ano, p. 131; Heróis de Arton, p. 81–83.
RSpec.describe "dados dos poderes de magia" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")

  let(:poderes) { Tormenta20::Models::Poder.where(type: "poder_magia").to_a }

  it "são 22" do
    expect(poderes.size).to eq(22)
  end

  it "todos pedem lançar magias, num formato que a ficha valida" do
    tipos = poderes.flat_map { |p| hard(p.id).map { |r| r["type"] } }.uniq
    expect(tipos).to match_array(%w[magic_circle class_feature skill_training character_lvl feature])
    sem = poderes.reject { |p| hard(p.id).any? { |r| r["type"] == "magic_circle" || (r["type"] == "class_feature" && r["id"] == "magias") } }
    expect(sem).to be_empty
  end

  it "círculo de magia exigido" do
    circulos = poderes.to_h { |p| [p.id, hard(p.id).find { |r| r["type"] == "magic_circle" }&.dig("circle")] }.compact
    expect(circulos.select { |_, c| c > 1 }).to eq("encantar_itens_maiores" => 5, "encantar_itens_medios" => 4, "encantar_itens_menores" => 3,
                                                   "esoterismo" => 2, "genese_elemental" => 2, "magia_acelerada" => 2, "magia_dividida" => 2,
                                                   "magia_suspensa" => 2)
  end

  it "habilidade Magias, perícias e nível" do
    magias = poderes.select { |p| hard(p.id).any? { |r| r["type"] == "class_feature" } }.map(&:id)
    expect(magias).to match_array(%w[celebrar_ritual escrever_pergaminho preparar_pocao])
    expect(hard("celebrar_ritual").filter_map { |r| r["skill"] || r["value"] }).to eq([%w[misticismo religiao], 8])
    expect(hard("escrever_pergaminho").filter_map { |r| r["skill"] }).to eq(["oficio_escriba"])
    expect(hard("preparar_pocao").filter_map { |r| r["skill"] }).to eq(["oficio_alquimista"])
    expect(hard("estilo_esoterico").filter_map { |r| r["skill"] || r["value"] }).to eq(["luta", "misticismo", 5])
    expect(hard("encantar_itens_menores").filter_map { |r| r["skill"] }).to eq([%w[misticismo religiao]])
  end

  it "poderes citados como pré-requisito existem" do
    ids = poderes.flat_map { |p| hard(p.id).select { |r| r["type"] == "feature" }.flat_map { |r| Array(r["id"]) } }.uniq
    expect(ids).to match_array(%w[encantar_itens_medios encantar_itens_menores foco_em_magia])
    expect(ids.reject { |id| poder(id) }).to be_empty
  end

  it "custos em PM" do
    custos = poderes.to_h { |p| [p.id, pm(p.id)] }.compact
    expect(custos).to eq("barreira_mistica" => 1, "esoterismo" => 2, "estilo_esoterico" => 2, "explosao_fulgente" => 1, "genese_elemental" => 3,
                         "magia_acelerada" => 4, "magia_ampliada" => 2, "magia_discreta" => 2, "magia_dividida" => 2, "miasma_toxico" => 1,
                         "prisao_gelida" => 1, "trovao_retumbante" => 1)
  end

  it "Celebrar Ritual do Jogo do Ano: T$ 10 por PM gasto, sem pagar metade dos PM" do
    ritual = poder("celebrar_ritual")
    expect(ritual.description).to include("exige um gasto de T$ 10 por PM gasto")
    expect(ritual.description).not_to include("metade")
    expect(Array(ritual.effects).map { |e| e["type"] }).not_to include("PM_cost_reduction")
  end

  it "textos na escala do Jogo do Ano" do
    expect(poder("magia_ilimitada").description).to include("Int 4")
    expect(poder("foco_em_magia").description).to start_with("Escolha uma magia que possa lançar.")
    expect(poder("preparar_pocao").description).to include("Ofício (alquimista)")
  end
end
