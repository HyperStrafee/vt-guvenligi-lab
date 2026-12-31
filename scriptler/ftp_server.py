from pyftpdlib.authorizers import DummyAuthorizer
from pyftpdlib.handlers import FTPHandler
from pyftpdlib.servers import FTPServer
import os
DROP = os.path.join(os.path.dirname(__file__), "EXFIL_DROP")
os.makedirs(DROP, exist_ok=True)
auth = DummyAuthorizer()
auth.add_user("hacker", "Parola123!", DROP, perm="elradfmwMT")
h = FTPHandler; h.authorizer = auth
h.passive_ports = range(60000, 60010)
srv = FTPServer(("127.0.0.1", 21), h)
print("[FTP] 127.0.0.1:21 dinleniyor, drop:", DROP, flush=True)
srv.serve_forever()
