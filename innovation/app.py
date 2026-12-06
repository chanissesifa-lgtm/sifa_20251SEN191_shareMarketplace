import os
from flask import Flask, render_template_string, request, redirect, url_for
import oracledb

app = Flask(__name__)

DB_USER = os.getenv("ORACLE_USER", "SIFA_ADMIN")
DB_PASSWORD = os.getenv("ORACLE_PASSWORD", "<your_password>")
DB_DSN = os.getenv("ORACLE_DSN", "localhost:1521/GRP_20251SEN191_SIFA_MKT_DB")

HTML_TEMPLATE = """
<!doctype html>
<html>
<head>
  <title>Share Marketplace - Phase VII Innovation</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 24px; background: #f7f9fc; color: #1f2937; }
    h1, h2 { color: #0f172a; }
    .card { background: #fff; padding: 16px; border-radius: 8px; margin-bottom: 18px; box-shadow: 0 1px 3px rgba(0,0,0,0.08); }
    table { width: 100%; border-collapse: collapse; margin-top: 8px; }
    th, td { border: 1px solid #e5e7eb; padding: 8px; text-align: left; font-size: 14px; }
    th { background: #f1f5f9; }
    .msg { padding: 10px; border-radius: 6px; background: #eef2ff; margin-bottom: 14px; }
    input, select, button { padding: 6px 10px; margin-right: 6px; }
  </style>
</head>
<body>
  <h1>Local Company Share Marketplace (PDB: GRP_20251SEN191_SIFA_MKT_DB)</h1>
  {% if message %}<div class="msg"><strong>Result:</strong> {{ message }}</div>{% endif %}

  <div class="card">
    <h2>Top Up Investor Wallet (Calls PRC_TOP_UP_INVESTOR_WALLET)</h2>
    <form method="post" action="{{ url_for('top_up') }}">
      <label>Investor ID:</label>
      <input type="number" name="investor_id" required>
      <label>Amount:</label>
      <input type="number" step="0.01" name="amount" required>
      <button type="submit">Top Up</button>
    </form>
  </div>

  <div class="card">
    <h2>Open Share Offerings</h2>
    <table>
      <tr><th>Offering ID</th><th>Code</th><th>Company ID</th><th>Available Shares</th><th>Price</th><th>Status</th></tr>
      {% for row in offerings %}
      <tr>
        <td>{{ row[0] }}</td><td>{{ row[1] }}</td><td>{{ row[2] }}</td>
        <td>{{ row[3] }}</td><td>{{ row[4] }}</td><td>{{ row[5] }}</td>
      </tr>
      {% endfor %}
    </table>
  </div>

  <div class="card">
    <h2>Recent Audit Log Entries</h2>
    <table>
      <tr><th>Audit ID</th><th>Investor ID</th><th>Table</th><th>Action</th><th>Key</th><th>Details</th></tr>
      {% for row in audits %}
      <tr>
        <td>{{ row[0] }}</td><td>{{ row[1] }}</td><td>{{ row[2] }}</td>
        <td>{{ row[3] }}</td><td>{{ row[4] }}</td><td>{{ row[5] }}</td>
      </tr>
      {% endfor %}
    </table>
  </div>
</body>
</html>
"""

def get_connection():
    if DB_PASSWORD == "<your_password>":
        raise RuntimeError("Set ORACLE_PASSWORD environment variable before running app.py.")
    return oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)

@app.route("/")
def index():
    message = request.args.get("msg", "")
    offerings = []
    audits = []
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT offering_id, offering_code, company_id, available_shares, share_price, offering_status
                      FROM share_offerings
                     ORDER BY offering_id FETCH FIRST 15 ROWS ONLY
                """)
                offerings = cur.fetchall()

                cur.execute("""
                    SELECT audit_id, investor_id, table_name, action_type, record_key, action_details
                      FROM audit_log
                     ORDER BY audit_id DESC FETCH FIRST 15 ROWS ONLY
                """)
                audits = cur.fetchall()
    except Exception as exc:
        message = f"Database error: {exc}"
    return render_template_string(HTML_TEMPLATE, offerings=offerings, audits=audits, message=message)

@app.post("/top-up")
def top_up():
    investor_id = int(request.form["investor_id"])
    amount = float(request.form["amount"])
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("PRC_TOP_UP_INVESTOR_WALLET", [investor_id, amount])
            conn.commit()
        msg = f"Wallet updated for investor {investor_id} (+{amount})."
    except Exception as exc:
        msg = f"Action blocked/failed by database rule: {exc}"
    return redirect(url_for("index", msg=msg))

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=False)
