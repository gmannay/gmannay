"""
AI Q&A Bot — powered by Claude (claude-opus-4-6)
Run:  python bot.py
Requires: ANTHROPIC_API_KEY environment variable
"""

import anthropic

SYSTEM_PROMPT = """You are a helpful AI assistant that answers questions clearly and concisely.
When you don't know something, say so honestly.
Keep answers brief unless the user asks for more detail."""

def main() -> None:
    client = anthropic.Anthropic()
    conversation: list[dict] = []

    print("AI Q&A Bot (type 'quit' or 'exit' to stop, 'clear' to reset)\n")

    while True:
        try:
            user_input = input("You: ").strip()
        except (EOFError, KeyboardInterrupt):
            print("\nGoodbye!")
            break

        if not user_input:
            continue

        if user_input.lower() in ("quit", "exit"):
            print("Goodbye!")
            break

        if user_input.lower() == "clear":
            conversation.clear()
            print("Conversation cleared.\n")
            continue

        conversation.append({"role": "user", "content": user_input})

        print("Bot: ", end="", flush=True)

        with client.messages.stream(
            model="claude-opus-4-6",
            max_tokens=1024,
            system=SYSTEM_PROMPT,
            messages=conversation,
        ) as stream:
            full_response = ""
            for text in stream.text_stream:
                print(text, end="", flush=True)
                full_response += text

        print("\n")
        conversation.append({"role": "assistant", "content": full_response})


if __name__ == "__main__":
    main()
