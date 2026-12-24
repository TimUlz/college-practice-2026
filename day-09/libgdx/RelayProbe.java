import com.badlogic.gdx.Net.Protocol;
import com.badlogic.gdx.net.NetJavaSocketImpl;
import com.badlogic.gdx.net.SocketHints;
import java.io.*;
import java.net.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;

/** A single request on a worker and bounded delivery to the render thread. */
public final class RelayProbe {
    private final BlockingQueue<Integer> replies = new ArrayBlockingQueue<>(4);
    private final AtomicInteger score = new AtomicInteger(0);

    private void request(int port) throws IOException {
        SocketHints hints = new SocketHints();
        hints.connectTimeout = 2000;
        hints.socketTimeout = 2000;
        var peer = new NetJavaSocketImpl(Protocol.TCP, "127.0.0.1", port, hints);
        try {
            var out = new DataOutputStream(peer.getOutputStream());
            out.writeByte(1); // protocol version
            out.writeByte(2); // read beacon count
            out.flush();
            var in = new DataInputStream(peer.getInputStream());
            if (in.readUnsignedByte()!=1) throw new IOException("version");
            int count = in.readUnsignedByte();
            if (count>8 || !replies.offer(count)) throw new IOException("invalid snapshot");
        } finally {peer.dispose();}
    }
    public void render() {
        Integer next = replies.poll();
        if (next != null) score.set(next);
    }
    public static void main(String[] args) throws Exception {
        var probe = new RelayProbe();
        var pool = Executors.newFixedThreadPool(2);
        try (var listener = new ServerSocket(0,1,InetAddress.getByName("127.0.0.1"))) {
            listener.setSoTimeout(3000);
            var server = pool.submit(() -> {
                try (var client = listener.accept()) {
                    client.setSoTimeout(2000);
                    var in = new DataInputStream(client.getInputStream());
                    if (in.readUnsignedByte()!=1 || in.readUnsignedByte()!=2) throw new IOException("packet");
                    Thread.sleep(150);
                    client.getOutputStream().write(new byte[]{1,8});
                }
                return true;
            });
            var worker = pool.submit(() -> {probe.request(listener.getLocalPort()); return true;});
            int ticks=0;
            while (!worker.isDone() && ticks<500) {
                probe.render();
                ticks++;
                Thread.sleep(8);
            }
            worker.get(4,TimeUnit.SECONDS);
            server.get(4,TimeUnit.SECONDS);
            probe.render();
            if (probe.score.get()!=8 || ticks<2) throw new AssertionError();
            System.out.println("PASS TCP version=1 count=8 nonblocking render ticks="+ticks);
        } finally {pool.shutdownNow();}
    }
}
