# frozen_string_literal: true

require_relative "../spec_helper"

# Raças do Heróis de Arton, p. 8–17.
RSpec.describe "dados das raças do Heróis de Arton" do
  def raca(id) = Tormenta20::Models::Raca.find_by(id: id)
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)

  # [atributos fixos, atributos à escolha, deslocamento, tamanho, habilidades]
  livro = {
    "eiradaan" => [{ "sabedoria" => 2, "carisma" => 1, "forca" => -1 }, nil, 9, "médio",
                   %w[essencia_ferica magia_instintiva sentidos_misticos cancao_da_melancolia]],
    "galokk" => [{ "forca" => 1, "constituicao" => 1, "carisma" => -1 }, 1, 9, "grande", %w[forca_dos_titas meio_gigante infancia_entre_os_pequenos]],
    "meio_elfo" => [{ "inteligencia" => 1 }, 2, 9, "médio", %w[ambicao_herdada entre_dois_mundos sangue_elfico]],
    "satiro" => [{ "carisma" => 2, "destreza" => 1, "sabedoria" => -1 }, nil, 12, "médio", %w[festeiro_ferico instrumentista_magico marrada pernas_caprinas]],
    "duende" => [{}, 2, 9, "médio", %w[aversao_a_ferro_duende aversao_a_sinos_duende tabu_de_duende]]
  }

  livro.each do |id, (atributos, escolhas, deslocamento, tamanho, habilidades)|
    it "#{id}: atributos, deslocamento, tamanho e habilidades" do
      r = raca(id)
      expect(r.attribute_bonuses).to eq(atributos)
      expect(r.chosen_attribute_bonus&.dig("count")).to eq(escolhas)
      expect([r.movement, r.size]).to eq([deslocamento, tamanho])
      expect(r.racial_abilities).to match_array(habilidades)
      expect(habilidades.reject { |h| poder(h) }).to be_empty
    end
  end

  it "meio-elfo não escolhe Constituição" do
    expect(raca("meio_elfo").chosen_attribute_bonus["exclude"]).to eq(["constituicao"])
  end

  it "duende: três presentes de uma lista de doze, e as habilidades da natureza vegetal" do
    r = raca("duende")
    expect([r.chosen_abilities_amount, r.available_chosen_abilities.size]).to eq([3, 12])
    expect(r.available_chosen_abilities.reject { |h| poder(h) }).to be_empty
    expect(%w[natureza_vegetal_duende florescer_ferico_duende].map { |h| poder(h)&.name }).to eq(["Natureza Vegetal", "Florescer Feérico"])
  end
end
