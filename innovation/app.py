import json
import os
import re
import secrets
from functools import wraps
from flask import Flask, render_template_string, request, redirect, url_for, session, jsonify
import oracledb

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY", secrets.token_hex(32))

DB_USER = os.getenv("ORACLE_USER", "SIFA_ADMIN")
DB_PASSWORD = os.getenv("ORACLE_PASSWORD", "")
DB_DSN = os.getenv("ORACLE_DSN", "localhost:1521/GRP_20251SEN191_SIFA_MKT_DB")
ADMIN_PASSCODE = os.getenv("ADMIN_PASSCODE", "")

BASE_STYLE = """
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  :root {
    --bg: #0b1120;
    --surface: #111827;
    --card: #1e293b;
    --border: #334155;
    --text: #f8fafc;
    --muted: #94a3b8;
    --accent: #38bdf8;
    --green: #22c55e;
    --red: #ef4444;
  }
  * { box-sizing: border-box; }
  body {
    margin: 0;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    background: var(--bg);
    color: var(--text);
    line-height: 1.6;
  }
  nav {
    background: var(--surface);
    border-bottom: 1px solid var(--border);
    padding: 14px 20px;
    display: flex;
    flex-wrap: wrap;
    justify-content: space-between;
    align-items: center;
    gap: 10px;
    position: sticky;
    top: 0;
    z-index: 10;
  }
  .brand { font-weight: 700; font-size: 1.05rem; color: var(--accent); text-decoration: none; }
  .nav-links { display: flex; gap: 10px; flex-wrap: wrap; align-items: center; }
  .nav-links a {
    color: var(--text);
    text-decoration: none;
    font-size: 0.92rem;
    padding: 6px 10px;
    border-radius: 6px;
  }
  .nav-links a:hover, .nav-links a.active { background: var(--card); color: var(--accent); }
  .container { max-width: 1100px; margin: 0 auto; padding: 20px 16px 64px; }
  .hero {
    background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
    border: 1px solid var(--border);
    border-radius: 14px;
    padding: 28px 22px;
    margin-bottom: 22px;
  }
  .hero h1 { margin: 0 0 10px; font-size: clamp(1.5rem, 4vw, 2.2rem); line-height: 1.25; }
  .hero p { color: var(--muted); max-width: 720px; margin: 0 0 18px; }
  .btn {
    display: inline-block;
    background: var(--accent);
    color: #0f172a;
    font-weight: 600;
    text-decoration: none;
    padding: 10px 18px;
    border-radius: 8px;
    border: none;
    cursor: pointer;
    font-size: 0.95rem;
  }
  .btn:hover { background: #7dd3fc; }
  .btn-outline {
    background: transparent;
    color: var(--text);
    border: 1px solid var(--border);
  }
  .grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
    gap: 16px;
    margin-bottom: 22px;
  }
  .card {
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 12px;
    padding: 18px;
    margin-bottom: 18px;
  }
  .card h2, .card h3 { margin-top: 0; color: var(--text); }
  .card p { color: var(--muted); margin-bottom: 0; }
  .step-badge {
    display: inline-block;
    background: rgba(56, 189, 248, 0.15);
    color: var(--accent);
    font-weight: 700;
    font-size: 0.8rem;
    padding: 3px 10px;
    border-radius: 999px;
    margin-bottom: 8px;
  }
  .msg {
    padding: 12px 14px;
    border-radius: 8px;
    margin-bottom: 18px;
    background: rgba(56, 189, 248, 0.14);
    border: 1px solid var(--accent);
  }
  .msg.err {
    background: rgba(239, 68, 68, 0.14);
    border-color: var(--red);
  }
  .form-row {
    display: flex;
    flex-wrap: wrap;
    gap: 10px;
    align-items: flex-end;
  }
  .field { display: flex; flex-direction: column; gap: 4px; flex: 1 1 160px; }
  .field label { font-size: 0.85rem; color: var(--muted); }
  .field input {
    background: var(--surface);
    border: 1px solid var(--border);
    color: var(--text);
    padding: 9px 12px;
    border-radius: 8px;
    font-size: 1rem;
  }
  .table-wrap { overflow-x: auto; }
  table { width: 100%; border-collapse: collapse; min-width: 540px; }
  th, td { padding: 10px 12px; border-bottom: 1px solid var(--border); text-align: left; font-size: 0.92rem; }
  th { color: var(--muted); font-weight: 600; background: rgba(15, 23, 42, 0.5); }
  .pill {
    display: inline-block;
    padding: 2px 9px;
    border-radius: 999px;
    font-size: 0.78rem;
    font-weight: 700;
  }
  .pill-open { background: rgba(34, 197, 94, 0.18); color: var(--green); }
  .pill-closed { background: rgba(239, 68, 68, 0.18); color: var(--red); }
  .chart-box { position: relative; height: 290px; width: 100%; }
  .chat-log {
    max-height: 240px;
    overflow-y: auto;
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: 8px;
    padding: 12px;
    margin-bottom: 12px;
    display: flex;
    flex-direction: column;
    gap: 8px;
  }
  .bubble-user {
    align-self: flex-end;
    background: rgba(56, 189, 248, 0.2);
    border: 1px solid var(--accent);
    padding: 8px 12px;
    border-radius: 10px;
    max-width: 85%;
    font-size: 0.92rem;
  }
  .bubble-bot {
    align-self: flex-start;
    background: var(--card);
    border: 1px solid var(--border);
    padding: 8px 12px;
    border-radius: 10px;
    max-width: 90%;
    font-size: 0.92rem;
    white-space: pre-line;
  }
</style>
"""

NAV_HTML = """
<nav>
  <a class="brand" href="{{ url_for('home') }}">Sifa Share Marketplace</a>
  <div class="nav-links">
    <a href="{{ url_for('home') }}" class="{{ 'active' if page == 'home' else '' }}">Home</a>
    <a href="{{ url_for('market') }}" class="{{ 'active' if page == 'market' else '' }}">Live Market & Charts</a>
    {% if session.get('is_admin') %}
      <a href="{{ url_for('audit') }}" class="{{ 'active' if page == 'audit' else '' }}">Audit Log</a>
      <a href="{{ url_for('logout') }}">Logout</a>
    {% else %}
      <a href="{{ url_for('login') }}" class="{{ 'active' if page == 'login' else '' }}">Admin Login</a>
    {% endif %}
  </div>
</nav>
"""

DB_CHAT_WIDGET = """
<div class="card">
  <span class="step-badge">Database-Only Assistant</span>
  <h2>Ask About Database Records</h2>
  <p style="margin-bottom: 12px;">
    Answers strictly from live Oracle tables (<code>SHARE_OFFERINGS</code> and <code>INVESTORS</code>). General questions outside this database are declined.
  </p>
  <div id="dbChatLog" class="chat-log">
    <div class="bubble-bot">Ask me about share offerings, prices, available shares, or an investor wallet (e.g. "list open offerings", "price of OFF-AAL-001", or "investor 1 wallet").</div>
  </div>
  <form id="dbChatForm" class="form-row">
    <div class="field">
      <input id="dbChatInput" type="text" placeholder="Ask about offerings, share price, or investor ID..." required>
    </div>
    <button class="btn" type="submit">Ask DB</button>
  </form>
</div>
<script>
  const chatForm = document.getElementById("dbChatForm");
  const chatInput = document.getElementById("dbChatInput");
  const chatLog = document.getElementById("dbChatLog");

  function addBubble(text, cls) {
    const div = document.createElement("div");
    div.className = cls;
    div.textContent = text;
    chatLog.appendChild(div);
    chatLog.scrollTop = chatLog.scrollHeight;
  }

  chatForm.addEventListener("submit", async (e) => {
    e.preventDefault();
    const q = chatInput.value.trim();
    if (!q) return;
    addBubble(q, "bubble-user");
    chatInput.value = "";
    try {
      const res = await fetch("{{ url_for('api_ask_db') }}", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ question: q })
      });
      const data = await res.json();
      addBubble(data.answer || "No database response.", "bubble-bot");
    } catch (err) {
      addBubble("Could not reach the database assistant.", "bubble-bot");
    }
  });
</script>
"""

HOME_TEMPLATE = """
<!doctype html>
<html lang="en">
<head>
  <title>Local Company Share Marketplace</title>
  """ + BASE_STYLE + """
</head>
<body>
  """ + NAV_HTML + """
  <div class="container">
    <section class="hero">
      <span class="step-badge">Oracle 21c + PL/SQL Powered</span>
      <h1>Invest in Local Growth with Full Transparency</h1>
      <p>
        Welcome to the <strong>Local Company Share Marketplace</strong> (PDB: <code>GRP_20251SEN191_SIFA_MKT_DB</code>).
        Our goal is to connect local businesses raising capital with everyday and institutional investors - backed by
        strict database-enforced rules for wallet safety, share availability, and verifiable transactions.
      </p>
      <a class="btn" href="{{ url_for('market') }}">Explore Live Market & Graphs</a>
    </section>

    <div class="grid">
      <div class="card">
        <span class="step-badge">Our Goal</span>
        <h3>Transparent Local Capital</h3>
        <p>Enable local companies to list verified share offerings while giving investors clear visibility into live prices and remaining share supply.</p>
      </div>
      <div class="card">
        <span class="step-badge">Database Integrity</span>
        <h3>Protected by PL/SQL Rules</h3>
        <p>Every deposit and share action runs through stored procedures, constraints, and triggers that reject negative balances or invalid operations automatically.</p>
      </div>
      <div class="card">
        <span class="step-badge">Accountability</span>
        <h3>Restricted Audit Trail</h3>
        <p>Sensitive balance updates and system events are logged internally for authorized administrators only, keeping public visitor views clean and secure.</p>
      </div>
    </div>

    <div class="card">
      <h2>How the Share Market Works</h2>
      <div class="grid" style="margin-top: 14px; margin-bottom: 0;">
        <div>
          <span class="step-badge">Step 1</span>
          <h3>Companies List Offerings</h3>
          <p>Active companies issue share offerings (e.g., <code>OFF-AAL-001</code>) with a fixed total supply, available shares, and price per share.</p>
        </div>
        <div>
          <span class="step-badge">Step 2</span>
          <h3>Investors Fund Wallets</h3>
          <p>Verified investors top up their digital wallet balance using <code>PRC_TOP_UP_INVESTOR_WALLET</code>, which validates deposit amounts before committing.</p>
        </div>
        <div>
          <span class="step-badge">Step 3</span>
          <h3>Track Live Prices & Supply</h3>
          <p>Investors monitor open vs. closed offerings and market charts in real time before executing share purchases.</p>
        </div>
      </div>
    </div>
  </div>
</body>
</html>
"""

MARKET_TEMPLATE = """
<!doctype html>
<html lang="en">
<head>
  <title>Live Market & Charts - Share Marketplace</title>
  """ + BASE_STYLE + """
  <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>
  """ + NAV_HTML + """
  <div class="container">
    {% if message %}
      <div class="msg {{ 'err' if 'blocked' in message.lower() or 'error' in message.lower() else '' }}">
        <strong>Result:</strong> {{ message }}
      </div>
    {% endif %}

    <div class="grid">
      <div class="card">
        <h2>Share Price by Offering</h2>
        <div class="chart-box">
          <canvas id="priceChart"></canvas>
        </div>
      </div>
      <div class="card">
        <h2>Available vs. Total Shares</h2>
        <div class="chart-box">
          <canvas id="supplyChart"></canvas>
        </div>
      </div>
    </div>

    """ + DB_CHAT_WIDGET + """

    <div class="card">
      <h2>Investor Wallet Top-Up</h2>
      <p style="margin-bottom: 12px;">Calls <code>PRC_TOP_UP_INVESTOR_WALLET</code> in Oracle. Try a negative amount to test database rule enforcement.</p>
      <form class="form-row" method="post" action="{{ url_for('top_up') }}">
        <div class="field">
          <label for="investor_id">Investor ID</label>
          <input id="investor_id" type="number" name="investor_id" placeholder="e.g. 1" required>
        </div>
        <div class="field">
          <label for="amount">Deposit Amount</label>
          <input id="amount" type="number" step="0.01" name="amount" placeholder="e.g. 100.00" required>
        </div>
        <button class="btn" type="submit">Top Up Wallet</button>
        <a class="btn btn-outline" href="{{ url_for('market') }}">Refresh Market</a>
      </form>
    </div>

    <div class="card">
      <h2>Live Share Offerings</h2>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>ID</th>
              <th>Offering Code</th>
              <th>Company ID</th>
              <th>Available / Total</th>
              <th>Price / Share</th>
              <th>Status</th>
            </tr>
          </thead>
          <tbody>
            {% for row in offerings %}
            <tr>
              <td>{{ row[0] }}</td>
              <td><strong>{{ row[1] }}</strong></td>
              <td>{{ row[2] }}</td>
              <td>{{ "{:,}".format(row[3]) }} / {{ "{:,}".format(row[6]) }}</td>
              <td>{{ "%.2f"|format(row[4]) }}</td>
              <td>
                <span class="pill {{ 'pill-open' if row[5] == 'OPEN' else 'pill-closed' }}">
                  {{ row[5] }}
                </span>
              </td>
            </tr>
            {% endfor %}
          </tbody>
        </table>
      </div>
    </div>
  </div>

  <script>
    const labels = {{ chart_labels | safe }};
    const prices = {{ chart_prices | safe }};
    const availShares = {{ chart_avail | safe }};
    const totalShares = {{ chart_total | safe }};

    new Chart(document.getElementById('priceChart'), {
      type: 'line',
      data: {
        labels: labels,
        datasets: [{
          label: 'Price per Share',
          data: prices,
          borderColor: '#38bdf8',
          backgroundColor: 'rgba(56, 189, 248, 0.18)',
          tension: 0.3,
          fill: true
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: { legend: { labels: { color: '#f8fafc' } } },
        scales: {
          x: { ticks: { color: '#94a3b8' }, grid: { color: '#1e293b' } },
          y: { ticks: { color: '#94a3b8' }, grid: { color: '#334155' } }
        }
      }
    });

    new Chart(document.getElementById('supplyChart'), {
      type: 'bar',
      data: {
        labels: labels,
        datasets: [
          {
            label: 'Available Shares',
            data: availShares,
            backgroundColor: '#22c55e'
          },
          {
            label: 'Total Shares',
            data: totalShares,
            backgroundColor: '#475569'
          }
        ]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: { legend: { labels: { color: '#f8fafc' } } },
        scales: {
          x: { ticks: { color: '#94a3b8' }, grid: { color: '#1e293b' } },
          y: { ticks: { color: '#94a3b8' }, grid: { color: '#334155' } }
        }
      }
    });
  </script>
</body>
</html>
"""

LOGIN_TEMPLATE = """
<!doctype html>
<html lang="en">
<head>
  <title>Admin Login - Share Marketplace</title>
  """ + BASE_STYLE + """
</head>
<body>
  """ + NAV_HTML + """
  <div class="container" style="max-width: 460px;">
    {% if error %}
      <div class="msg err"><strong>Access Denied:</strong> {{ error }}</div>
    {% endif %}
    <div class="card">
      <span class="step-badge">Restricted Area</span>
      <h2>Authorized Audit Access</h2>
      <p style="margin-bottom: 14px;">Enter the administrator passcode to inspect database audit trail entries.</p>
      <form method="post">
        <div class="field" style="margin-bottom: 14px;">
          <label for="passcode">Admin Passcode</label>
          <input id="passcode" type="password" name="passcode" required>
        </div>
        <button class="btn" type="submit" style="width: 100%;">Unlock Audit Log</button>
      </form>
    </div>
  </div>
</body>
</html>
"""

AUDIT_TEMPLATE = """
<!doctype html>
<html lang="en">
<head>
  <title>Restricted Audit Log - Share Marketplace</title>
  """ + BASE_STYLE + """
</head>
<body>
  """ + NAV_HTML + """
  <div class="container">
    <div class="card">
      <span class="step-badge">Authorized Admin View</span>
      <h2>Database Audit Log (AUDIT_LOG)</h2>
      <p style="margin-bottom: 14px;">Records captured automatically by PL/SQL triggers such as <code>TRG_INVESTORS_WALLET_AUDIT</code>.</p>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Audit ID</th>
              <th>Investor ID</th>
              <th>Table</th>
              <th>Action</th>
              <th>Key</th>
              <th>Details</th>
            </tr>
          </thead>
          <tbody>
            {% for row in audits %}
            <tr>
              <td>{{ row[0] }}</td>
              <td>{{ row[1] }}</td>
              <td>{{ row[2] }}</td>
              <td><span class="pill pill-open">{{ row[3] }}</span></td>
              <td>{{ row[4] }}</td>
              <td>{{ row[5] }}</td>
            </tr>
            {% endfor %}
          </tbody>
        </table>
      </div>
    </div>
  </div>
</body>
</html>
"""

def get_connection():
    if not DB_PASSWORD:
        raise RuntimeError("Set ORACLE_PASSWORD environment variable before running app.py.")
    return oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)

def admin_required(view_func):
    @wraps(view_func)
    def wrapped(*args, **kwargs):
        if not session.get("is_admin"):
            return redirect(url_for("login"))
        return view_func(*args, **kwargs)
    return wrapped

def answer_from_database(question: str) -> str:
    q = (question or "").strip()
    ql = q.lower()

    if not q:
        return "Please enter a question about share offerings, prices, available shares, or an investor wallet."

    with get_connection() as conn:
        with conn.cursor() as cur:
            code_match = re.search(r"\boff-[a-z0-9-]+\b", ql)
            if code_match:
                code = code_match.group(0).upper()
                cur.execute(
                    """
                    SELECT offering_code, company_id, available_shares, total_shares, price_per_share, offering_status
                      FROM share_offerings
                     WHERE UPPER(offering_code) = :code
                    """,
                    {"code": code},
                )
                row = cur.fetchone()
                if not row:
                    return f"No offering found in database with code {code}."
                return (
                    f"Offering {row[0]} (Company ID {row[1]}): Status {row[5]}, "
                    f"Price {float(row[4]):.2f} per share, Available {int(row[2]):,} of {int(row[3]):,} total shares."
                )

            inv_match = re.search(r"\binvestor(?:\s+id)?\s*#?\s*(\d+)\b", ql)
            if inv_match:
                inv_id = int(inv_match.group(1))
                cur.execute(
                    """
                    SELECT investor_id, full_name, wallet_balance
                      FROM investors
                     WHERE investor_id = :inv_id
                    """,
                    {"inv_id": inv_id},
                )
                row = cur.fetchone()
                if not row:
                    return f"No investor record found in database with ID {inv_id}."
                return f"Investor #{row[0]} ({row[1]}): Wallet balance is {float(row[2]):.2f}."

            if any(k in ql for k in ["offering", "share", "price", "available", "open", "closed", "market", "company"]):
                cur.execute(
                    """
                    SELECT offering_code, available_shares, total_shares, price_per_share, offering_status
                      FROM share_offerings
                     ORDER BY offering_id FETCH FIRST 8 ROWS ONLY
                    """
                )
                rows = cur.fetchall()
                if not rows:
                    return "There are currently no share offerings in the database."
                lines = [
                    f"- {r[0]}: {float(r[3]):.2f}/share | {int(r[1]):,}/{int(r[2]):,} avail | {r[4]}"
                    for r in rows
                ]
                return "Live offerings in database:\n" + "\n".join(lines)

            if "investor" in ql or "wallet" in ql or "balance" in ql:
                cur.execute("SELECT COUNT(*), COALESCE(SUM(wallet_balance), 0) FROM investors")
                cnt, total_bal = cur.fetchone()
                return (
                    f"Database summary: {int(cnt)} registered investors with a combined wallet balance of {float(total_bal):.2f}. "
                    "Ask 'investor <id> wallet' for a specific investor."
                )

    return (
        "I only answer questions using data from this marketplace database "
        "(share offerings, prices, available shares, or investor wallet balances). "
        "General questions outside the database are not supported."
    )

@app.route("/")
def home():
    return render_template_string(HOME_TEMPLATE, page="home")

@app.route("/market")
def market():
    message = request.args.get("msg", "")
    offerings = []
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT offering_id, offering_code, company_id, available_shares,
                           price_per_share, offering_status, total_shares
                      FROM share_offerings
                     ORDER BY offering_id FETCH FIRST 15 ROWS ONLY
                """)
                offerings = cur.fetchall()
    except Exception as exc:
        message = f"Database error: {exc}"

    return render_template_string(
        MARKET_TEMPLATE,
        page="market",
        offerings=offerings,
        message=message,
        chart_labels=json.dumps([r[1] for r in offerings]),
        chart_prices=json.dumps([float(r[4]) for r in offerings]),
        chart_avail=json.dumps([int(r[3]) for r in offerings]),
        chart_total=json.dumps([int(r[6]) for r in offerings]),
    )

@app.post("/api/ask-db")
def api_ask_db():
    payload = request.get_json(silent=True) or {}
    question = payload.get("question", "")
    try:
        answer = answer_from_database(question)
    except Exception as exc:
        answer = f"Database lookup error: {exc}"
    return jsonify({"answer": answer})

@app.post("/top-up")
def top_up():
    investor_id = int(request.form["investor_id"])
    amount = float(request.form["amount"])
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                bal_var = cur.var(oracledb.NUMBER, 0.0)
                cur.callproc("PRC_TOP_UP_INVESTOR_WALLET", [investor_id, amount, bal_var])
            conn.commit()
        msg = f"Wallet updated for investor {investor_id} (+{amount}). New balance: {bal_var.getvalue()}"
    except Exception as exc:
        msg = f"Action blocked/failed by database rule: {exc}"
    return redirect(url_for("market", msg=msg))

@app.route("/login", methods=["GET", "POST"])
def login():
    error = ""
    if request.method == "POST":
        entered = request.form.get("passcode", "")
        if not ADMIN_PASSCODE:
            error = "ADMIN_PASSCODE is not configured on the server."
        elif secrets.compare_digest(entered, ADMIN_PASSCODE):
            session["is_admin"] = True
            return redirect(url_for("audit"))
        else:
            error = "Invalid admin passcode."
    return render_template_string(LOGIN_TEMPLATE, page="login", error=error)

@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("home"))

@app.route("/audit")
@admin_required
def audit():
    audits = []
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT audit_id, investor_id, table_name, action_type, record_key, action_details
                      FROM audit_log
                     ORDER BY audit_id DESC FETCH FIRST 25 ROWS ONLY
                """)
                audits = cur.fetchall()
    except Exception:
        audits = []
    return render_template_string(AUDIT_TEMPLATE, page="audit", audits=audits)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)