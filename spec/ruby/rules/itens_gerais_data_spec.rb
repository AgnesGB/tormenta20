# frozen_string_literal: true

require_relative "../spec_helper"

# Itens gerais conferidos com as tabelas dos livros: Jogo do Ano (3-6, p. 155–156), Heróis de Arton (3-4, p. 228–229,
# e a tabela de pratos especiais, p. 307), Deuses de Arton (1-3, p. 50) e Ameaças de Arton (3-3, p. 398).
RSpec.describe "dados de itens gerais" do
  # id => [preço em T$, espaços]; nil quando a tabela não dá o valor (serviços por km, itens sem preço).
  itens_do_livro = {
    "abaco" => [45, 1], "abraco_da_noite" => [3, 0], "acido" => [10, 0.5], "acido_concentrado" => [60, 0.5], "afiador_solar" => [100, 1],
    "agua_benta" => [10, 0.5], "agua_benta_concentrada" => [60, 0.5], "alaude_elfico" => [300, 1], "alforje" => [30, 0], "algemas" => [15, 1],
    "algravia" => [3, 0], "ampulheta" => [45, 1], "amuleto_de_khalmyr" => [30, 1], "amuleto_de_nimb" => [30, 1], "analgesico" => [60, 0.5],
    "andrajos_de_aldeao" => [1, 1], "anel_eclesiastico" => [50, 1], "ankh_solar" => [450, 1], "apanhador_de_sonhos" => [40, 1],
    "aparelho_de_cha" => [30, 1], "apito_de_caca" => [6, 1], "armacao_para_mochila" => [50, 0], "armadura_de_montaria_leve" => [600, 2],
    "armadura_de_montaria_pesada" => [3000, 5], "arpeu" => [5, 1], "arreios_namalkahnianos" => [50, 1], "asas_do_texugo" => [200, 2],
    "aspersorio" => [50, 1], "assado_de_carnes" => [60, 0.5], "assado_de_entranhas" => [2, 0], "astrolabio" => [90, 1], "avental_de_forja" => [75, 1],
    "baba_de_troll" => [30, 0.5], "baculo_da_retribuicao" => [200, 1], "baga_celeste_cozida" => [15, 0], "baga_de_fogo" => [30, 0.5],
    "bainha_adornada" => [100, 1], "balao_goblin" => [200, 0], "balinhas" => [60, 0.5], "balsamo_de_drogadora" => [60, 0.5],
    "balsamo_restaurador" => [10, 0.5], "bandana" => [5, 1], "bandoleira_de_pocoes" => [20, 1], "banho_quente" => [10, nil],
    "banquete_de_canceronte" => [36, 0], "banquete_dos_herois" => [150, 0.5], "baralho_marcado" => [15, 1], "barba_queimada" => [45, 0.5],
    "barcaca" => [3000, 0], "barraca" => [10, 1], "batata_valkariana" => [2, 0.5], "beladona" => [1500, 0.5], "bencao_dos_mares" => [4, 0],
    "biga_de_guerra" => [250, 0], "bigode_encerado" => [20, nil], "bolinho_de_jade" => [4, 0], "bolo_de_cenoura" => [4, 0.5],
    "bolo_do_panteao" => [200, 0.5], "bolor_hemorragico" => [60, 0.5], "bolsa_de_po" => [300, 1], "bomba" => [50, 0.5],
    "bomba_de_fumaca" => [15, 0.5], "bombas_de_saber" => [4, 0], "botas_reforcadas" => [20, 1], "bruma_sonolenta" => [150, 0.5],
    "bulette" => [500, 0], "bussola" => [45, 1], "caixa_de_voz" => [50, 1], "cajado_arcano" => [1000, 2], "cajado_de_pastor" => [12, 2],
    "caldo_de_lena" => [3, 0], "calice_consagrado" => [300, 1], "camisa_bufante" => [25, 1], "camisolao" => [12, 1], "canoa" => [70, 0],
    "cao_de_caca" => [150, 0], "capa_com_dragonas" => [50, 1], "capa_esvoacante" => [25, 1], "capa_pesada" => [15, 1], "caparazao" => [75, 1],
    "capivara" => [60, 0], "captador_de_luz" => [450, 1], "carcaca_do_predador_primal" => [150, 1], "carroca" => [150, 0], "carruagem" => [500, 0],
    "casaca_de_apetrechos" => [75, 0], "casaco_longo" => [20, 1], "casamento" => [150, nil], "cavalo" => [75, 0], "cavalo_de_guerra" => [400, 0],
    "cerimonia_religiosa" => [20, nil], "cerveja_deheoni" => [15, 0.5], "cetro_elemental" => [750, 1], "chapeu_arcano" => [50, 1],
    "chapeu_emplumado" => [50, 1], "cicuta" => [60, 0.5], "cinto_de_utilidades" => [50, 1], "citara_heptatonica" => [250, 1],
    "clarim_deheoni" => [150, 1], "coc_au_triz" => [54, 0], "colar_do_suplicante" => [100, 1], "colecao_de_livros" => [75, 1],
    "compasso_mistico" => [600, 1], "comutador" => [300, 1], "condecoracao_militar" => [nil, 1], "conducao" => [nil, nil],
    "contas_de_oracao" => [500, 1], "conversor_alimentador" => [300, 1], "coragem_de_sangue" => [4, 0], "corcel_do_deserto" => [150, 0],
    "corda" => [1, 1], "corda_de_teia" => [100, 1], "cornamusa_de_doherimm" => [750, 2], "corrosivo_mineral" => [150, 0.5], "cosmetico" => [30, 0.5],
    "costela_de_lich" => [300, 1], "cozido_de_pimenta" => [10, 0], "cozido_de_serpe" => [12, 0], "cristal_reflexivo" => [30, 0.5],
    "curandeiro" => [nil, nil], "dedo_de_ente" => [200, 1], "deleite_magico" => [18, 0], "dente_de_dragao" => [45, 0.5],
    "dente_de_wisphago" => [100, 1], "dente_falso" => [300, 0], "diagrama_anatomico" => [75, 1], "dilinio" => [600, 0.5],
    "dirigivel_goblin" => [1200, 0], "dromedario" => [75, 0], "elefante" => [1500, 0], "elixir_do_amor" => [100, 0.5],
    "elixir_quimerico" => [120, 0.5], "elmo_leve" => [15, 1], "elmo_pesado" => [200, 1], "emblema_religioso" => [30, 1], "enfeite_de_elmo" => [15, 1],
    "engenho_de_automacao" => [600, 1], "ensopado_reforcado" => [12, 0.5], "equipamento_de_viagem" => [10, 1], "espelho" => [10, 1],
    "espelho_cirurgico" => [12, 1], "espelho_refletor" => [45, 1], "espera_para_melhorias" => [150, 1], "esporos_de_cogumelo" => [75, 0.5],
    "essencia_abissal" => [150, 0.5], "essencia_de_mana" => [50, 0.5], "essencia_de_sombra" => [100, 0.5], "essencia_fantasmal" => [30, 0.5],
    "estabilizador" => [900, 1], "estabulo" => [0.1, nil], "estadia" => [nil, nil], "estalinho_gury" => [30, 0.5], "estandarte_ferramenta" => [15, 1],
    "estandarte_portatil" => [20, 1], "estetoscopio" => [60, 1], "estimulador_de_sobrecarga" => [750, 1], "estojo_de_disfarces" => [50, 1],
    "estola" => [150, 1], "estrepes" => [5, 1], "estribos" => [60, 1], "estrogonofe" => [18, 0.5], "eter_elemental" => [60, 0.5],
    "extrato_de_gelo_eterno" => [60, 0.5], "extrato_de_oxxdon" => [180, 0.5], "farrapos_de_ermitao" => [1, 1], "favo_de_mel" => [30, 0.5],
    "favor_da_pessoa_amada" => [nil, 1], "ferula" => [100, 1], "figado_de_lagarto_trovao" => [nil, 0.1], "fitilho_consagrado" => [30, 0.5],
    "flauta_convocadora" => [300, 1], "flauta_mistica" => [150, 1], "flauta_sar_allan" => [150, 1], "flor_de_orlyn" => [30, 0.5],
    "fogo_alquimico" => [10, 0.5], "frasco_abissal" => [300, 0.5], "frasco_de_luz" => [30, 0.5], "frasco_purificador" => [100, 1],
    "frescor_de_nimb" => [1, 0], "fruto_da_espada_mae" => [nil, 0.1], "fumaca_onirica" => [150, 0.5], "futomaki" => [12, 0.5],
    "gaita_de_foles" => [500, 1], "garra_feroz" => [60, 1], "garras_do_predador_primal" => [300, 1], "gas_moroso" => [60, 0.5],
    "gatilho_de_corda" => [1500, 1], "gazua" => [5, 1], "gelo_extremo" => [150, 0.5], "gema_de_forca" => [nil, 1], "giroscopio" => [450, 1],
    "gorad_quente" => [18, 0.5], "gorlogg_ensopado" => [6, 0], "gorro_de_ervas" => [75, 1], "gorvela" => [90, 0.5], "granada_redentora" => [60, 0.5],
    "grogue_negro" => [15, 0.5], "grogue_rubro" => [45, 0.5], "habito_monastico" => [30, 1], "habito_sacerdotal" => [30, 1],
    "hidromel_uivante" => [21, 0.5], "hiena" => [220, 0], "incenso" => [12, 0.5], "instrucao_marcial" => [300, nil], "instrumento_musical" => [35, 1],
    "instrumentos_de_oficio" => [30, 1], "isca_putrefata" => [60, 0.5], "jangada" => [60, 0], "jaqueta_de_couro" => [15, 1],
    "javali_do_bosque_enevoado" => [60, 0.5], "joia_do_deserto" => [5, 0], "justos_de_khalmyr" => [2, 0], "justos_virtuosos" => [6, 0],
    "lagrima_petrea" => [30, 0.5], "lampiao" => [7, 1], "lampiao_de_foco" => [15, 1], "lantejoula" => [30, 0.5], "leao" => [800, 0],
    "leque" => [3, 1], "licor_feerico" => [450, 0.5], "ligacao_de_convergencia" => [300, 1], "liquen_lilas" => [30, 0.5],
    "lira_de_casco_de_tartaruga" => [300, 1], "livro_de_metodos_anti_nimb" => [100, 1], "lucidilico" => [30, 0.5], "luneta" => [100, 1],
    "lupa" => [30, 1], "luva_de_falcoaria" => [15, 1], "luva_de_ferro" => [150, 1], "luva_de_pelica" => [5, 1], "luva_magnetica" => [20, 1],
    "macarrao_de_yuvalin" => [6, 0.5], "maleta_de_medicamentos" => [50, 1], "mandala_onirica" => [300, 1], "manjar_da_paz" => [7, 0],
    "manjar_de_sombras" => [20, 0], "manjar_dos_titas" => [150, 0.5], "manopla" => [10, 1], "manto_camuflado" => [12, 1],
    "manto_de_alto_sacerdote" => [100, 1], "manto_do_mantor" => [450, 1], "manto_eclesiastico" => [20, 1], "manto_pesado" => [10, 1],
    "mapa" => [30, 1], "maquiagem_profissional" => [30, nil], "marionetes" => [90, 1], "mascara_bucal" => [3, 1], "mascara_completa" => [15, 1],
    "mascara_de_baile" => [25, 1], "mascara_de_soldador" => [50, 1], "mecanismo_de_mola" => [25, 1], "medalhao_afiado" => [900, 1],
    "medalhao_de_prata" => [750, 1], "mensageiro" => [nil, nil], "mercenario" => [nil, nil], "mochila" => [2, 0], "mochila_de_aventureiro" => [50, 0],
    "mochila_discreta" => [20, 1], "molde_pre_fabricado" => [500, 1], "monoculo" => [50, 1], "musgo_purpura" => [45, 0.5],
    "nevoa_toxica" => [30, 0.5], "noz_saltadora" => [90, 0.5], "oculos_de_aeronauta" => [15, 1], "oleo" => [0.1, 0.5], "oleo_de_baleia" => [30, 0.5],
    "oleo_de_besouro" => [50, 0.5], "omelete_monstruosa" => [3, 0], "opera" => [200, nil], "orbe_cristalino" => [750, 1],
    "organizador_de_pergaminhos" => [25, 1], "ornamento" => [50, 1], "ossos_de_monstro" => [45, 0.5], "ostensorio_santificado" => [750, 1],
    "ouro_de_dragao" => [6, 0], "ovo_de_monstro_frito" => [30, 0.5], "ovos_de_raposa" => [3, 0], "palmar" => [12, 1],
    "pandeiro_das_estradas" => [200, 1], "panfleto_de_aforismos" => [60, 1], "pao_de_queijo" => [10, 0.5], "pao_de_thwor" => [1, 0],
    "patua" => [50, 1], "pavao_celestial" => [150, 0.5], "pe_de_cabra" => [2, 1], "peconha_ancia" => [1800, 0.5], "peconha_comum" => [15, 0.5],
    "peconha_concentrada" => [90, 0.5], "peconha_irritante" => [10, 0.5], "peconha_potente" => [600, 0.5], "pedaco_de_lingua" => [30, 0.5],
    "pedra_de_sombras" => [30, 0.5], "pena_de_anjo" => [30, 0.5], "penas_do_predador_primal" => [100, 1], "peruca" => [20, 1],
    "piercing_de_umbigo" => [50, 1], "pizza" => [6, 0.5], "po_azul" => [150, 0.5], "po_de_cinza" => [5, 0.5], "po_de_cristal" => [30, 0.5],
    "po_de_giz" => [30, 0.5], "po_de_lich" => [3000, 0.5], "po_do_aparecimento" => [30, 0.5], "po_do_desaparecimento" => [100, 0.5],
    "ponei" => [5, 0], "ponei_de_guerra" => [30, 0], "porco_deheoni" => [36, 0.5], "prancheta" => [5, 1], "prato_do_aventureiro" => [1, 0.5],
    "presa_de_hyninn" => [45, 0.5], "presente_da_terra" => [3, 0], "racao_de_viagem" => [0.5, 0.5], "raio_cristalizado" => [150, 0.5],
    "ramo_verdejante" => [45, 0.5], "rede_de_almas" => [600, 1], "refeicao_comum" => [0.3, 0.5], "remontagem_de_portabilidade" => [300, 1],
    "renascer_gentil" => [30, 0], "rinoceronte" => [600, 0], "riso_de_nimb" => [150, 0.5], "robe_mistico" => [50, 1], "rondel" => [150, 1],
    "roupao_elegante" => [150, 1], "rufo" => [25, 1], "saco_de_dormir" => [1, 1], "saco_de_sal" => [45, 0.5], "sacramento" => [50, nil],
    "salada_de_salistick" => [4, 0.5], "salada_elfica" => [4, 0.5], "salada_imperial" => [6, 0.5], "saliva_acida" => [150, 0.5],
    "sandalias" => [9, 1], "santa_granada_de_mao" => [150, 0.5], "sapatos_confortaveis" => [6, 1], "sapatos_de_camurca" => [8, 1],
    "sapatos_de_salto_alto" => [18, 1], "sarau_informativo" => [150, nil], "sashimi" => [60, 0.5], "sashimi_de_kraken" => [60, 0],
    "seiva_necrotica" => [120, 0.5], "seixo_de_ambar" => [30, 0.5], "sela" => [20, 1], "semente_rubra" => [3600, 0.1],
    "sequenciador_de_ativacao" => [600, 1], "servico_magia" => [nil, nil], "sidra_ahleniense" => [45, 0.5], "simbolo_sagrado" => [5, 1],
    "sinete" => [50, 1], "sistema_de_refrigeracao" => [900, 1], "sombreiro" => [10, 1], "sopa_de_cogumelos" => [6, 0.5], "sopa_de_peixe" => [1, 0.5],
    "sufle_rubro" => [3, 0], "supressor_de_seguranca" => [300, 1], "tabardo" => [10, 1], "tambor_das_profundezas" => [80, 1],
    "tamborete_marcial" => [80, 1], "terra_de_cemiterio" => [30, 0.5], "tesouro_de_valkaria" => [2, 0], "texto_sagrado" => [60, 1],
    "tocha" => [0.1, 1], "tomo_de_guerra" => [300, 1], "tomo_do_rancor" => [750, 1], "tomo_hermetico" => [1500, 1], "tonsura" => [3, 0],
    "torta_de_maca" => [2, 0.5], "traje_da_corte" => [100, 1], "traje_de_viajante" => [10, 0], "traje_selako" => [90, 1],
    "transformador_mistico" => [600, 1], "trobo" => [60, 0], "trombeta_do_cruzado" => [100, 1], "trombeta_tapistana" => [300, 1],
    "tunica_do_virtuoso" => [25, 1], "turibulo_ungido" => [100, 1], "urso_pardo" => [300, 0], "vara_de_madeira" => [0.2, 1],
    "varinha_arcana" => [100, 1], "varinha_armamentista" => [600, 1], "vela_eclesiastica" => [60, 0.5], "veleiro" => [10_000, 0],
    "veneno_batraquio" => [30, 0.5], "veste_acolchoada" => [60, 1], "veste_de_seda" => [25, 1], "vinho_elfico" => [90, 0.5],
    "vinho_pruss" => [60, 0.5], "violino_soprano" => [300, 1], "visco_persistente" => [25, 0.5]
  }.freeze

  it "preço e espaços batem com as tabelas dos livros" do
    itens = Tormenta20::Models::Item.all.to_h { |i| [i.id, [i.price&.to_f, i.weight&.to_f]] }
    expect(itens.keys.sort).to eq(itens_do_livro.keys.sort)
    itens_do_livro.each { |id, valores| expect(itens[id]).to eq(valores.map { |v| v&.to_f }), id }
  end

  it "preços com centavos não são arredondados" do
    precos = Tormenta20::Models::Item.where(id: %w[racao_de_viagem refeicao_comum estabulo oleo]).to_h { |i| [i.id, i.price] }
    expect(precos).to eq("racao_de_viagem" => 0.5, "refeicao_comum" => 0.3, "estabulo" => 0.1, "oleo" => 0.1)
  end
end
