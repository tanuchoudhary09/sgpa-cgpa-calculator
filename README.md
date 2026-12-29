# SGPA & CGPA Calculator

A full-stack SGPA and CGPA calculator built with a shared **FastAPI** backend, a lightweight **web frontend**, and a cross-platform **Flutter** mobile app.

## Live Demo & API
* **Live Web App:** https://sgpa-cgpa-fastapi-2oho.vercel.app
* **Backend API Docs (Swagger):** https://sgpa-cgpa-fastapi-2oho.vercel.app/docs

## Demo & Screenshots

### Web Frontend
![Web App Screenshot](demo/web-input.png)
![Web App Result](demo/web-result.png)

### Flutter Mobile App
![Flutter App Demo](demo/app-home.png)
![Flutter App Result](demo/app-result.png)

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
