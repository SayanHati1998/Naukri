import asyncio
from playwright.async_api import async_playwright
from playwright_stealth import stealth_async

async def scrape_naukri_details(username, password, search_url):
    async with async_playwright() as p:
        # Launching a real browser instance to avoid detection
        browser = await p.chromium.launch(headless=False) # Headless=False for debugging
        context = await browser.new_context(user_agent="Mozilla/5.0...")
        page = await context.new_page()
        await stealth_async(page)

        # 1. Login Logic
        await page.goto("https://www.naukri.com/recruit/login")
        await page.fill("input[name='emailId']", username)
        await page.fill("input[name='password']", password)
        await page.click("button[type='submit']")
        await page.wait_for_load_state("networkidle")

        # 2. Go to your Filtered URL
        await page.goto(search_url)

        # 3. Intercept Hidden Contact API
        # We listen to the background network traffic to catch phone numbers
        candidate_data = []

        async def intercept_response(response):
            if "resdex/api/v1/profile/detail" in response.url:
                data = await response.json()
                # 'data' contains the hidden contact info that doesn't show on front portal
                candidate_data.append(data)

        page.on("response", intercept_response)

        # 4. Trigger the 'View Contact' for the list
        # This will simulate clicking 'View' on every profile in the list
        await page.evaluate("""() => {
            const buttons = document.querySelectorAll('.view-contact-button');
            buttons.forEach(btn => btn.click());
        }""")

        await asyncio.sleep(5) # Wait for network responses
        await browser.close()
        return candidate_data