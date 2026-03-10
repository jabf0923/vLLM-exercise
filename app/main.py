import os
import httpx
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from dotenv import load_dotenv
import logging

load_dotenv()

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="AI Question Answering Service")

VLLM_URL = os.getenv("VLLM_URL", "http://vllm-service:8000")


class QuestionRequest(BaseModel):
    question: str


class AnswerResponse(BaseModel):
    question: str
    answer: str


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/ask", response_model=AnswerResponse)
async def ask_question(req: QuestionRequest):
    logger.info(f"Received question: {req.question}")
    try:
        async with httpx.AsyncClient(timeout=60.0) as client:
            response = await client.post(
                f"{VLLM_URL}/v1/chat/completions",
                json={
                    "model": "HuggingFaceTB/SmolLM2-135M-Instruct",
                    "messages": [
                        {"role": "user", "content": req.question}
                    ],
                    "max_tokens": 100,
                    "temperature": 0.7,
                },
            )
            response.raise_for_status()
            data = response.json()
            answer = data["choices"][0]["message"]["content"]
            logger.info("Answer generated successfully")
            return AnswerResponse(question=req.question, answer=answer.strip())
    except httpx.HTTPStatusError as e:
        logger.error(f"vLLM returned error: {e.response.status_code}")
        raise HTTPException(status_code=502, detail="LLM service error")
    except Exception as e:
        logger.error(f"Error: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")
