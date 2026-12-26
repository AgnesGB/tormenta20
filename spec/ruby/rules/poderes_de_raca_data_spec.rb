# frozen_string_literal: true

require_relative "../spec_helper"

# Poderes de raça — Heróis de Arton, p. 84–91 (Tabela 1-22).
RSpec.describe "dados dos poderes de raça" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id, type) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" && r["type"] == type }
  def races(id) = hard(id, "race").flat_map { |r| Array(r["race"]) }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")

  let(:poderes) { Tormenta20::Models::Poder.where(type: "poder_de_raca").to_a }
  let(:racas) { Tormenta20::Models::Raca.pluck(:id) }

  it "são 77 e só os de várias raças não pedem raça" do
    expect(poderes.size).to eq(77)
    expect(poderes.select { |p| races(p.id).empty? }.map(&:id)).to contain_exactly(
      "arma_natural_aprimorada", "arma_natural_habil", "devocao_iluminada", "furia_natural", "tradicao_perdida_aprimorada"
    )
  end

  it "as raças pedidas existem (suraggel vira aggelus e sulfure; moreau pela herança)" do
    fora = poderes.flat_map { |p| races(p.id) }.uniq - racas
    expect(fora).to contain_exactly("moreau_do_lobo", "moreau_da_serpente", "naidora", "nao_humano")
    expect(races("asas_extraplanares")).to eq(%w[aggelus sulfure])
    expect(races("asas_de_aco")).to eq(%w[harpia kallyanach pteros aggelus sulfure])
  end

  it "nível de personagem no formato validado" do
    expect(poderes.flat_map { |p| Array(p.prerequisites).map { |r| r["type"] } }).not_to include("character_level")
    niveis = poderes.to_h { |p| [p.id, hard(p.id, "character_lvl").first&.dig("value")] }.compact
    expect(niveis).to eq("duro_como_aco" => 11, "gavinhas" => 5, "glamour_maior" => 5, "olhar_petrificante" => 9, "quadridestria" => 5)
  end

  it "arma natural de raça, asas, sensibilidade a luz e fúria" do
    %w[arma_natural_aprimorada arma_natural_habil furia_natural].each { |id| expect(hard(id, "natural_weapon").size).to eq(1) }
    expect(hard("asas_de_aco", "feature").first).to include("label" => "Possuir asas")
    expect(hard("devocao_iluminada", "feature").first["id"]).to include("sensibilidade_a_luz")
    expect(hard("devocao_iluminada", "deity_energy").first).to include("energy" => "positiva")
    expect(hard("furia_aterrorizante", "feature").first["id"]).to eq(%w[furia furia_divina])
    expect(hard("furia_natural", "feature").first["id"]).to eq("furia")
    expect(poderes.flat_map { |p| Array(p.prerequisites) }.flat_map { |r| r["type"] == "feature" ? Array(r["id"]) : [] }
                  .reject { |id| poder(id) }).to be_empty
  end

  it "lançar magias: círculo, magias divinas e a habilidade de classe" do
    %w[dupla_conjuracao magia_ofidica].each { |id| expect(hard(id, "magic_circle").first).to include("circle" => 1) }
    expect(hard("exaltacao_do_rejeitado", "magic_circle").first).to include("circle" => 1, "spell_type" => "divina")
    expect(hard("tradicao_perdida", "class_feature").first).to include("id" => "magias")
  end

  it "custos em PM" do
    expect(poderes.to_h { |p| [p.id, pm(p.id)] }.compact).to eq(
      "asas_de_aco" => 1, "asas_extraplanares" => 1, "camuflagem_mimetica" => 2, "cascos_poderosos" => 1, "comandar_aprimorado" => 2,
      "constricao_atroz" => 1, "coro_sibilante" => 1, "duas_cabecas" => 1, "dupla_conjuracao" => 5, "dupla_inteligencia" => 2,
      "escapada_criativa" => 2, "explosao_ossea" => 2, "fragrancia_de_rosas" => 2, "gavinhas" => 1, "logica_gnomica" => 3,
      "manipulacao_esqueletica" => 1, "marrada_poderosa" => 1, "olhar_petrificante" => 3, "programacao_de_combate" => 3,
      "programacao_holistica" => 2, "quadridestria" => 2, "saraivada_florestal" => 2, "soco_foguete" => 1
    )
  end
end
