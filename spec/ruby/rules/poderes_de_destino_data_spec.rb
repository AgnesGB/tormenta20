# frozen_string_literal: true

require_relative "../spec_helper"

# Poderes gerais de destino — Jogo do Ano, p. 129–130; Heróis de Arton, p. 80–81; Ameaças de Arton.
RSpec.describe "dados dos poderes de destino" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")

  let(:poderes) { Tormenta20::Models::Poder.where(type: "poder_destino").to_a }

  it "são 36" do
    expect(poderes.size).to eq(36)
  end

  it "pré-requisitos só nos formatos que a ficha valida" do
    tipos = poderes.flat_map { |p| hard(p.id).map { |r| r["type"] } }.uniq
    expect(tipos).to match_array(%w[attr_value character_lvl skill_training feature chosen_skill_training])
  end

  it "atributos na escala do Jogo do Ano" do
    valores = poderes.flat_map { |p| hard(p.id).select { |r| r["type"] == "attr_value" }.map { |r| r["value"] } }
    expect(valores.max).to eq(3)
    expect(hard("acrobatico").map { |r| [r["attr"], r["value"]] }).to eq([["des", 2]])
    expect(hard("costas_largas").map { |r| [r["attr"], r["value"]] }).to eq([["con", 1], ["for", 1]])
  end

  it "poderes citados como pré-requisito existem" do
    ids = poderes.flat_map { |p| hard(p.id).select { |r| r["type"] == "feature" }.flat_map { |r| Array(r["id"]) } }.uniq
    expect(ids).to match_array(%w[seducao_lasciva ginete foco_em_pericia])
    expect(ids.reject { |id| poder(id) }).to be_empty
  end

  it "nível de personagem e perícias" do
    niveis = poderes.to_h { |p| [p.id, hard(p.id).find { |r| r["type"] == "character_lvl" }&.dig("value")] }.compact
    expect(niveis).to eq("adestrar_montaria" => 7, "ao_sabor_do_destino" => 6, "coracao_de_dragao" => 3, "meditacao_autoafirmativa" => 5,
                         "parceiro" => 5)
    expect(hard("parceiro").first["skill"]).to eq(%w[adestramento diplomacia])
    expect(hard("ventriloquismo").map { |r| r["skill"] }).to eq(%w[atuacao enganacao])
    expect(hard("veneficio").map { |r| r["skill"] }).to eq(["oficio_alquimista"])
    expect(hard("impostor").last).to include("id" => "foco_em_pericia", "skill" => "enganacao")
  end

  it "custos em PM" do
    com_custo = poderes.to_h { |p| [p.id, pm(p.id)] }.compact
    expect(com_custo).to eq("caricias_revigorantes" => 2, "comandar" => 1, "dois_como_um" => 2, "foco_em_pericia" => 1, "impostor" => 2,
                            "pose_assustadora" => 1, "seducao_lasciva" => 3, "sortudo" => 3, "surto_heroico" => 5, "ventriloquismo" => 1)
  end

  it "bônus que dependem da situação não são permanentes" do
    %w[andarilho_urbano lobo_solitario torcida].each do |id|
      efeito = poder(id).effects.find { |e| e["type"] == "defense_improvement" }
      expect(efeito["condition"]).to be_present, id
    end
  end

  it "texto do Jogo do Ano" do
    expect(poder("ao_sabor_do_destino").description).to include("você abre mão de usar itens mágicos", "6º, +2 em uma perícia")
    expect(poder("parceiro").description).to include("parceiro iniciante")
    expect(poder("investigador").description).to eq("Você recebe +2 em Investigação e soma sua Inteligência em Intuição.")
    expect(poder("coracao_de_dragao").effects.map { |e| e["type"] }).to include("PV_improvement", "PM_improvement")
  end
end
