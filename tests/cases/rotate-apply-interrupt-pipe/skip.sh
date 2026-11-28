# A shell started with SIGPIPE ignored cannot trap it (POSIX), and CI runners start jobs that way.
# Then `kill -PIPE` is a no-op and the helper is never interrupted; skip rather than test nothing.
sh -c 'trap "exit 7" PIPE; kill -PIPE $$; exit 0'; [ $? -ne 7 ]
