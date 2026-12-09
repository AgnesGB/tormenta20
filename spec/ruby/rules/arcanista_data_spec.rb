# frozen_string_literal: true

require_relative "../spec_helper"

# Arcanista — Tormenta20 Jogo do Ano, p. 36–39 e Heróis de Arton, p. 54–56.
RSpec.describe "dados do Arcanista" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def nivel(valor) = { "type" => "character_lvl", "sub_type" => "hard", "value" => valor }
  def caminho(id) = { "type" => "caminho_do_arcanista", "sub_type" => "hard", "id" => id }
  def pericia(id) = { "type" => "skill_training", "sub_type" => "hard", "skill" => id }

  let(:arcanista) { Tormenta20::Models::Classe.find_by(id: "arcanista") }

  it "Raio Arcano causa 1d8 de essência por círculo e Raio Poderoso muda os dados para d12" do
    expect(poder("raio_arcano").description).to include("1d8 pontos de dano de essência", "+1d8 para cada círculo")
    expect(poder("raio_arcano").effects).to include(a_hash_including("type" => "active", "damage" => "1d8", "damage_per_circle" => "1d8"))
    expect(poder("raio_poderoso").description).to include("d12", "médio")
  end

  it "Poder Mágico dá +1 PM por nível de arcanista e não é escolhido duas vezes" do
    expect(poder("poder_magico").effects).to eq([{ "type" => "PM_improvement", "value" => 1, "per" => "class_level" }])
    expect(poder("poder_magico").description).not_to include("segunda vez")
  end

  it "Fortalecimento Arcano sobe para +2 com o 4º círculo; Magia Pungente depende de pagar 1 PM" do
    expect(poder("fortalecimento_arcano").effects).to eq([{ "type" => "CD_improvement", "value" => 1, "upgrade" => { "circle" => 4, "value" => 2 } }])
    expect(poder("magia_pungente").effects.first["requirements"]).to be_present
  end

  it "Caldeirão do Bruxo libera poções de até 5º círculo e Arcano de Batalha soma o atributo-chave no dano" do
    expect(poder("caldeirao_do_bruxo").description).to include("até 5º círculo")
    expect(poder("arcano_de_batalha").description).to eq("Quando lança uma magia, você soma seu atributo-chave na rolagem de dano.")
  end

  it "níveis mínimos das heranças e do Mestre em Escola são obrigatórios" do
    expect(hard("heranca_aprimorada")).to eq([caminho("feiticeiro"), nivel(6)])
    expect(hard("heranca_superior")).to include(nivel(11))
    expect(hard("mestre_em_escola")).to include(nivel(8))
  end

  it "poderes de caminho pedem o caminho e o Ofício certo" do
    expect(hard("escriba_arcano")).to eq([caminho("mago"), pericia("oficio_escriba")])
    expect(hard("tinta_do_mago")).to eq([caminho("mago"), pericia("oficio_escriba")])
    expect(hard("caldeirao_do_bruxo")).to eq([caminho("bruxo"), pericia("oficio_alquimista")])
  end

  it "Apoteose Feérica pede a linhagem feérica e Contingência Arcana a magia Runa de Proteção" do
    expect(hard("apoteose_feerica").find { |r| r["type"] == "linhagem" }["value"]).to eq("feerica")
    expect(hard("contingencia_arcana")).to eq([{ "type" => "magia", "sub_type" => "hard", "id" => "runa_de_protecao" }])
  end

  it "os poderes de arcanista do Heróis de Arton existem e estão na lista da classe" do
    herois = %w[
      agrilhoar_os_caidos alquimia_arcana apoteose_celestial apoteose_draconica apoteose_feerica apoteose_rubra
      arcanista_de_linha_de_frente asas_de_sapo contingencia_arcana contramagica_superior especialista_em_invocacoes
      familiar_aprimorado ingrediente_especial magia_performatica memoria_subita o_proprio_sangue raio_dividido
      sifao_de_mana trama_celere transliteracao_impossivel
    ]
    expect(herois - arcanista.powers).to be_empty
    expect(arcanista.powers.reject { |id| poder(id) }).to be_empty
    expect(arcanista.powers.size).to eq(41)
  end
end
