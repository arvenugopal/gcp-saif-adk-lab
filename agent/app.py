"""Sample Google ADK + Vertex AI agent for the SAIF lab."""

import os


def run_sample_agent(prompt: str) -> dict:
    """Run a sample ADK-style agent (mock locally, Vertex AI when GOOGLE_CLOUD_PROJECT is set)."""
    project = os.getenv("GOOGLE_CLOUD_PROJECT", "")
    location = os.getenv("GOOGLE_CLOUD_LOCATION", "us-central1")
    if not project:
        return {
            "mode": "mock",
            "agent": "saif-adk-sre-agent",
            "response": f"[MOCK ADK] Analyzed safely: {prompt}",
        }
    return {
        "mode": "vertex_ai",
        "project": project,
        "location": location,
        "agent": "saif-adk-sre-agent",
        "response": f"[Vertex AI {location}] Ready to invoke Gemini with Model Armor.",
    }


if __name__ == "__main__":
    print(run_sample_agent("Summarize GKE pod restarts in namespace prod"))
