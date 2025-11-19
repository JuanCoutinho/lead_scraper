class SearchesController < ApplicationController
  def index
    @searches = Search.recent.page(params[:page]).per(20)
  end

  def new
    @search = Search.new
    @categories = Category.alphabetical
  end

  def create
    @search = Search.new(search_params)

    if @search.save
      redirect_to search_path(@search), notice: 'Busca iniciada com sucesso! Os resultados aparecerão em breve.'
    else
      @categories = Category.alphabetical
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @search = Search.find(params[:id])
    @companies = Company.where(id: company_ids_from_search)
                        .page(params[:page])
                        .per(20)
  end

  def retry
    @search = Search.find(params[:id])
    
    if @search.can_retry?
      @search.retry!
      redirect_to search_path(@search), notice: 'Busca reenfileirada com sucesso!'
    else
      redirect_to search_path(@search), alert: 'Esta busca não pode ser reexecutada.'
    end
  end

  private

  def search_params
    params.require(:search).permit(:query, :location, :category)
  end

  def company_ids_from_search
    companies = Company.all
    
    companies = companies.where('category ILIKE ?', "%#{@search.category}%") if @search.category.present?
    companies = companies.where('city ILIKE ? OR state ILIKE ?', "%#{@search.location}%", "%#{@search.location}%") if @search.location.present?
    companies = companies.where('name ILIKE ?', "%#{@search.query}%") if @search.query.present?
    companies = companies.where('scraped_at >= ?', @search.created_at - 1.hour)
    
    companies.pluck(:id)
  end
end
