import tempfile,subprocess,threading,sys,os
from pathlib import Path
from harbor_server import server
root=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as work:
    with server(Path(work)/"test.sqlite",0) as app:
        thread=threading.Thread(target=app.serve_forever,daemon=True)
        thread.start()
        try:
            cmd=[sys.argv[1],"--path",str(root/"game"),"--script",str(root/"tools"/"online50.gd"),"--quit-after","650","--",str(app.server_port)]
            if len(sys.argv)>2:cmd[1:3]=["--main-pack",str(Path(sys.argv[2]).resolve())]
            run=subprocess.run(cmd,env=dict(os.environ,APPDATA=work),timeout=70)
            sys.exit(run.returncode)
        finally:
            app.shutdown()
            thread.join()
