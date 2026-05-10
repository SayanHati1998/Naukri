# Use the official Microsoft Playwright image (it has Chrome pre-installed)
    FROM mcr.microsoft.com/playwright:v1.43.0-jammy

    WORKDIR /app
    COPY . /app

    RUN pip install -r requirements.txt
    # Ensure browsers are ready
    RUN playwright install chromium

    EXPOSE 8000
    CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
    ```

### Step 2: Push to GitHub
1.  Create a private repository on GitHub.
2.  Upload your `main.py`, `requirements.txt`, and `Dockerfile`.
    *   *Note: Do not upload your actual Naukri password. We will add that as a "Secret" in Azure later.*

### Step 3: Deploy to Azure App Service
1.  Log in to the **Azure Portal**.
2.  Search for **"Web App + Database"** (to include the SQL part for caching).
3.  **Basics**:
    *   **Runtime Stack**: Select **Docker Container**.
    *   **Operating System**: Linux.
4.  **Docker Tab**:
    *   **Options**: Single Container.
    *   **Image Source**: GitHub.
    *   Connect your GitHub account and select your repository.

### Step 4: Add Your Credentials (Environment Variables)
To keep your Naukri account safe, go to your Web App in Azure:
1.  Go to **Settings** > **Configuration** (or **Environment Variables**).
2.  Add two new application settings:
    *   `NAUKRI_EMAIL` = your_email@example.com
    *   `NAUKRI_PASSWORD` = your_secure_password
3.  Click **Save**.

---

### Step 5: Access Your Link
Once Azure finishes "building" the container (it usually takes 3–5 minutes for the first run):
1.  Go to the **Overview** page of your Web App.
2.  You will see a **Default Domain** link (e.g., `[https://naukri-bridge-xyz.azurewebsites.net](https://naukri-bridge-xyz.azurewebsites.net)`).
3.  Click that link—your website is now live.

### What happens when you open the link?
*   The website will ask you for filters (Skills, Location).
*   In the background, the Azure server will spin up a hidden Chrome browser.
*   It will log into Naukri, apply the filters, and "read in-between" the candidate profiles.
*   The 7,800 details will start appearing in your custom table.

---

**⚠️ A Final Check on Credits:**
Before you run the "Read All" process, check your Naukri dashboard. If you have 7,800 candidates and only 1,000 credits, the script will stop once the credits hit zero. I recommend testing the script on **5 candidates first** to ensure the phone numbers are appearing correctly on your dashboard before running the full batch.

Do you have an active Azure subscription through your university, or would you like to see a free alternative like **Railway.app**?