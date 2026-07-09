

# Setup 
1. **Install dependencies:**
  ```bash
    npm install
    cd frontend
    npm install
    cd ..
  ```

2. **Run the backend server:**
   ```bash
   npm run start:backend
   ```
   The backend runs on [http://localhost:4000](http://localhost:4000)

   ![Backend execution logs example](./images/backend-execution-logs-example.png)

3. **Run the frontend app:**

   Open a second terminal.

   ```bash
   npm run start:frontend
   ```
   The frontend runs on [http://localhost:5173](http://localhost:5173)

   ![Frontend execution logs example](./images/frontend-execution-logs-example.png)

4. **Run the tests (optional):**

   Open a third terminal.

   ```bash
   npm run test
   ```

   ![Tests execution logs example](./images/tests-execution-logs-example.png)

5. **Usage:**
   - Register a new account or log in with an existing one (`sandra`/`sandra`)).
   - Browse books, add favorites, and enjoy the app!

6. Update `./.vscode/mcp.json` to the path of the mcp server

# Test Out the MCP Server in Agent Mode

1. Open GitHub Copilot Chat.
2. In the prompt add the entire codebase using `#codebase` in the context since this is a small application.
3. Add the below prompt to utilize the mcp server to provide information to fill in the books.json with the date and description.

```prompt
can you update #file:books.json (without any script) to add the date and a description by using the information provided by the book-database MCP server?
```

4. Let's Copilot work on it and explain what is happening in the chat pannel. You may have to approve interactions with the mcp calls.

5. Ask copilot to diplay more information about a book.

```prompt
Can you display more information about a book (date, summary, and author)? We can maybe use a new component to display the book details outside the list.
```

6. Explore the code changes