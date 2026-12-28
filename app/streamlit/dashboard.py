import streamlit as st
from snowflake.snowpark.context import get_active_session

st.set_page_config(page_title="Merlion University Insights", layout="wide")
session = get_active_session()


@st.cache_data
def load(sql):
    return session.sql(sql).to_pandas()


st.title("Merlion University Insights")
st.caption("Fictional university, synthetic data. Definitions follow the Merlion University Business Ontology.")

retention = load("SELECT * FROM shared_content.retention_summary")
yield_df = load("SELECT * FROM shared_content.yield_summary")

tab_success, tab_access = st.tabs(["Student Success", "Admissions and Aid"])

with tab_success:
    cohorts = sorted(retention["INTAKE_COHORT"].unique(), reverse=True)
    cohort = st.selectbox("Intake cohort", cohorts)
    df = retention[retention["INTAKE_COHORT"] == cohort]

    total = df["ENROLLED_STUDENTS"].sum()
    retained = df["RETAINED_STUDENTS"].sum()
    need = df[df["HAS_UNMET_NEED"]]
    c1, c2, c3 = st.columns(3)
    c1.metric("Enrolled Students", f"{total:,}")
    c2.metric("First-Year Retention Rate", f"{retained / total:.1%}")
    c3.metric("Retention with Unmet Need", f"{need['RETAINED_STUDENTS'].sum() / need['ENROLLED_STUDENTS'].sum():.1%}")

    by_fac = df.assign(GROUP=df["HAS_UNMET_NEED"].map({True: "With Unmet Need", False: "No Unmet Need"}))
    by_fac = by_fac.groupby(["FACULTY_NAME", "GROUP"], as_index=False)[["ENROLLED_STUDENTS", "RETAINED_STUDENTS"]].sum()
    by_fac["RETENTION_PCT"] = (by_fac["RETAINED_STUDENTS"] / by_fac["ENROLLED_STUDENTS"] * 100).round(1)
    st.subheader("First-Year Retention Rate by faculty (%)")
    st.bar_chart(by_fac.pivot(index="FACULTY_NAME", columns="GROUP", values="RETENTION_PCT"), stack=False)

    by_cit = df.groupby("CITIZENSHIP_STATUS", as_index=False)[["ENROLLED_STUDENTS", "RETAINED_STUDENTS"]].sum()
    by_cit["RETENTION_PCT"] = (by_cit["RETAINED_STUDENTS"] / by_cit["ENROLLED_STUDENTS"] * 100).round(1)
    st.subheader("By citizenship status (SC / PR / IS)")
    st.dataframe(by_cit, hide_index=True, use_container_width=True)
    st.caption("First-Year Retention Rate: share of an intake cohort enrolled again in Semester 1 of the following AY. "
               "Unmet Need: net fee after Tuition Grant, bursaries and scholarships, minus expected family contribution; loans excluded.")

with tab_access:
    st.subheader("Yield Rate by admission route and faculty (%)")
    y = yield_df.copy()
    y["YIELD_PCT"] = (y["MATRICULATED"] / y["OFFERS"] * 100).round(1)
    st.bar_chart(y.pivot(index="FACULTY_NAME", columns="ADMISSION_ROUTE", values="YIELD_PCT"), stack=False)
    st.caption("Yield Rate: matriculated applications divided by offered applications.")

    st.subheader("Unmet Need share by per capita income band")
    band = retention.groupby(["PER_CAPITA_INCOME_BAND", "HAS_UNMET_NEED"], as_index=False)["ENROLLED_STUDENTS"].sum()
    band = band.pivot(index="PER_CAPITA_INCOME_BAND", columns="HAS_UNMET_NEED", values="ENROLLED_STUDENTS").fillna(0)
    band["UNMET_NEED_SHARE_PCT"] = (band.get(True, 0) / band.sum(axis=1) * 100).round(1)
    st.bar_chart(band["UNMET_NEED_SHARE_PCT"])
