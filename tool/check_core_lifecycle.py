"""Check IPC state transitions using a disposable identity."""
import json
import sys
import time
from pathlib import Path

from check_join_roundtrip import node


def exercise(binary):
    with node(binary) as (identity, sock, stream):
        def send(cmd, **kwargs):
            sock.sendall((json.dumps(dict(cmd=cmd, **kwargs)) + '\n').encode())

        def until(predicate):
            deadline = time.monotonic() + 10
            while time.monotonic() < deadline:
                state = json.loads(stream.readline())
                if predicate(state):
                    return state
            raise TimeoutError('Expected snapshot missing')

        def idle(state):
            if state['connectionState'] != 'DISCONNECTED':
                return False
            assert state['activeNetworkIdHex'] is None and not state['nodeOnline']
            return True

        send('disconnect')
        until(idle)
        for invalid in ['', '0' * 16, identity + '00000g', identity + '0000010']:
            send('connect', networkIdHex=invalid)
            assert idle(until(lambda s: True)), 'Malformed ID changed state'

        for suffix in ['000001', '000002', '000001']:
            network = identity + suffix
            send('connect', networkIdHex=network)
            until(lambda s: s['activeNetworkIdHex'] == network)
            send('reconfigure', networkIdHex=identity + '000003')
            send('snapshot')
            send('disconnect')

            def check(state):
                if idle(state):
                    return True
                assert state['activeNetworkIdHex'] == network, 'Stale update changed network'
                return False

            until(check)
        print('Core lifecycle passed')


if __name__ == '__main__':
    exercise(str(Path(sys.argv[1]).resolve()))
