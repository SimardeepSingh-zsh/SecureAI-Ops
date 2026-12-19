import os

from fastapi import FastAPI
from pydantic import BaseModel, Field
from transformers import AutoModelForCausalLM, AutoTokenizer, pipeline

app = FastAPI()

# Load pre-trained model. DialoGPT is a causal (GPT-2 style) model, so it needs
# AutoModelForCausalLM; AutoModelForSeq2SeqLM fails to load it.
# Pin MODEL_REVISION to a commit hash so a changed upstream repo cannot swap the
# model (or its code/weights) underneath you.
MODEL_NAME = os.getenv("MODEL_NAME", "microsoft/DialoGPT-medium")
MODEL_REVISION = os.getenv("MODEL_REVISION", "main")

tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME, revision=MODEL_REVISION)
model = AutoModelForCausalLM.from_pretrained(MODEL_NAME, revision=MODEL_REVISION)
chatbot = pipeline("text-generation", model=model, tokenizer=tokenizer)

# Bound request size so one call cannot tie up the model for minutes.
MAX_MESSAGE_CHARS = 1000
MAX_HISTORY_ITEMS = 10


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=MAX_MESSAGE_CHARS)
    chat_history: list[str] = Field(default_factory=list, max_length=MAX_HISTORY_ITEMS)


@app.post("/chat")
def chat_endpoint(request: ChatRequest):
    # Format input with chat history (each turn trimmed to the same limit)
    history = [turn[:MAX_MESSAGE_CHARS] for turn in request.chat_history[-5:]]
    input_text = "\n".join(history + [request.message])

    # Generate response
    response = chatbot(
        input_text,
        max_new_tokens=200,
        pad_token_id=tokenizer.eos_token_id,
        no_repeat_ngram_size=3,
        do_sample=True,
        top_k=100,
        top_p=0.7,
        temperature=0.8,
    )

    reply = response[0]["generated_text"][len(input_text):].strip()
    return {
        "response": reply,
        "chat_history": (request.chat_history + [request.message, reply])[-MAX_HISTORY_ITEMS:],
    }


@app.get("/health")
def health_check():
    return {"status": "healthy"}
