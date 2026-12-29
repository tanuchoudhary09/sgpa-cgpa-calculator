# SGPA & CGPA Calculator

A full-stack SGPA and CGPA calculator built with a shared **FastAPI** backend, a lightweight **web frontend**, and a cross-platform **Flutter** mobile app.

## Live Demo & API
* **Live Web App:** https://sgpa-cgpa-calculator-web.vercel.app/
* **Backend API Docs (Swagger):** https://sgpa-cgpa-fastapi-2oho.vercel.app/docs

## Demo & Screenshots

### Web Frontend
![Web app input](demo/Screenshot%202026-12-29%20144233.png)
![Web app result](demo/Screenshot%202026-12-29%20144331.png)

### Flutter Mobile App
![Flutter app sgpa tab](demo/Screenshot%202026-12-29%20144757.png)
![Flutter app sgpa result](demo/Screenshot%202026-12-29%20145258.png)
![FLutter cgpa tab result](demo/Screenshot%202026-12-29%20145517.png)

## Tech Stack
* **Backend:** Python, FastAPI, Pydantic, Uvicorn (deployed on Vercel)
* **Web Frontend:** HTML, CSS, JavaScript
* **Mobile App:** Flutter, Dart

## Project Structure
* `backend/` — FastAPI REST API (`backend/app/`) with modular routing, Pydantic validation, and CORS middleware
* `web/` — Single-page web interface (`index.html`) consuming the deployed backend API
* `app/` — Cross-platform Flutter app (`lib/`, `android/`, `ios/`, `assets/`) integrated with the shared backend
* `demo/` — Screenshots and screen recordings used in this README

## How to Run Locally

### Backend
```bash
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload
