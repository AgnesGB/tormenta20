# frozen_string_literal: true

require_relative "../spec_helper"

# Heranças de suraggel (Deuses de Arton, p. 36–37).
RSpec.describe "dados das heranças de suraggel de Deuses de Arton" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)

  it "aggelus e sulfure trocam a habilidade própria por uma das 22 heranças" do
    aggelus, sulfure = %w[aggelus sulfure].map { |id| Tormenta20::Models::Raca.find_by(id: id).ability_swap }
    expect([aggelus["replaces"], sulfure["replaces"]]).to eq(%w[luz_sagrada sombras_profanas])
    expect(aggelus["options"].size).to eq(22)
    expect(sulfure["options"]).to eq(aggelus["options"])
    expect(aggelus["options"].map { |id| poder(id)&.type }.uniq).to eq(["habilidade_de_raca"])
  end

  it "Serena: Defesa e resistências +2 só contra quem você não feriu" do
    efeitos = poder("heranca_de_serena").effects
    expect(efeitos["versus_unharmed_opponents"]).to eq("defense" => 2, "saves" => 2)
    expect(efeitos).not_to have_key("defense_bonus")
  end

  it "bônus fixos do livro" do
    expect(poder("heranca_de_kundali").effects).to include("defense_bonus" => 2, "combat_maneuver_bonus" => 2)
    expect(poder("heranca_de_drashantyr").effects).to include("pm_bonus" => 1)
    expect(poder("heranca_de_drashantyr").effects["damage_reduction"].keys.sort).to eq(%w[acido eletricidade fogo frio luz trevas])
    expect(poder("heranca_de_vitalia").effects).to include("hp_bonus_per_tier" => 5, "rest_recovery_step_increase" => 1)
    expect(poder("heranca_de_werra").effects).to include("attack_bonus" => 1)
    expect(poder("heranca_de_odisseia").effects).to include("skill_bonus" => { "iniciativa" => 2, "percepcao" => 2 }, "carrying_capacity_bonus_spaces" => 2)
  end
end
