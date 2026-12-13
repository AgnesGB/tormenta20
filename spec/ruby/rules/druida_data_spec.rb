# frozen_string_literal: true

require_relative "../spec_helper"

# Druida — Tormenta20 Jogo do Ano, p. 60–63 e Heróis de Arton, p. 66–67.
RSpec.describe "dados do Druida" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def nivel(valor) = { "type" => "character_lvl", "sub_type" => "hard", "value" => valor }
  def requer(id) = { "type" => "feature", "sub_type" => "hard", "id" => id }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")

  let(:druida) { Tormenta20::Models::Classe.find_by(id: "druida") }

  it "a habilidade do 1º nível chama Devoto Fiel" do
    expect(poder("devoto_druida").name).to eq("Devoto Fiel")
  end

  it "lista os 22 poderes do Jogo do Ano e os 22 do Heróis de Arton, todos existentes" do
    expect(druida.powers.size).to eq(44)
    expect(druida.powers).to include("forma_selvagem_aprimorada", "forma_selvagem_superior", "xama_mistico", "orador_dos_elementos")
    expect(druida.powers).not_to include("companheiro_animal_adicional")
    expect(druida.powers.reject { |id| poder(id) }).to be_empty
  end

  it "Forma Selvagem custa 3 PM e ação completa; aprimorada 6 PM no 6º nível e superior 10 PM no 12º" do
    expect(pm("forma_selvagem")).to eq(3)
    expect(poder("forma_selvagem").costs).to include("type" => "acao_completa")
    expect(pm("forma_selvagem_aprimorada")).to eq(6)
    expect(hard("forma_selvagem_aprimorada")).to contain_exactly(requer("forma_selvagem"), nivel(6))
    expect(pm("forma_selvagem_superior")).to eq(10)
    expect(hard("forma_selvagem_superior")).to contain_exactly(requer("forma_selvagem_aprimorada"), nivel(12))
  end

  it "pré-requisitos dos poderes ligados à Forma Selvagem e ao Companheiro Animal" do
    expect(hard("forma_primal")).to eq([nivel(18)])
    expect(hard("magia_natural")).to eq([requer("forma_selvagem")])
    expect(hard("presas_afiadas")).to be_empty
    expect(hard("forca_dos_penhascos")).to eq([nivel(4)])
    expect(hard("companheiro_animal_aprimorado")).to include(nivel(6))
    expect(hard("companheiro_animal_druida")).to contain_exactly(
      { "type" => "attr_value", "sub_type" => "hard", "attr" => "car", "value" => 1 },
      { "type" => "skill_training", "sub_type" => "hard", "skill" => "adestramento" }
    )
  end

  it "Companheiro Animal e Segredos da Natureza podem ser escolhidos mais de uma vez" do
    %w[companheiro_animal_druida segredos_da_natureza].each do |id|
      expect(poder(id).description).to include("quantas vezes quiser")
    end
  end

  it "custos: Espírito dos Equinócios 4 PM; Força dos Penhascos sem custo fixo; Aspectos do Outono e do Verão 1 PM" do
    expect(pm("espirito_dos_equinocios")).to eq(4)
    expect(pm("forca_dos_penhascos")).to be_nil
    expect(pm("aspecto_do_outono")).to eq(1)
    expect(pm("aspecto_do_verao")).to eq(1)
  end

  it "Aspectos ensinam uma magia das escolas do poder; o do Inverno dá redução de frio 5" do
    escolas = { "aspecto_da_primavera" => %w[encan ilus], "aspecto_do_inverno" => %w[conv evoc],
                "aspecto_do_outono" => %w[necro], "aspecto_do_verao" => %w[trans] }
    escolas.each do |id, lista|
      expect(poder(id).effects).to include(a_hash_including("type" => "learn_magic", "value" => 1, "schools" => lista))
    end
    expect(poder("aspecto_do_inverno").effects).to include("type" => "damage_reduction", "damage_type" => "frio", "value" => 5)
    expect(poder("aspecto_do_verao").effects).not_to include(a_hash_including("type" => "skill_improvement"))
  end

  it "Segredos da Natureza ensina duas magias; Força dos Penhascos dá +2 em Fortitude" do
    expect(poder("segredos_da_natureza").effects).to include(a_hash_including("type" => "learn_magic", "value" => 2))
    expect(poder("forca_dos_penhascos").effects).to include(a_hash_including("type" => "skill_improvement", "skill" => "fortitude", "value" => 2))
  end

  it "Xamã Místico: +1 PM por nível, +1 na CD, escola adicional e não convive com Forma Selvagem" do
    expect(poder("xama_mistico").effects).to include(
      { "type" => "PM_improvement", "value" => 1, "per" => "class_level" }, { "type" => "CD_improvement", "value" => 1 },
      a_hash_including("type" => "learn_magic_school")
    )
    expect(hard("xama_mistico")).to include(a_hash_including("type" => "feature_absent", "id" => "forma_selvagem"))
  end

  it "Coração da Selva aumenta a CD e a perda de vida dos venenos, sem bônus de perícia" do
    efeitos = poder("coracao_da_selva").effects
    expect(efeitos).to include(a_hash_including("type" => "CD_improvement", "value" => 2, "target" => "efeitos_de_veneno"))
    expect(efeitos).not_to include(a_hash_including("type" => "skill_improvement"))
  end
end
