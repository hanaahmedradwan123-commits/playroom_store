# Presentation and oral discussion

1. **Project and architecture.** A board-game shop uses Flask and Jinja for interaction, PyMySQL for data access, and InnoDB for persistence. Demo the same product from the storefront and admin inventory.
2. **Business requirements.** Walk through A1–A5 and C1–C5 by placing a purchase, showing its history, and receiving a supplier order.
3. **Chen model.** Point to each rectangle and diamond. Explain the 1:N category relationship, the optional order-to-promo relationship, and why order-to-products is M:N. Use the attribute plates for key and snapshot details.
4. **Schema and normalization.** Derive the four associative relations, including the product and supplier junction. Explain why order_id + product_id is the order line key and why historical sale prices and supplier quotes are stored on their respective lines.
5. **Constraints and validation.** Show a browser range check, a Flask stock rejection, and a direct MySQL CHECK rejection. Explain the separate cross-table rules enforced by triggers.
6. **Checkout and receiving.** Present the lock, write and commit sequence. Show how an error at payment reverses the earlier stock update. Discuss how a second receipt sees the first committed status.
7. **Reports and test evidence.** Demonstrate a settled sale, a stock reorder, the promo report, and the race-test results. Explain why failed or pending payments and cancelled orders cannot increase reported revenue.
8. **Contributions.** Each member describes one specific change they made and explains how another member tested or reviewed it.

## Questions to practice together

- Why are carts and orders separate? Cart quantities may change and carry current prices. Orders record committed events with historical prices. **الـcart بيتغير، لكن الـorder بيفضل محتفظ بسعر وقت الشراء.**
- How do we keep checkout from overselling? Both buyers may add the last item, but row locking serializes the stock check and write. **الـcheckout بيقفل صف المنتج وقت المراجعة والتحديث.**
- Why can a customer own at most one cart? A unique customer foreign key enforces the maximum. Registration creates the cart atomically. **الـUNIQUE بيمنع إن نفس العميل يبقى عنده سلتين.**
- What is the difference between MIN participation and a foreign key? A required FK makes the child's participation total. A successful checkout must still ensure that its parent order has at least one child line. **وجود الـFK لوحده مش بيضمن وجود سطر في الطلب.**
- Where does each stock change happen? Checkout reduces it in Flask's database transaction. Delivery increases it in the MySQL receipt trigger. **الاستلام بيزود المخزون مرة واحدة لما الحالة تتغير.**
- What happens if a promo is renamed? The current code is still linked by promo_id. Orders read the original code and percentage from the snapshot.
- Why is a payment amount stored? It records what was paid at the time of the simulated settlement and allows reconciliation against the calculation.
- Explain the four properties of ACID using one example for each. Start with late rollback for atomicity and the last-unit race for isolation.
