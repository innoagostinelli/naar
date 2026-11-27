require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "Descuentos incluye los productos en oferta de otras categorías" do
    descuentos = categories(:descuentos)

    assert descuentos.discount?
    assert_includes descuentos.listed_products, products(:blusa_oferta)
    assert_not_includes descuentos.listed_products, products(:remera)
    assert_equal 1, descuentos.active_listed_products_count
    assert descuentos.any_listed_products?
  end

  test "el producto en oferta sigue contando en su categoría real" do
    ropa = categories(:ropa)

    assert_not ropa.discount?
    assert_includes ropa.listed_products, products(:blusa_oferta)
    assert_equal 3, ropa.active_listed_products_count
  end
end
