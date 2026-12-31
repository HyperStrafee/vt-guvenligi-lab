import asyncio, os, datetime
from aiosmtpd.controller import Controller
DROP = os.path.join(os.path.dirname(__file__), "MAIL_DROP")
os.makedirs(DROP, exist_ok=True)
class H:
    async def handle_DATA(self, server, session, envelope):
        ts = datetime.datetime.now().strftime("%Y%m%d_%H%M%S_%f")
        p = os.path.join(DROP, f"mail_{ts}.eml")
        with open(p, "wb") as f: f.write(envelope.content)
        print(f"[MAIL] alindi -> {p}  (from={envelope.mail_from} to={envelope.rcpt_tos})", flush=True)
        return "250 Message accepted for delivery"
c = Controller(H(), hostname="127.0.0.1", port=25)
c.start()
print("[SMTP] 127.0.0.1:25 dinleniyor, drop:", DROP, flush=True)
import time
while True: time.sleep(3600)
