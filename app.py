from __future__ import annotations

import os
from datetime import datetime
from typing import Any

import streamlit as st
from google import genai

APP_TITLE = "Gemini Research Assistant"
MODEL = "gemini-3.8-flash"
SYSTEM_INSTRUCTION = (
    "You are a helpful, careful assistant. Reply in the user's language. "
    "Use Google Search for current facts when available, cite sources, and be clear about uncertainty."
)

st.set_page_config(page_title=APP_TITLE, page_icon="✦", layout="wide")
st.markdown("""
<style>
@import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@400;600;700;800&display=swap');
.stApp{background:radial-gradient(ellipse at 50% -20%,#30214f 0%,#11111b 42%,#0b0b12 100%);color:#f4f3ff}
html,body,[class*="css"]{font-family:'DM Sans',sans-serif}
[data-testid="stSidebar"]{background:#10101a;border-right:1px solid #29283a}
.hero{padding:2rem 0 1.2rem}.eyebrow{color:#c4b5fd;letter-spacing:.14em;font-size:.76rem;font-weight:700;text-transform:uppercase}
.hero h1{font-family:Manrope,sans-serif;font-size:clamp(2rem,4vw,3.2rem);line-height:1.12;margin:.55rem 0;letter-spacing:-.045em;color:white}
.hero p{color:#b8b6c9;font-size:1.04rem;max-width:670px}
.badge{display:inline-block;background:#231b38;color:#d6c8ff;border:1px solid #47346e;border-radius:999px;padding:.35rem .75rem;margin:.35rem .3rem .3rem 0;font-size:.78rem}
.stChatMessage{background:rgba(23,22,35,.72);border:1px solid #2b293d;border-radius:18px}
div[data-testid="stChatInput"] textarea{background:#151522!important;color:white!important}
.stButton>button{border-radius:12px}.side-note{color:#aaa8bb;font-size:.84rem;line-height:1.55}
</style>
""", unsafe_allow_html=True)

def api_key() -> str:
    key = os.getenv("GEMINI_API_KEY", "").strip()
    try:
        key = key or str(st.secrets.get("GEMINI_API_KEY", "")).strip()
    except Exception:
        pass
    return key

def citations_from(interaction: Any) -> list[dict[str, str]]:
    found, seen = [], set()
    for step in getattr(interaction, "steps", []) or []:
        if getattr(step, "type", "") != "model_output":
            continue
        for block in getattr(step, "content", []) or []:
            for item in getattr(block, "annotations", []) or []:
                url = str(getattr(item, "url", "") or "")
                if getattr(item, "type", "") == "url_citation" and url and url not in seen:
                    seen.add(url)
                    found.append({"title": str(getattr(item, "title", "Source") or "Source"), "url": url})
    return found

st.session_state.setdefault("messages", [])
st.session_state.setdefault("previous_interaction_id", None)
st.session_state.setdefault("search_enabled", True)

with st.sidebar:
    st.markdown("## ✦ Gemini Assistant")
    st.caption("A research-ready AI chat experience")
    st.divider()
    st.markdown("### Conversation settings")
    st.caption(f"Model: {MODEL}")
    use_search = st.toggle("Google Search live answers", value=st.session_state.search_enabled)
    st.session_state.search_enabled = use_search
    st.caption("Ground current answers in Google Search and show source links.")
    st.divider()
    if st.button("＋ New conversation", use_container_width=True):
        st.session_state.messages = []
        st.session_state.previous_interaction_id = None
        st.rerun()
    if st.session_state.messages:
        transcript = "\n\n".join(f"{'You' if m['role']=='user' else 'Gemini'}:\n{m['content']}" for m in st.session_state.messages)
        st.download_button("↓ Export conversation", transcript, "gemini_conversation.txt", mime="text/plain", use_container_width=True)
    st.divider()
    st.markdown("<div class='side-note'><b>Privacy</b><br>Conversation text lives in this browser session. Requests go to Google Gemini. Never commit your API key to GitHub.</div>", unsafe_allow_html=True)
    st.markdown("<div class='side-note' style='margin-top:1rem'>Built with Streamlit · Google Gen AI SDK</div>", unsafe_allow_html=True)

st.markdown(
    "<div class='hero'><div class='eyebrow'>Your AI research workspace</div>"
    "<h1>Think clearly.<br>Find what matters.</h1>"
    "<p>Ask a question, explore an idea, or search what’s happening now. Your assistant remembers the conversation and shares sources when live search is on.</p>"
    "<span class='badge'>✦ Gemini AI</span><span class='badge'>↗ Live web search</span><span class='badge'>◷ Conversation memory</span></div>",
    unsafe_allow_html=True)

if not st.session_state.messages:
    st.markdown("#### Start with a prompt")
    cols = st.columns(3)
    for col, suggestion in zip(cols, ["Explain a complex topic simply", "What are the latest developments in AI?", "Help me plan a Python project"]):
        with col:
            if st.button(suggestion, use_container_width=True):
                st.session_state.pending_prompt = suggestion

for msg in st.session_state.messages:
    with st.chat_message(msg["role"], avatar="🤖" if msg["role"] == "assistant" else "🙂"):
        st.markdown(msg["content"])
        if msg.get("citations"):
            with st.expander(f"Sources ({len(msg['citations'])})"):
                for source in msg["citations"]:
                    st.markdown(f"- [{source['title']}]({source['url']})")

prompt = st.chat_input("Message Gemini…")
if not prompt and st.session_state.get("pending_prompt"):
    prompt = st.session_state.pop("pending_prompt")

if prompt:
    st.session_state.messages.append({"role": "user", "content": prompt})
    with st.chat_message("user", avatar="🙂"):
        st.markdown(prompt)
    key = api_key()
    if not key:
        answer = "**Gemini API key is not configured.** Create one in [Google AI Studio](https://aistudio.google.com/apikey), then set GEMINI_API_KEY in your environment or add it to .streamlit/secrets.toml. Restart the app and try again."
        with st.chat_message("assistant", avatar="🤖"):
            st.markdown(answer)
        st.session_state.messages.append({"role": "assistant", "content": answer, "citations": []})
    else:
        with st.chat_message("assistant", avatar="🤖"):
            with st.spinner("Gemini is thinking…"):
                try:
                    client = genai.Client(api_key=key)
                    request: dict[str, Any] = {"model": MODEL, "input": prompt, "system_instruction": SYSTEM_INSTRUCTION}
                    if st.session_state.previous_interaction_id:
                        request["previous_interaction_id"] = st.session_state.previous_interaction_id
                    if use_search:
                        request["tools"] = [{"type": "google_search"}]
                    response = client.interactions.create(**request)
                    answer = str(getattr(response, "output_text", "") or "").strip()
                    if not answer:
                        answer = "I couldn’t produce a text response. Please try asking another way."
                    citations = citations_from(response)
                    if getattr(response, "id", None):
                        st.session_state.previous_interaction_id = response.id
                    st.markdown(answer)
                    if citations:
                        with st.expander(f"Sources ({len(citations)})"):
                            for source in citations:
                                st.markdown(f"- [{source['title']}]({source['url']})")
                    st.session_state.messages.append({"role": "assistant", "content": answer, "citations": citations})
                except Exception as exc:
                    st.error("Gemini couldn’t complete the request. Check your API key, internet connection, model access, and Google AI usage limits.")
                    with st.expander("Technical details"):
                        st.code(f"{type(exc).__name__}: {exc}")
                    st.session_state.messages.pop()
