require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "la home lista los productos activos por categoría" do
    get root_path

    assert_response :success
    assert_includes @response.body, products(:remera).name
    assert_includes @response.body, products(:vestido).name
    assert_not_includes @response.body, products(:body_borrador).name
  end
end

class HomeDiscountCategoryTest < ActionDispatch::IntegrationTest
  test "la sección Descuentos muestra los productos en oferta activos" do
    get root_path

    section = css_select("#cat-section-descuentos").first
    assert section, "debería existir la sección Descuentos"
    assert_includes section.text, products(:blusa_oferta).name
    assert_not_includes section.text, products(:falda_oferta_borrador).name
    assert_not_includes section.text, products(:remera).name

    ropa = css_select("#cat-section-ropa").first
    assert_includes ropa.text, products(:blusa_oferta).name
  end
end
