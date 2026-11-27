class HomeController < ApplicationController
  def index
    @nuevos     = Product.active.nuevo.order(:position).limit(8).with_card_data
    active_products = Product.active.order(:position).with_card_data.to_a
    @products_by_category = active_products.group_by(&:category_id)

    # "Descuentos" suma los productos en oferta de todas las categorías
    # (siguen apareciendo también en la suya).
    if (discount = Category.find_by(slug: Category::DISCOUNT_SLUG))
      @products_by_category[discount.id] =
        active_products.select { |p| p.category_id == discount.id || p.oferta? }
    end

    @categories = Category.where(id: @products_by_category.reject { |_, items| items.empty? }.keys)
                          .order(:position)
                          .includes(image_attachment: :blob)
    @reels      = Reel.all
    @faqs       = Faq.all
    @homepage_setting = HomepageSetting.instance
    @banner_setting   = BannerSetting.instance
  end
end
