The set-up, what it keeps to and the end are those of `docs/trf/2026-12-26T17:19:01.966726261Z/epic-1-checks.md`, run anew for this file, with its functions. After it, run these commands too, for bash, the four spaces before each line no part of them: they make a service that does not know `check copy`, of the older revision 21746808, in `$S/old`, and a script that knows nothing it is asked, in `$S/404.py`.

    git clone -q $W $S/old; git -C $S/old checkout -q 21746808; cp -a $R/service/deps $S/old/service/deps; ln -s $R/.relate $S/old/.relate
    cp $W/docs/records-service.place $S/old/docs/; rm -rf $S/old/records/store; (cd $S/old/service && $S/in mix compile)
    cat >$S/404.py <<'END'
    from http.server import BaseHTTPRequestHandler, HTTPServer
    class Answer(BaseHTTPRequestHandler):
        def do_GET(self):
            self.rfile.read(int(self.headers.get("Content-Length", 0)))
            self.send_response(404); self.end_headers(); self.wfile.write(b'{"error":"no such thing here"}')
        do_POST = do_PUT = do_GET
    HTTPServer(("127.0.0.1", 4900), Answer).serve_forever()
    END

1. Run `stop; W=$S/old start; whole; check; check --json`, so that the service does not know what recs-db asks: each time it says, in one line on standard error, "the service answered 404: " and then the service's answer as it gave it, which holds "nothing at /checks/copy", with nothing on standard output and exit status 3, as `UI-151: The reply recs-db gives when the service cannot be reached or fails` and `IO-182: Exit statuses and streams of recs-db` say.
2. Run `stop`, then `$S/in python3 $S/404.py 2>/dev/null & V=$!; sleep 1`, then `check`, `db proposals`, `db search loan` and `db check citations`, each with its exit status: each says, in one line on standard error, `the service answered 404: {"error":"no such thing here"}`, with nothing on standard output and exit status 3, as `UI-151: The reply recs-db gives when the service cannot be reached or fails` and `IO-182: Exit statuses and streams of recs-db` say.
3. Run `hold first`, then `db show UC-9999`, so that the service knows what recs-db asks, and holds no such record: the answer is on standard output, with nothing on standard error and exit status 1, and does not say "the service answered", as `IO-182: Exit statuses and streams of recs-db` says of a record not held.
