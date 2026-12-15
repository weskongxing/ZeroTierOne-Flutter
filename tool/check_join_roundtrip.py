"""Exercise two disposable SDK nodes. No saved identities or real networks."""
import json, os, socket, subprocess, sys, tempfile, time
from contextlib import contextmanager
from pathlib import Path

@contextmanager
def node(exe):
    with tempfile.TemporaryDirectory() as directory, socket.socket() as server:
        server.bind(('127.0.0.1', 0))
        server.listen()
        server.settimeout(10)
        token = os.urandom(16).hex()
        proc = subprocess.Popen([exe, '--workdir', directory, '--ipc-port',
            str(server.getsockname()[1]), '--token', token, '--parent-pid', str(os.getpid())])
        try:
            conn, _ = server.accept()
            conn.settimeout(6)
            with conn, conn.makefile('rb') as stream:
                hello = json.loads(stream.readline())
                assert hello['token'] == token
                yield hello['nodeIdHex'], conn, stream
                conn.sendall(b'{"cmd":"shutdown"}\n')
                assert proc.wait(timeout=5) == 0
        finally:
            if proc.poll() is None:
                proc.kill()
                proc.wait()

def join(conn, stream, nwid):
    conn.sendall((json.dumps(dict(cmd='connect',networkIdHex=nwid))+'\n').encode())
    start = time.monotonic()
    while time.monotonic() - start < 35:
        snap = json.loads(stream.readline())
        status = (snap.get('liveNetworkDetail') or {}).get('status')
        print(round(time.monotonic()-start,1), snap['nodeOnline'],status,len(snap['peers']),flush=True)
        if snap['nodeOnline'] and status == 'NOT_FOUND':
            assert snap['activeNetworkIdHex'] == nwid
            return
    raise TimeoutError('No response to configuration request')

if __name__ == '__main__':
    binary = str(Path(sys.argv[1]).resolve())
    with node(binary) as (a, sa, fa), node(binary) as (b, sb, fb):
        assert a != b
        # A non-controller node replies UNSUPPORTED_OPERATION, mapped to NOT_FOUND.
        join(sa,fa,a+'000001')
        join(sb,fb,a+'000002')
    print('Two-node configuration round trip passed')
