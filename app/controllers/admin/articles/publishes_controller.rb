class Admin::Articles::PublishesController < ApplicationController
  layout 'admin'

  before_action :set_article

  def update
    @article.published_at = Time.current unless @article.published_at?
    set_state

    if @article.valid?
      Article.transaction do
        @article.body = @article.build_body(self)
        @article.save!
      end
      set_flash_message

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

  def set_state
    if @article.published_at.future?
      @article.state = 'publish_wait'
    elsif @article.published_at.past?
      @article.state = 'published'
    end
  end

  def set_flash_message
    flash[:notice] = case @article.state
                         when 'publish_wait'
                           '公開待ちにしました'
                         when 'published'
                           '公開しました'
                         end
  end
end
