import asyncio, sys
from playwright.async_api import async_playwright
async def main():
    async with async_playwright() as p:
        b = await p.chromium.launch()
        for name, w, h, scheme in (("desk", 1280, 800, "light"), ("phone", 400, 860, "dark")):
            pg = await b.new_page(viewport={"width": w, "height": h}, color_scheme=scheme)
            errs = []
            pg.on("console", lambda m: errs.append(m.text) if m.type == "error" else None)
            pg.on("pageerror", lambda e: errs.append(str(e)))
            html = open("anima_living_world.html").read()
            await pg.set_content("<!doctype html><html><head><meta charset=utf-8><meta name=viewport content='width=device-width,initial-scale=1'></head><body>" + html + "</body></html>", wait_until="load")
            await pg.wait_for_timeout(1500)
            if name == "desk":
                await pg.mouse.click(640, 400)
                await pg.click("#tabBand")
            await pg.screenshot(path=f"shot_{name}.png")
            print(name, "errors:", errs[:5])
        await b.close()
asyncio.run(main())
