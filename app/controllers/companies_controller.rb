class CompaniesController < ApplicationController
  def index
    @q = Company.ransack(params[:q])

    # 1. Inicia a consulta (Query)
    #    REMOVEMOS O .includes(:category) DAQUI - ISSO CORRIGE O CRASH
    base_query = @q.result(distinct: true).includes(:phones)

    # 2. Aplica todos os filtros na consulta
    filtered_query = base_query
    filtered_query = filtered_query.with_whatsapp if params[:with_whatsapp] == '1'
    filtered_query = filtered_query.by_city(params[:city]) if params[:city].present?
    filtered_query = filtered_query.by_state(params[:state]) if params[:state].present?
    filtered_query = filtered_query.by_category(params[:category]) if params[:category].present?

    # 3. Pega estatísticas da consulta JÁ FILTRADA (ANTES de paginar)
    #    ISSO CORRIGE O BUG DE CONTAGEM
    @total_count = filtered_query.count
    @whatsapp_count = filtered_query.with_whatsapp.count

    # 4. Pagina a consulta filtrada para mostrar na tela
    @companies = filtered_query.page(params[:page]).per(20)

    respond_to do |format|
      format.html

      # 5. Exporta o CSV usando a consulta FILTRADA (sem paginação)
      #    ISSO CORRIGE O BUG DO CSV
      format.csv { send_data generate_csv(filtered_query), filename: "empresas-#{Date.today}.csv" }
    end
  end

  def show
    @company = Company.find(params[:id])
    # Corrigido: .includes(:company) era desnecessário aqui,
    # pois os telefones já pertencem à @company.
    @phones = @company.phones
  end

  private

  def generate_csv(companies)
    # Este método não precisou de mudanças.
    # O 'company.category' aqui funciona, pois é só um campo de texto.
    require 'csv'

    CSV.generate(headers: true) do |csv|
      csv << ['Nome', 'Categoria', 'Endereço', 'Cidade', 'Estado', 'Telefone', 'WhatsApp', 'Website', 'Avaliação']

      companies.each do |company|
        company.phones.each do |phone|
          csv << [
            company.name,
            company.category,
            company.address,
            company.city,
            company.state,
            phone.formatted_number,
            phone.is_whatsapp? ? 'Sim' : 'Não',
            company.website,
            company.rating
          ]
        end

        # Se não tiver telefones, adiciona linha só com dados da empresa
        if company.phones.empty?
          csv << [
            company.name,
            company.category,
            company.address,
            company.city,
            company.state,
            '',
            '',
            company.website,
            company.rating
          ]
        end
      end
    end
  end
end