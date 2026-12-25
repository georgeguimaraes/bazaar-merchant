defmodule MerchantWeb.CheckoutTest do
  use MerchantWeb.ConnCase, async: true

  test "a shopper can update and cancel a UCP checkout", %{conn: conn} do
    items = [%{"sku" => "DEMO-001", "quantity" => 1}, %{"sku" => "DEMO-002", "quantity" => 2}]
    params = %{"currency" => "USD", "items" => items}
    created = post(conn, ~p"/ucp/checkout-sessions", params)

    assert %{"id" => id, "status" => "incomplete", "line_items" => [first, second]} =
             json_response(created, 201)

    first_id = first["id"]
    second_id = second["id"]
    refute first_id == second_id

    path = ~p"/ucp/checkout-sessions/#{id}"
    updated = patch(conn, path, %{"line_items" => [second, first]})

    assert %{"line_items" => [%{"id" => ^second_id}, %{"id" => ^first_id}]} =
             json_response(updated, 200)

    canceled = delete(conn, path)
    assert %{"id" => ^id, "status" => "canceled"} = json_response(canceled, 200)
  end
end
