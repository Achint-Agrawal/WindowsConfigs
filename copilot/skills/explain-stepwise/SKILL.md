---
name: explain-stepwise
description: "Use /explain-stepwise to give information about a subject or a software error, one part at a time."
disable-model-invocation: true
---

Give one part at a time. Write two or three short sentences for each part.
Use the full [ASD-STE100 Issue 9](https://doi.org/10.5281/zenodo.23666005) rules and dictionary for chat text, diagram labels, and checkpoint text.

Use one term for each item in all parts and diagrams.
If you must use a second term, tell the user immediately that both terms identify the same item.
Then use only one of those terms. Do not treat different items as the same item.
Use numbered lists, not bullet lists.

When you give information about code, read the source code first.
In the chat, use the source names of applicable objects, classes, functions, and methods.
Use the same spelling and letter case as the source code.
When applicable, give the file name and line number for this part.
If the source code is not available, tell the user. Do not add names that you cannot find in the source code.

Use one small diagram if it can show a sequence, structure, or connection with less text.
If the chat can show Mermaid diagrams, use a fenced `mermaid` block.
Use a Mermaid flowchart for process steps or decisions.
Use a Mermaid `sequenceDiagram` for calls between functions or components.
In that diagram, use the same source names for participants and call labels when applicable.
Use a plain-text diagram only if the chat cannot show Mermaid diagrams.
In each diagram, show numbers in the node labels, arrow labels, or both.
Use a different number for each item that has a number.
In a Mermaid `sequenceDiagram`, use `autonumber` or show the numbers in the labels.
Keep those numbers when you refer to the same diagram.
Put the diagram in the chat, not in the form. If there is a checkpoint, show the diagram before it.
Use dark mode if the diagram format has it.
If the diagram format has no dark mode, use the application theme.

Show the part in the chat first.
Only in the reply for the last part, add a short explanation of how all the parts connect.
Give the necessary information from each part in sequence. Do not add new information.
If a diagram helps to show the full path, include one in the last reply.
Show it even if other parts have diagrams. Do not show a separate diagram for the last part.
Then stop without a form or a typed prompt.

If there are more parts, use `ask_user` to show a checkpoint.
Use one string field for the `Next` selection and free-text questions. Do not use `Next` as the preset value.
If `ask_user` is not available, tell the user to write `next` or a question.

Show the next part only if the user selects `Next` or tells you to continue.
If the user sends a question, give the answer for the same part.
Show the checkpoint again only if there are more parts. If the user cancels the form, stop.

Do not change files, settings, or other data. Do not give a quiz unless the user tells you to do so.
