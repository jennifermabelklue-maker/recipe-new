"""
Multi-user recipe site.
- Data lives in Supabase (Postgres) with Row Level Security enabled.
- Every visitor sees the built-in + community "public" recipes.
- Logged-in users can add their own recipes, which are private by
  default (only they can see/edit/delete them) unless they mark them
  public to share with everyone.

Security note: a *new* Supabase client is created per browser session
(stored in st.session_state) rather than shared globally, so that one
user's authenticated session can never leak into another user's
requests. The actual access control, though, is enforced server-side
by the RLS policies in schema.sql -- that's what makes this safe even
if there were a bug in this Python code.
"""

import json
import os
import re
import uuid
from datetime import datetime, timezone
from pathlib import Path

import streamlit as st # type: ignore
from supabase import create_client # type: ignore

st.set_page_config(page_title="Recipe Box", page_icon="🍲", layout="wide")

# ------------------------------------------------------------------
# Local recipe fallback
# ------------------------------------------------------------------

SEED_SQL_PATH = Path(__file__).resolve().parent / "seed_recipes.sql"


def parse_sql_string(token: str) -> str:
    token = token.strip()
    if token.endswith("::jsonb"):
        token = token[: -len("::jsonb")].strip()
    if not (token.startswith("'") and token.endswith("'")):
        raise ValueError(f"Invalid SQL string token: {token}")
    inner = token[1:-1].replace("''", "'")
    return inner


def parse_sql_array(token: str):
    if token.lower().startswith("array[") and token.endswith("]"):
        inner = token[token.index("[") + 1:-1]
    else:
        raise ValueError(f"Invalid SQL array token: {token}")

    items = []
    i = 0
    while i < len(inner):
        if inner[i].isspace() or inner[i] == ",":
            i += 1
            continue
        if inner[i] == "'":
            j = i + 1
            value_chars = []
            while j < len(inner):
                if inner[j] == "'":
                    if j + 1 < len(inner) and inner[j + 1] == "'":
                        value_chars.append("'")
                        j += 2
                        continue
                    break
                value_chars.append(inner[j])
                j += 1
            if j >= len(inner) or inner[j] != "'":
                raise ValueError(f"Unterminated string in SQL array: {token}")
            items.append("".join(value_chars))
            i = j + 1
        else:
            j = i
            while j < len(inner) and inner[j] not in ",\n\r\t ":
                j += 1
            literal = inner[i:j]
            if literal.lower() == "null":
                items.append(None)
            elif literal.lower() == "true":
                items.append(True)
            elif literal.lower() == "false":
                items.append(False)
            else:
                try:
                    items.append(int(literal))
                except ValueError:
                    items.append(literal)
            i = j
    return items


def split_sql_records(sql: str):
    values_index = sql.lower().find("values")
    if values_index < 0:
        return []
    fragment = sql[values_index + len("values"):].strip()
    if fragment.endswith(";"):
        fragment = fragment[:-1].strip()

    records = []
    depth = 0
    in_quote = False
    record_chars = []
    i = 0
    while i < len(fragment):
        char = fragment[i]
        if char == "'":
            record_chars.append(char)
            if in_quote and i + 1 < len(fragment) and fragment[i + 1] == "'":
                record_chars.append("'")
                i += 2
                continue
            in_quote = not in_quote
            i += 1
            continue
        if not in_quote:
            if char == "(":
                depth += 1
                if depth == 1:
                    record_chars = []
                    i += 1
                    continue
            elif char == ")":
                depth -= 1
                if depth == 0:
                    records.append("".join(record_chars).strip())
                    i += 1
                    continue
        record_chars.append(char)
        i += 1
    return records


def split_sql_fields(record: str):
    fields = []
    current = []
    depth = 0
    in_quote = False
    i = 0
    while i < len(record):
        char = record[i]
        if char == "'":
            current.append(char)
            if in_quote and i + 1 < len(record) and record[i + 1] == "'":
                current.append("'")
                i += 2
                continue
            in_quote = not in_quote
            i += 1
            continue
        if not in_quote:
            if char == "[":
                depth += 1
            elif char == "]":
                depth -= 1
            elif char == "," and depth == 0:
                fields.append("".join(current).strip())
                current = []
                i += 1
                continue
        current.append(char)
        i += 1
    if current:
        fields.append("".join(current).strip())
    return fields


def parse_sql_value(token: str):
    token = token.strip()
    if token.endswith("::jsonb"):
        token = token[: -len("::jsonb")].strip()
    if token.upper() == "NULL":
        return None
    if token.lower() == "true":
        return True
    if token.lower() == "false":
        return False
    if token.lower().startswith("array["):
        return parse_sql_array(token)
    if token.startswith("'") and token.endswith("'"):
        return parse_sql_string(token)
    try:
        return int(token)
    except ValueError:
        try:
            return float(token)
        except ValueError:
            return token


def load_builtin_recipes():
    if not SEED_SQL_PATH.exists():
        return []

    sql_text = SEED_SQL_PATH.read_text(encoding="utf-8")
    records = split_sql_records(sql_text)
    recipes = []
    keys = [
        "title", "description", "cuisine", "category", "prep_time_minutes",
        "cook_time_minutes", "servings", "ingredients", "instructions",
        "tags", "is_public"
    ]

    for record in records:
        fields = split_sql_fields(record)
        if len(fields) != len(keys):
            continue
        values = [parse_sql_value(field) for field in fields]
        data = dict(zip(keys, values))
        try:
            data["ingredients"] = json.loads(data["ingredients"]) # type: ignore
            data["instructions"] = json.loads(data["instructions"])
        except Exception:
            pass
        data["user_id"] = None
        data["id"] = str(uuid.uuid4())
        data["created_at"] = datetime.now(timezone.utc).isoformat()
        recipes.append(data)
    return recipes

BUILTIN_RECIPES = load_builtin_recipes()


def get_supabase_config():
    url = None
    key = None
    if hasattr(st, "secrets"):
        url = st.secrets.get("SUPABASE_URL")
        key = st.secrets.get("SUPABASE_KEY")
    url = url or os.environ.get("SUPABASE_URL")
    key = key or os.environ.get("SUPABASE_KEY")
    return url, key


def has_supabase_config() -> bool:
    url, key = get_supabase_config()
    return bool(url and key)


def get_offline_recipes():
    local_recipes = st.session_state.get("offline_recipes", [])
    return BUILTIN_RECIPES + local_recipes


def add_offline_recipe(payload: dict):
    recipe = dict(payload)
    recipe["id"] = str(uuid.uuid4())
    recipe["user_id"] = None
    recipe["created_at"] = datetime.now(timezone.utc).isoformat()
    offline = st.session_state.setdefault("offline_recipes", [])
    offline.append(recipe)
    return recipe


# ------------------------------------------------------------------
# Supabase connection
# ------------------------------------------------------------------

def get_client():
    """One Supabase client per browser session, persisted in session_state."""
    if not has_supabase_config():
        raise RuntimeError("Supabase credentials are not configured.")
    if "supabase" not in st.session_state:
        url, key = get_supabase_config()
        st.session_state.supabase = create_client(url, key)
    return st.session_state.supabase


def current_user():
    return st.session_state.get("user")


# ------------------------------------------------------------------
# Auth helpers
# ------------------------------------------------------------------

def sign_up(email: str, password: str):
    if not has_supabase_config():
        raise RuntimeError("Cannot sign up because Supabase credentials are not configured.")
    client = get_client()
    return client.auth.sign_up({"email": email, "password": password})


def sign_in(email: str, password: str):
    if not has_supabase_config():
        raise RuntimeError("Cannot sign in because Supabase credentials are not configured.")
    client = get_client()
    res = client.auth.sign_in_with_password({"email": email, "password": password})
    st.session_state.user = res.user
    return res


def sign_out():
    if not has_supabase_config():
        st.session_state.user = None
        return
    client = get_client()
    try:
        client.auth.sign_out()
    except Exception:
        pass
    st.session_state.user = None
    st.session_state.pop("supabase", None)


# ------------------------------------------------------------------
# Recipe data helpers
# ------------------------------------------------------------------

def fetch_recipes():
    if not has_supabase_config():
        return get_offline_recipes()
    client = get_client()
    res = client.table("recipes").select("*").order("created_at", desc=True).execute()
    return res.data or []


def insert_recipe(payload: dict):
    if not has_supabase_config():
        return add_offline_recipe(payload)
    client = get_client()
    payload = dict(payload)
    payload["user_id"] = current_user().id
    return client.table("recipes").insert(payload).execute()


def update_recipe(recipe_id: str, payload: dict):
    if not has_supabase_config():
        updated = False
        for recipe in st.session_state.setdefault("offline_recipes", []):
            if recipe.get("id") == recipe_id:
                recipe.update(payload)
                updated = True
                break
        if not updated:
            raise RuntimeError("Offline recipe not found.")
        return recipe
    client = get_client()
    return client.table("recipes").update(payload).eq("id", recipe_id).execute()


def delete_recipe(recipe_id: str):
    if not has_supabase_config():
        offline = st.session_state.setdefault("offline_recipes", [])
        st.session_state["offline_recipes"] = [r for r in offline if r.get("id") != recipe_id]
        return {
            "status_code": 200,
            "data": None,
        }
    client = get_client()
    return client.table("recipes").delete().eq("id", recipe_id).execute()


def lines_to_list(text: str):
    return [line.strip() for line in text.splitlines() if line.strip()]


def list_to_lines(items):
    if not items:
        return ""
    return "\n".join(items)


# ------------------------------------------------------------------
# UI: sidebar auth
# ------------------------------------------------------------------

def render_sidebar():
    st.sidebar.title("🍲 Recipe Box")
    user = current_user()

    if user:
        st.sidebar.success(f"Logged in as {user.email}")
        if st.sidebar.button("Log out"):
            sign_out()
            st.rerun()
        st.sidebar.divider()
        page = st.sidebar.radio("Navigate", ["Browse recipes", "My recipes", "Add a recipe"])
    else:
        st.sidebar.info("Log in to add your own recipes. Browsing works without an account.")
        tab_login, tab_signup = st.sidebar.tabs(["Log in", "Sign up"])

        with tab_login:
            with st.form("login_form"):
                email = st.text_input("Email", key="login_email")
                password = st.text_input("Password", type="password", key="login_password")
                submitted = st.form_submit_button("Log in")
                if submitted:
                    try:
                        sign_in(email, password)
                        st.rerun()
                    except Exception as e:
                        st.error(f"Login failed: {e}")

        with tab_signup:
            with st.form("signup_form"):
                new_email = st.text_input("Email", key="signup_email")
                new_password = st.text_input("Password (min 6 characters)", type="password", key="signup_password")
                submitted = st.form_submit_button("Create account")
                if submitted:
                    try:
                        sign_up(new_email, new_password)
                        st.success("Account created. Check your email to confirm, then log in.")
                    except Exception as e:
                        st.error(f"Sign up failed: {e}")

        st.sidebar.divider()
        page = "Browse recipes"

    return page


# ------------------------------------------------------------------
# UI: recipe card
# ------------------------------------------------------------------

def render_recipe(recipe: dict, allow_manage: bool = False):
    user = current_user()
    owner = user is not None and recipe.get("user_id") == user.id

    title = recipe.get("title", "Untitled")
    meta_bits = [b for b in [recipe.get("cuisine"), recipe.get("category")] if b]
    subtitle = " · ".join(meta_bits)

    with st.expander(f"**{title}**" + (f"  —  {subtitle}" if subtitle else "")):
        if recipe.get("description"):
            st.write(recipe["description"])

        cols = st.columns(3)
        cols[0].metric("Prep", f"{recipe.get('prep_time_minutes') or 0} min")
        cols[1].metric("Cook", f"{recipe.get('cook_time_minutes') or 0} min")
        cols[2].metric("Servings", recipe.get("servings") or "-")

        if recipe.get("image_url"):
            st.image(recipe["image_url"])

        ing_col, step_col = st.columns(2)
        with ing_col:
            st.markdown("**Ingredients**")
            for item in recipe.get("ingredients") or []:
                st.markdown(f"- {item}")
        with step_col:
            st.markdown("**Instructions**")
            for i, step in enumerate(recipe.get("instructions") or [], start=1):
                st.markdown(f"{i}. {step}")

        if recipe.get("tags"):
            st.caption("Tags: " + ", ".join(recipe["tags"]))
        st.caption("Private personal recipe" if (owner and not recipe.get("is_public")) else
                    ("Your recipe · public" if owner else ""))

        if allow_manage and owner:
            st.divider()
            render_edit_delete(recipe)


def render_edit_delete(recipe: dict):
    edit_key = f"editing_{recipe['id']}"
    if st.session_state.get(edit_key):
        with st.form(f"edit_form_{recipe['id']}"):
            title = st.text_input("Title", value=recipe.get("title", ""))
            description = st.text_area("Description", value=recipe.get("description") or "")
            c1, c2, c3 = st.columns(3)
            cuisine = c1.text_input("Cuisine", value=recipe.get("cuisine") or "")
            category = c2.text_input("Category", value=recipe.get("category") or "")
            servings = c3.number_input("Servings", min_value=1, value=recipe.get("servings") or 1)
            c4, c5 = st.columns(2)
            prep = c4.number_input("Prep time (min)", min_value=0, value=recipe.get("prep_time_minutes") or 0)
            cook = c5.number_input("Cook time (min)", min_value=0, value=recipe.get("cook_time_minutes") or 0)
            ingredients = st.text_area("Ingredients (one per line)",
                                        value=list_to_lines(recipe.get("ingredients")), height=150)
            instructions = st.text_area("Instructions (one step per line)",
                                         value=list_to_lines(recipe.get("instructions")), height=150)
            tags = st.text_input("Tags (comma-separated)", value=", ".join(recipe.get("tags") or []))
            is_public = st.checkbox("Make this recipe public (visible to everyone)",
                                     value=recipe.get("is_public", False))

            save, cancel = st.columns(2)
            if save.form_submit_button("Save changes"):
                payload = {
                    "title": title,
                    "description": description,
                    "cuisine": cuisine,
                    "category": category,
                    "servings": int(servings),
                    "prep_time_minutes": int(prep),
                    "cook_time_minutes": int(cook),
                    "ingredients": lines_to_list(ingredients),
                    "instructions": lines_to_list(instructions),
                    "tags": [t.strip() for t in tags.split(",") if t.strip()],
                    "is_public": is_public,
                }
                try:
                    update_recipe(recipe["id"], payload)
                    st.session_state[edit_key] = False
                    st.success("Recipe updated.")
                    st.rerun()
                except Exception as e:
                    st.error(f"Could not update recipe: {e}")
            if cancel.form_submit_button("Cancel"):
                st.session_state[edit_key] = False
                st.rerun()
    else:
        c1, c2 = st.columns(2)
        if c1.button("Edit", key=f"edit_btn_{recipe['id']}"):
            st.session_state[edit_key] = True
            st.rerun()
        if c2.button("Delete", key=f"delete_btn_{recipe['id']}"):
            try:
                delete_recipe(recipe["id"])
                st.success("Recipe deleted.")
                st.rerun()
            except Exception as e:
                st.error(f"Could not delete recipe: {e}")


# ------------------------------------------------------------------
# Pages
# ------------------------------------------------------------------

def page_browse():
    st.title("Browse recipes")
    user = current_user()

    try:
        recipes = fetch_recipes()
    except Exception as e:
        st.error(f"Could not load recipes: {e}")
        return

    if not recipes:
        st.info("No recipes yet.")
        return

    cuisines = sorted({r["cuisine"] for r in recipes if r.get("cuisine")})
    categories = sorted({r["category"] for r in recipes if r.get("category")})

    c1, c2, c3 = st.columns([2, 1, 1])
    search = c1.text_input("Search by title or tag")
    cuisine_filter = c2.selectbox("Cuisine", ["All"] + cuisines)
    category_filter = c3.selectbox("Category", ["All"] + categories)

    filtered = recipes
    if search:
        s = search.lower()
        filtered = [
            r for r in filtered
            if s in (r.get("title") or "").lower()
            or any(s in t.lower() for t in (r.get("tags") or []))
        ]
    if cuisine_filter != "All":
        filtered = [r for r in filtered if r.get("cuisine") == cuisine_filter]
    if category_filter != "All":
        filtered = [r for r in filtered if r.get("category") == category_filter]

    st.caption(f"{len(filtered)} recipe(s)")
    for recipe in filtered:
        render_recipe(recipe, allow_manage=True)


def page_my_recipes():
    st.title("My recipes")
    user = current_user()
    try:
        recipes = fetch_recipes()
    except Exception as e:
        st.error(f"Could not load recipes: {e}")
        return

    mine = [r for r in recipes if r.get("user_id") == user.id]
    if not mine:
        st.info("You haven't added any recipes yet. Try the 'Add a recipe' page.")
        return

    st.caption(f"{len(mine)} recipe(s)")
    for recipe in mine:
        render_recipe(recipe, allow_manage=True)


def page_add_recipe():
    st.title("Add a recipe")
    with st.form("add_recipe_form", clear_on_submit=True):
        title = st.text_input("Title *")
        description = st.text_area("Description")
        c1, c2, c3 = st.columns(3)
        cuisine = c1.text_input("Cuisine")
        category = c2.text_input("Category (e.g. dinner, dessert)")
        servings = c3.number_input("Servings", min_value=1, value=4)
        c4, c5 = st.columns(2)
        prep = c4.number_input("Prep time (min)", min_value=0, value=10)
        cook = c5.number_input("Cook time (min)", min_value=0, value=20)
        ingredients = st.text_area("Ingredients (one per line) *", height=150,
                                    placeholder="2 cups flour\n1 tsp salt\n...")
        instructions = st.text_area("Instructions (one step per line) *", height=150,
                                     placeholder="Preheat the oven to 180C.\nMix the dry ingredients.\n...")
        tags = st.text_input("Tags (comma-separated)")
        image_url = st.text_input("Image URL (optional)")
        is_public = st.checkbox("Make this recipe public (visible to everyone)", value=False)

        submitted = st.form_submit_button("Save recipe")
        if submitted:
            if not title.strip() or not ingredients.strip() or not instructions.strip():
                st.error("Title, ingredients, and instructions are required.")
            else:
                payload = {
                    "title": title.strip(),
                    "description": description.strip(),
                    "cuisine": cuisine.strip(),
                    "category": category.strip(),
                    "servings": int(servings),
                    "prep_time_minutes": int(prep),
                    "cook_time_minutes": int(cook),
                    "ingredients": lines_to_list(ingredients),
                    "instructions": lines_to_list(instructions),
                    "tags": [t.strip() for t in tags.split(",") if t.strip()],
                    "image_url": image_url.strip() or None,
                    "is_public": is_public,
                }
                try:
                    insert_recipe(payload)
                    st.success(f"'{title}' saved!")
                except Exception as e:
                    st.error(f"Could not save recipe: {e}")


# ------------------------------------------------------------------
# Main
# ------------------------------------------------------------------

def main():
    page = render_sidebar()
    user = current_user()

    if page == "Browse recipes" or user is None:
        page_browse()
    elif page == "My recipes":
        page_my_recipes()
    elif page == "Add a recipe":
        page_add_recipe()


if __name__ == "__main__":
    main()
