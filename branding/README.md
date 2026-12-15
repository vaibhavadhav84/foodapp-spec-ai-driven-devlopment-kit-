# FoodFlow logo

Use [foodflow.png](foodflow.png) as the master for the customer app, business app and admin portal. Keep the white fork centered on an opaque orange square with a clear margin for launcher masks. Use RGB at 1024 × 1024 pixels or larger. The apps apply their own corner radius.

After installing the admin dependencies, run these commands from the repository root to regenerate and verify all sizes.

```sh
npm --prefix foodflow_admin run icons
npm --prefix foodflow_admin run icons -- --check
```

Commit the master and the generated assets together so each app can build independently. Merchant photos and store logos remain separate.
