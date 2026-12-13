# Gemini Research Assistant

A polished conversational AI web app built with Streamlit and Google's Gemini API. It supports multi-turn conversation memory, optional Google Search grounding, source links, and transcript export.

![Gemini Research Assistant project preview](assets/gemini-assistant-linkedin.png)

## Features

- Gemini-powered chat with server-managed conversation memory across turns
- Optional Google Search grounding for fresh information
- Source links surfaced from Gemini URL citation annotations
- Responsive Streamlit interface, prompt suggestions, and new-chat control
- Downloadable conversation transcript
- API key loaded from an environment variable or Streamlit secrets

## Tech stack

Python, Streamlit, Google Gen AI SDK, Gemini Interactions API

## Run locally

1. Install Python 3.10 or newer.
2. Open PowerShell in this project folder and create an environment:

   py -m venv .venv
   .venv\Scripts\Activate.ps1
   pip install -r requirements.txt

3. Get a Gemini API key from https://aistudio.google.com/apikey.
4. Set it in the current PowerShell session:

   $env:GEMINI_API_KEY = "your_key_here"

   Or create .streamlit/secrets.toml containing:

   GEMINI_API_KEY = "your_key_here"

   The local secrets file is excluded from Git.

5. Launch:

   streamlit run app.py

## Deploy on Streamlit Community Cloud

1. Push this project folder to a GitHub repository.
2. Create an app from that repository and set the main file to app.py.
3. In the app settings under Secrets, add:

   GEMINI_API_KEY = "your_key_here"

4. Deploy. Never put a real API key in source files, README, screenshots, or commits.

## How it works

The app stores displayed messages in Streamlit session state and chains Gemini Interactions using previous_interaction_id. When live search is enabled, it adds Google's google_search tool. Citation annotations returned in model output are extracted and shown as source links.

## Project layout

    Project_2_Gemini_AI_Assistant/
    ├── .streamlit/
    │   └── config.toml
    ├── assets/
    │   ├── gemini-assistant-features.png
    │   └── gemini-assistant-linkedin.png
    ├── scripts/
    │   └── generate_linkedin_graphics.ps1
    ├── app.py
    ├── .env.example
    ├── .gitignore
    ├── LINKEDIN_POST.md
    ├── README.md
    └── requirements.txt

## LinkedIn showcase

Two post-ready graphics are in assets/. A suggested caption and posting notes are in LINKEDIN_POST.md.

## Notes

- An active Gemini API key and internet connection are required for responses.
- Search grounding and API quotas depend on account, model, and Google's current API terms.
- Chat history is kept in the current browser session. Starting a new chat clears it.

## References

- Gemini API docs: https://ai.google.dev/gemini-api/docs/get-started
- Google Search grounding: https://ai.google.dev/gemini-api/docs/google-search
- Google Gen AI Python SDK: https://github.com/googleapis/python-genai
