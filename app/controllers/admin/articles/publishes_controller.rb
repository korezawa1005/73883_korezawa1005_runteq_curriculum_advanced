class Admin::Articles::PublishesController < ApplicationController
  layout 'admin'

  before_action :set_article

  def update
    @article.published_at = Time.current unless @article.published_at?
    is_future = @article.published_at.future?
    is_past = @article.published_at.past?

    if is_future
      @article.state = 'publish_wait'
    elsif is_past
      @article.state = 'published'
    end

    if @article.valid?
      Article.transaction do
        @article.body = @article.build_body(self)
        @article.save!
      end
      flash[:notice] =
        case @article.state
        when 'publish_wait'
          '公開待ちにしました'
        when 'published'
          '公開しました'
        end

      redirect_to edit_admin_article_path(@article.uuid)
    else
      flash.now[:alert] = 'エラーがあります。確認してください。'

      @article.state = @article.state_was if @article.state_changed?
      render 'admin/articles/edit'
    end
  end

  private

  def set_article
    @article = Article.find_by!(uuid: params[:article_uuid])
  end
end
