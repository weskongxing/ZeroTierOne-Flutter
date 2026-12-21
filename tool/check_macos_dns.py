"""Exercise an authorized macOS network using the installed core, without saving preferences.

Run with the UI disconnected. Uses the existing local identity and temporarily changes
system DNS and managed routes. Does not enable a default route.
"""
import argparse
import ipaddress
import json
import os
from pathlib import Path
import re
import secrets
import socket
import subprocess
import time


def output(*args, stdin=None):
    return subprocess.check_output(args, input=stdin, text=True, timeout=10)


def resolver_keys():
    return output('scutil', stdin='list .*zerotierOneFlutter.*DNS\n').strip()


def configuration():
    routes = output('netstat', '-rn', '-f', 'inet').splitlines()
    return (output('scutil', '--dns'), resolver_keys(), output('ifconfig', '-l'),
            [line for line in routes if line.startswith('default') or 'utun' in line])


def run(args):
    if not re.fullmatch('[0-9a-fA-F]{16}', args.network) or not int(args.network, 16):
        raise ValueError('Expected a nonzero 16-digit network ID')
    if any(p.endswith('/zerotier-core') for p in output('ps', '-axo', 'comm').splitlines()):
        raise RuntimeError('Disconnect the client first')
    before = configuration()
    if 'zerotierOneFlutter' in before[1]:
        raise RuntimeError('Existing ZeroTier resolver detected')
    token = secrets.token_hex(16)
    with socket.socket() as server:
        server.bind(('127.0.0.1', 0))
        server.listen()
        server.settimeout(10)
        process = subprocess.Popen([args.core, '--workdir', args.workdir, '--ipc-port',
                                    str(server.getsockname()[1]), '--token', token,
                                    '--parent-pid', str(os.getpid())])
        try:
            conn, _ = server.accept()
            conn.settimeout(15)
            with conn, conn.makefile('rb') as stream:
                assert json.loads(stream.readline())['token'] == token
                modes = ['NO_DNS', 'NETWORK_DNS', 'CUSTOM_DNS', 'NO_DNS', 'CUSTOM_DNS']
                for i, mode in enumerate(modes):
                    request = dict(cmd='reconfigure' if i else 'connect',
                                   networkIdHex=args.network.lower(), dnsMode=mode,
                                   customDnsServers=[str(args.server)], routeViaZeroTier=False)
                    conn.sendall((json.dumps(request) + '\n').encode())
                    start = time.monotonic()
                    while time.monotonic() - start < 25:
                        snapshot = json.loads(stream.readline())
                        if snapshot['connectionState'] == 'ERROR':
                            raise RuntimeError(snapshot['lastError'])
                        if snapshot['connectionState'] != 'CONNECTED':
                            continue
                        if time.monotonic() - start < 1:
                            continue
                        dns, keys, _, _ = configuration()
                        if mode == 'NO_DNS' and (dns, keys) != before[:2]:
                            continue
                        if mode == 'CUSTOM_DNS':
                            # The test server may also be the physical interface's resolver.
                            # Require the new, higher-priority resolver, not a substring match.
                            primary = dns.split('resolver #2', 1)[0]
                            if (keys == before[1] or 'Supplemental' not in primary or
                                    'nameserver[0] : ' + str(args.server) not in [line.strip() for line in primary.splitlines()]):
                                continue
                        if mode == 'NETWORK_DNS':
                            detail = snapshot.get('liveNetworkDetail') or {}
                            advertised = detail.get('dnsServers', [])
                            if advertised and (keys == before[1] or not all(s in dns for s in advertised)):
                                continue
                            domain = detail.get('dnsDomain')
                            if domain:
                                key = next((line.split(' = ', 1)[-1] for line in keys.splitlines()
                                            if 'zerotierOneFlutter' in line), None)
                                if not key or domain not in output('scutil', stdin='show ' + key + '\n'):
                                    continue
                            print('Network DNS server count:', len(advertised))
                            if not advertised:
                                print('No network resolver supplied. Checking system fallback only.')
                        break
                    else:
                        raise TimeoutError('Mode did not take effect: ' + mode)
                    if 'ip_address:' not in output('dscacheutil', '-q', 'host', '-a', 'name', args.host):
                        raise RuntimeError('System lookup failed: ' + mode)
                    print(mode, 'lookup passed', flush=True)
                if not args.crash:
                    conn.sendall(b'{"cmd":"disconnect"}\n{"cmd":"shutdown"}\n')
                    assert process.wait(timeout=8) == 0
                else:
                    process.kill()
        finally:
            if process.poll() is None:
                process.kill()
            process.wait()
            for _ in range(30):
                if before == configuration():
                    print('DNS, interfaces and IPv4 tunnel routes restored')
                    break
                time.sleep(.25)
            else:
                raise RuntimeError('Network configuration did not return to baseline')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('network')
    parser.add_argument('server', type=ipaddress.ip_address)
    parser.add_argument('--host', default='example.org')
    parser.add_argument('--core', default='/Applications/ZeroTier One Flutter.app/Contents/MacOS/zerotier-core')
    parser.add_argument('--workdir', type=Path, default=Path.home() /
                        'Library/Application Support/com.zerotier.one.zerotierOneFlutter')
    parser.add_argument('--crash', action='store_true')
    run(parser.parse_args())
