import streamlit as st
from supabase import create_client

st.set_page_config(page_title="Team Warmup", page_icon="✅")
st.title("✅ Team Warmup")
st.caption("AgriEdTech Innovators — simple task management")

try:
    sb = create_client(st.secrets["SUPABASE_URL"], st.secrets["SUPABASE_ANON_KEY"])
except Exception:
    st.error("Supabase is not configured. Follow the setup instructions in README.md.")
    st.stop()

if "user" not in st.session_state:
    st.session_state.user = None
if "session" not in st.session_state:
    st.session_state.session = None

def login_session(session):
    st.session_state.user = session.user
    st.session_state.session = session
    sb.auth.set_session(session.access_token, session.refresh_token)

if st.session_state.user is None:
    login, signup = st.tabs(["Log in", "Create account"])
    with login:
        with st.form("login"):
            email = st.text_input("Email")
            password = st.text_input("Password", type="password")
            go = st.form_submit_button("Log in")
        if go:
            try:
                res = sb.auth.sign_in_with_password({"email": email.strip(), "password": password})
                login_session(res.session)
                st.rerun()
            except Exception:
                st.error("Login failed. Check your email and password.")
    with signup:
        with st.form("signup"):
            email2 = st.text_input("Email address")
            pw1 = st.text_input("Password (at least 8 characters)", type="password")
            pw2 = st.text_input("Confirm password", type="password")
            create = st.form_submit_button("Create account")
        if create:
            if len(pw1) < 8 or pw1 != pw2:
                st.warning("Use at least 8 characters and make sure both passwords match.")
            else:
                try:
                    res = sb.auth.sign_up({"email": email2.strip(), "password": pw1})
                    if res.session:
                        login_session(res.session)
                        st.rerun()
                    else:
                        st.success("Account created. Confirm your email, then log in.")
                except Exception:
                    st.error("Account creation failed. The email may already be registered.")
    st.stop()

user = st.session_state.user
st.write(f"Signed in as **{user.email}**")
if st.button("Log out"):
    sb.auth.sign_out()
    st.session_state.user = None
    st.session_state.session = None
    st.rerun()

st.divider()
with st.form("new_task", clear_on_submit=True):
    title = st.text_input("Task title")
    description = st.text_area("Description (optional)")
    add = st.form_submit_button("Add task", type="primary")
if add:
    if not title.strip():
        st.warning("Enter a task title.")
    else:
        try:
            sb.table("tasks").insert({"user_id": user.id, "title": title.strip(),
                                      "description": description.strip(),
                                      "is_completed": False}).execute()
            st.success("Task added.")
            st.rerun()
        except Exception:
            st.error("Could not save task. Check the Supabase setup and policies.")

try:
    rows = sb.table("tasks").select("*").eq("user_id", user.id).order("created_at", desc=True).execute().data or []
except Exception:
    st.error("Could not load tasks. Check that the SQL setup was completed.")
    rows = []

open_tasks = [x for x in rows if not x["is_completed"]]
done_tasks = [x for x in rows if x["is_completed"]]
a,b,c = st.columns(3)
a.metric("All", len(rows)); b.metric("Open", len(open_tasks)); c.metric("Completed", len(done_tasks))

st.subheader("Open tasks")
if not open_tasks: st.info("No open tasks yet.")
for task in open_tasks:
    with st.container(border=True):
        st.markdown(f"**{task['title']}**")
        if task.get("description"): st.write(task["description"])
        x,y = st.columns(2)
        if x.button("Mark complete", key=f"done{task['id']}"):
            sb.table("tasks").update({"is_completed": True}).eq("id", task["id"]).eq("user_id", user.id).execute()
            st.rerun()
        if y.button("Delete", key=f"delopen{task['id']}"):
            sb.table("tasks").delete().eq("id", task["id"]).eq("user_id", user.id).execute()
            st.rerun()

st.subheader("Completed tasks")
if not done_tasks: st.info("Completed tasks will appear here.")
for task in done_tasks:
    with st.container(border=True):
        st.markdown(f"~~{task['title']}~~ ✅")
        x,y = st.columns(2)
        if x.button("Reopen", key=f"open{task['id']}"):
            sb.table("tasks").update({"is_completed": False}).eq("id", task["id"]).eq("user_id", user.id).execute()
            st.rerun()
        if y.button("Delete", key=f"deldone{task['id']}"):
            sb.table("tasks").delete().eq("id", task["id"]).eq("user_id", user.id).execute()
            st.rerun()
