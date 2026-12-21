# ORD-42: Reject orders above available stock

Branch: `feat/ORD-42-stock-check`

## Summary

Customers can order more units than we have. Placing an order must check the product's stock first.

## Acceptance criteria

- AC1: Given a product with stock 2, when POST /orders with quantity 3, then 422 and JSON error "Insufficient stock".
- AC2: Given stock 5, when POST /orders with quantity 1, then 201 and JSON with the order id.

## Out of scope

- Decrementing stock on payment capture (ORD-43).
