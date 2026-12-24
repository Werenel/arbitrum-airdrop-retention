"""Stage 6: build the Tableau workbook (tableau/arbitrum_airdrop.twbx) from data/tableau/."""
import tempfile
import zipfile
from pathlib import Path
from xml.dom.minidom import parseString
from xml.sax.saxutils import escape

import pandas as pd
from tableauhyperapi import (Connection, CreateMode, HyperProcess, Inserter, NOT_NULLABLE, SqlType,
                             TableDefinition, TableName, Telemetry)

ROOT = Path(__file__).resolve().parent.parent
SRC, OUT = ROOT / "data/tableau", ROOT / "tableau/arbitrum_airdrop.twbx"
DARK, MID, LIGHT, INK, MUTED = "#2a5783", "#4e79a7", "#7fbde4", "#333333", "#666666"
q = lambda s: escape(str(s), {"'": "&apos;", '"': "&quot;"})

kpi = pd.read_csv(SRC / "kpi.csv").set_index("kpi_order").value
cards = pd.DataFrame([
    [1, "Active in month 4", f"{kpi[2]:.0%}", f"small reward; {kpi[3]:.0%} without one"],
    [2, "Plausible effect", f"{kpi[4]:.0f}–{kpi[5]:.0f} pp", "extra active addresses, estimated"],
    [3, "Airdrop value", f"${kpi[6] / 1e9:.2f}B", "ARB at the price of the claim day"],
    [4, "Returned in fees", f"{kpi[7]:.0%}", "claimers' fees, Mar–Dec 2023"],
    [5, "Cost per extra kept address", f"${kpi[8] / 1e3:.1f}K–{kpi[9] / 1e3:.1f}K", "rewards of 625–875 ARB"],
], columns=["card_order", "card", "value_text", "note"])
cards.to_csv(SRC / "kpi_cards.csv", index=False)

PCT, USD = "p0%", 'c"$"#,##0,,"M"'
# name -> (file, [(column, datatype, default format)])
SOURCES = {
    "cards": ("kpi_cards.csv", [("card_order", "integer", ""), ("card", "string", ""), ("value_text", "string", ""), ("note", "string", "")]),
    "weekly": ("weekly_activity.csv", [("week", "date", ""), ("address_group", "string", ""), ("active_share", "real", PCT)]),
    "matrix": ("retention_matrix.csv", [("weeks_active_before", "string", ""), ("active_weeks_before_4", "integer", ""), ("reward_size", "string", ""),
                                        ("reward_order", "integer", ""), ("claimers", "integer", "n#,##0"), ("retained", "integer", "n#,##0"), ("retention", "real", PCT)]),
    "cost": ("cost_vs_fees.csv", [("item_order", "integer", ""), ("item", "string", ""), ("usd", "real", USD)]),
    "farms": ("farm_signs.csv", [("sign_order", "integer", ""), ("farm_sign", "string", ""), ("claimers", "integer", "n#,##0"),
                                 ("share_of_claimers", "real", "p0.0%"), ("retention", "real", PCT), ("reward_usd", "real", USD)]),
}
CAPTION = {"week": "Week", "address_group": "Group", "active_share": "Active share", "weeks_active_before": "Active weeks before the claim",
           "reward_size": "Reward size", "claimers": "Claimers", "retention": "Active in month 4", "usd": "Value", "item": "Item",
           "farm_sign": "Farm sign", "share_of_claimers": "Share of claimers", "reward_usd": "Value of tokens"}
ds = lambda s: f"federated.{s}"


def column(name, dt, fmt):
    measure = dt in ("real", "integer")
    a = f" caption='{q(CAPTION[name])}'" if name in CAPTION else ""
    f = f" default-format='{q(fmt)}'" if fmt else ""
    t = "quantitative" if measure else ("ordinal" if dt == "date" else "nominal")
    return f"<column{a} datatype='{dt}'{f} name='[{name}]' role='{'measure' if measure else 'dimension'}' type='{t}' />"


def instance(name, kind):
    d, p, t = {"dim": ("None", "none", "nominal"), "date": ("None", "none", "quantitative"), "sum": ("Sum", "sum", "quantitative")}[kind]
    key = {"dim": "nk", "date": "qk", "sum": "qk"}[kind]
    return f"<column-instance column='[{name}]' derivation='{d}' name='[{p}:{name}:{key}]' pivot='key' type='{t}' />"


ref = lambda s, name, kind: f"[{ds(s)}].[{'sum' if kind == 'sum' else 'none'}:{name}:{'nk' if kind == 'dim' else 'qk'}]"


def datasource(s):
    file, cols = SOURCES[s]
    rel = "".join(f"<column datatype='{dt}' name='{n}' ordinal='{i}' />" for i, (n, dt, _) in enumerate(cols))
    style = inst = ""
    extract = (f"<extract count='-1' enabled='true' units='records'><connection access_mode='readonly' authentication='auth-none' "
               f"author-locale='en_US' class='hyper' dbname='Data/Extracts/{s}.hyper' default-settings='yes' schema='Extract' sslmode='' "
               "tablename='Extract' username='tableau_internal_user'><relation name='Extract' table='[Extract].[Extract]' type='table' />"
               "</connection></extract>")
    if s == "weekly":
        inst = instance("address_group", "dim")
        style = f"""<style><style-rule element='mark'><encoding attr='color' field='[none:address_group:nk]' type='palette'>
<map to='{DARK}'><bucket>&quot;Got 625-875 ARB&quot;</bucket></map><map to='{LIGHT}'><bucket>&quot;Similar addresses, no reward&quot;</bucket></map></encoding></style-rule></style>"""
    return f"""<datasource caption='{file[:-4]}' inline='true' name='{ds(s)}' version='18.1'>
<connection class='federated'><named-connections><named-connection caption='{file[:-4]}' name='textscan.{s}'>
<connection class='textscan' directory='Data/tableau' filename='{file}' password='' server='' /></named-connection></named-connections>
<relation connection='textscan.{s}' name='{file}' table='[{file[:-4]}#csv]' type='table'>
<columns character-set='UTF-8' header='yes' locale='en_US' separator=','>{rel}</columns></relation></connection>
<aliases enabled='yes' />{''.join(column(*c) for c in cols)}{inst}{extract}{style}</datasource>"""


def title(text, sub):
    return (f"<layout-options><title><formatted-text><run fontalignment='1' fontcolor='{INK}' fontsize='13'>{q(text)}</run><run fontalignment='1'>Æ&#10;</run>"
            f"<run fontalignment='1' fontcolor='{MUTED}' fontsize='9'>{q(sub)}</run></formatted-text></title></layout-options>")


def worksheet(name, s, head, used, rows, cols, mark, enc="", sort="", pane="", table="", label="", line="", flt="", slices=""):
    cols_xml = "".join(column(*c) for c in SOURCES[s][1] if c[0] in {u[0] for u in used})
    inst = "".join(instance(*u) for u in used)
    lab = f"<customized-label><formatted-text>{label}</formatted-text></customized-label>" if label else ""
    return f"""<worksheet name='{name}'>{head}<table><view>
<datasources><datasource caption='{SOURCES[s][0][:-4]}' name='{ds(s)}' /></datasources>
<datasource-dependencies datasource='{ds(s)}'>{cols_xml}{inst}</datasource-dependencies>{flt}{sort}{slices}<aggregation value='true' /></view>
<style>{table}<style-rule element='gridline'><format attr='stroke-color' value='#eeeeee' /></style-rule>
<style-rule element='zeroline'><format attr='stroke-size' value='0' /><format attr='line-visibility' value='off' /></style-rule>
<style-rule element='table-div'><format attr='line-visibility' scope='rows' value='off' /><format attr='line-visibility' scope='cols' value='off' /></style-rule></style>
<panes><pane selection-relaxation-option='selection-relaxation-allow'><view><breakdown value='auto' /></view><mark class='{mark}' />
<encodings>{enc}</encodings>{line}{lab}<style>{pane}</style></pane></panes><rows>{rows}</rows><cols>{cols}</cols></table></worksheet>"""


labels = "<style-rule element='mark'><format attr='mark-labels-show' value='true' /><format attr='mark-labels-cull' value='false' />{}</style-rule>"
no_axis = lambda s, f: f"<style-rule element='axis'><format attr='display' class='0' field='{ref(s, f, 'sum')}' scope='cols' value='false' /></style-rule>"
no_title = lambda s, f, kind, scope: f"<style-rule element='axis'><format attr='title' class='0' field='{ref(s, f, kind)}' scope='{scope}' value='' /></style-rule>"
no_field_label = "<style-rule element='worksheet'><format attr='display-field-labels' scope='rows' value='false' /><format attr='display-field-labels' scope='cols' value='false' /></style-rule>"
sort = lambda s, col, by, d: f"<sort class='computed' column='{ref(s, col, 'dim')}' direction='{d}' using='{ref(s, by, 'sum')}' />"
run = lambda text, size, color, bold="": f"<run{bold} fontalignment='1' fontcolor='{color}' fontsize='{size}'>{text}</run>"
field = lambda n: "&lt;" + ref("cards", n, "dim") + "&gt;"
NL = "<run fontalignment='1'>Æ&#10;</run>"



def kpi_sheet(card):
    """One sheet per key figure, so that a phone can stack them."""
    f = ref("cards", "card", "dim")
    return worksheet(
        "KPI " + card, "cards", "", [("card", "dim"), ("value_text", "dim"), ("note", "dim")], "", "", "Text",
        "".join(f"<text column='{ref('cards', c, 'dim')}' />" for c in ("card", "value_text", "note")),
        pane=labels.format(""), flt=f"<filter class='categorical' column='{f}'><groupfilter function='member' level='[none:card:nk]' member='{q(chr(34) + card + chr(34))}' /></filter>",
        slices=f"<slices><column>{f}</column></slices>",
        label=run(field("card"), 10, INK) + NL + run(field("value_text"), 20, DARK, " bold='true'") + NL + run(field("note"), 8, MUTED))


SHEETS = [
    *[kpi_sheet(c) for c in cards.card],
    worksheet("Weekly activity", "weekly", title("Weekly Activity of Rewarded and Similar Addresses", "Share of addresses active each week. The April peak is the AIDOGE airdrop, open to ARB recipients"),
              [("week", "date"), ("address_group", "dim"), ("active_share", "sum")], ref("weekly", "active_share", "sum"), ref("weekly", "week", "date"), "Line",
              f"<color column='{ref('weekly', 'address_group', 'dim')}' />", pane="<style-rule element='mark'><format attr='size' value='1.2' /></style-rule>",
              table=no_title("weekly", "week", "date", "cols") + no_title("weekly", "active_share", "sum", "rows"),
              line=f"<reference-line axis-column='{ref('weekly', 'week', 'date')}' enable-instant-analytics='true' formula='constant' id='refline0' "
                   f"label='Claim week' label-type='custom' scope='per-pane' value='#2023-03-20#' value-column='{ref('weekly', 'week', 'date')}' z-order='1' />"),
    worksheet("Retention matrix", "matrix", title("Retention by Earlier Activity", "Active in month 4, by reward in ARB (columns) and active weeks in the 4 weeks before the claim (rows)"),
              [("weeks_active_before", "dim"), ("active_weeks_before_4", "sum"), ("reward_size", "dim"), ("reward_order", "sum"), ("retention", "sum"), ("claimers", "sum")],
              ref("matrix", "weeks_active_before", "dim"), ref("matrix", "reward_size", "dim"), "Square",
              f"<color column='{ref('matrix', 'retention', 'sum')}' /><text column='{ref('matrix', 'retention', 'sum')}' /><tooltip column='{ref('matrix', 'claimers', 'sum')}' />",
              sort("matrix", "weeks_active_before", "active_weeks_before_4", "DESC") + sort("matrix", "reward_size", "reward_order", "ASC"),
              labels.format("") + "<style-rule element='cell'><format attr='text-align' value='center' /></style-rule>",
              no_field_label + "<style-rule element='label'><format attr='font-weight' value='normal' /><format attr='font-size' value='8' /></style-rule>" + f"<style-rule element='mark'><encoding attr='color' field='{ref('matrix', 'retention', 'sum')}' palette='blue_10_0' type='interpolated' /></style-rule>"),
    worksheet("Cost and fees", "cost", title("Airdrop Value and Fees", "Fees from 20 March to 31 December 2023"),
              [("item_order", "sum"), ("item", "dim"), ("usd", "sum")], ref("cost", "item", "dim"), ref("cost", "usd", "sum"), "Bar",
              f"<text column='{ref('cost', 'usd', 'sum')}' />", sort("cost", "item", "item_order", "ASC"),
              labels.format(f"<format attr='mark-color' value='{MID}' />"), no_field_label + no_axis("cost", "usd")),
    worksheet("Farm signs", "farms", title("Retention by Farm Sign", "Active in month 4. 12% of claimers have at least one sign"),
              [("sign_order", "sum"), ("farm_sign", "dim"), ("retention", "sum"), ("claimers", "sum"), ("share_of_claimers", "sum")], ref("farms", "farm_sign", "dim"), ref("farms", "retention", "sum"), "Bar",
              f"<text column='{ref('farms', 'retention', 'sum')}' /><tooltip column='{ref('farms', 'claimers', 'sum')}' /><tooltip column='{ref('farms', 'share_of_claimers', 'sum')}' />",
              sort("farms", "farm_sign", "retention", "DESC"), labels.format(f"<format attr='mark-color' value='{MID}' />"), no_field_label + no_axis("farms", "retention")),
]
KPIS = ["KPI " + c for c in cards.card]
NAMES = [*KPIS, "Weekly activity", "Retention matrix", "Cost and fees", "Farm signs"]
W, H = 1200, 1000


def zone(i, x, y, w, h, extra="", body="", page=(W, H)):
    return (f"<zone h='{round(h / page[1] * 1e5)}' id='{i}' {extra} w='{round(w / page[0] * 1e5)}' x='{round(x / page[0] * 1e5)}' y='{round(y / page[1] * 1e5)}'>{body}"
            "<zone-style><format attr='border-style' value='none' /><format attr='margin' value='6' /></zone-style></zone>")


def text(*runs):
    return "<formatted-text>" + NL.join(runs) + "</formatted-text>"


TXT = "forceUpdate='true' type-v2='text'"
SOURCE = "Data: BigQuery public Arbitrum One dataset, Binance daily prices. Bohdan Chopovskyi"
LIMIT = "Similar addresses are matched on activity before the announcement. This is not a randomised test, and an address is not a person."
# id: (zone attributes, content); the same ids are used in the phone layout
ITEMS = {
    3: (TXT, text(run("Did the Arbitrum Airdrop Pay Off?", 20, INK))),
    4: (TXT, text(run("The March 2023 token airdrop as a bonus campaign: who stayed, and did it pay back?", 11, MUTED))),
    6: ("name='Weekly activity'", ""),
    7: (f"name='Weekly activity' pane-specification-id='0' param='{ref('weekly', 'address_group', 'dim')}' type-v2='color' show-title='false'", ""),
    8: ("name='Retention matrix'", ""), 9: ("name='Cost and fees'", ""), 10: ("name='Farm signs'", ""),
    11: (TXT, text(run(LIMIT, 9, MUTED), run(SOURCE, 9, MUTED))),
    **{20 + k: (f"name='{n}' show-title='false'", "") for k, n in enumerate(KPIS)},
}
DESKTOP = [(3, 0, 0, W, 54), (4, 0, 54, W, 30), *[(20 + k, k * W // 5, 84, W // 5, 116) for k in range(5)], (6, 0, 202, W, 348), (7, 890, 276, 290, 62),
           (8, 0, 556, 500, 370), (9, 500, 556, 360, 370), (10, 860, 556, 340, 370), (11, 0, 932, W, 62)]
zones = "".join(zone(i, *box, *ITEMS[i]) for i, *box in DESKTOP)
# Phone: one column, heights in pixels
PHONE, PW, y, phone = [(3, 104), (4, 84), *[(20 + k, 96) for k in range(5)], (6, 420), (7, 62), (8, 410), (9, 340), (10, 340), (11, 150)], 350, 0, ""
PH = sum(h for _, h in PHONE)
for i, h in PHONE:
    phone += zone(i, 0, y, PW, h, f"fixed-size='{h}' is-fixed='true' " + ITEMS[i][0], ITEMS[i][1], (PW, PH))
    y += h
device = f"""<devicelayouts><devicelayout name='Phone'><size maxheight='{PH}' minheight='{PH}' sizing-mode='vscroll' />
<zones><zone h='100000' id='40' type-v2='layout-basic' w='100000' x='0' y='0'><zone h='100000' id='41' param='vert' type-v2='layout-flow' w='100000' x='0' y='0'>{phone}</zone></zone></zones></devicelayout></devicelayouts>"""
dashboard = f"""<dashboard name='Arbitrum Airdrop'><style /><size maxheight='{H}' maxwidth='{W}' minheight='{H}' minwidth='{W}' sizing-mode='fixed' />
<zones><zone h='100000' id='2' type-v2='layout-basic' w='100000' x='0' y='0'>{zones}</zone></zones>{device}</dashboard>"""
windows = "".join(f"<window class='worksheet' name='{n}'><cards /></window>" for n in NAMES)
views = "".join(f"<viewpoint name='{n}'><zoom type='entire-view' /></viewpoint>" for n in NAMES)
windows += f"<window class='dashboard' maximized='true' name='Arbitrum Airdrop'><viewpoints>{views}</viewpoints><active id='-1' /></window>"
xml = f"""<?xml version='1.0' encoding='utf-8' ?>
<workbook locale='en_US' source-build='2026.1.0 (20261.26.0410.0924)' source-platform='win' version='18.1' xmlns:user='http://www.tableausoftware.com/xml/user'>
<preferences><preference name='ui.encoding.shelf.height' value='24' /></preferences>
<datasources>{''.join(datasource(s) for s in SOURCES)}</datasources>
<worksheets>{''.join(SHEETS)}</worksheets><dashboards>{dashboard}</dashboards><windows>{windows}</windows></workbook>"""

TYPES = {"integer": SqlType.big_int(), "real": SqlType.double(), "string": SqlType.text(), "date": SqlType.date()}


def write_extracts(folder):
    """Tableau Public needs the data as .hyper extracts, one per data source."""
    with HyperProcess(Telemetry.DO_NOT_SEND_USAGE_DATA_TO_TABLEAU, parameters={"log_config": ""}) as hyper:
        for s, (file, cols) in SOURCES.items():
            df = pd.read_csv(SRC / file, keep_default_na=False)  # "None" is a label here, not a missing value
            if s == "matrix":
                df["reward_size"] = df.reward_size.str.replace(" ARB", "").str.replace("-", "–")
            table = TableDefinition(TableName("Extract", "Extract"), [TableDefinition.Column(n, TYPES[t], NOT_NULLABLE) for n, t, _ in cols])
            with Connection(hyper.endpoint, folder / f"{s}.hyper", CreateMode.CREATE_AND_REPLACE) as con:
                con.catalog.create_schema("Extract")
                con.catalog.create_table(table)
                cast = {"integer": int, "real": float, "string": str, "date": lambda v: pd.Timestamp(v).date()}
                with Inserter(con, table) as ins:
                    ins.add_rows([[cast[t](row[n]) for n, t, _ in cols] for row in df.to_dict("records")])
                    ins.execute()
                assert con.execute_scalar_query(f"SELECT COUNT(*) FROM {table.table_name}") == len(df)


OUT.parent.mkdir(exist_ok=True)
with tempfile.TemporaryDirectory() as tmp, zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
    write_extracts(Path(tmp))
    z.writestr("arbitrum_airdrop.twb", xml)
    for s in SOURCES:  # extracts only: with CSV files inside, Tableau stores a local folder path
        z.write(Path(tmp) / f"{s}.hyper", f"Data/Extracts/{s}.hyper")
parseString(zipfile.ZipFile(OUT).read("arbitrum_airdrop.twb"))  # fails if the XML is broken
print("built", OUT, OUT.stat().st_size, "bytes")
