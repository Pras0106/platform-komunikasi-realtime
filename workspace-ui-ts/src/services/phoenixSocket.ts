import { Presence, Socket } from "phoenix";
import type { PresenceUser } from "../types";

export const PHOENIX_WS_URL =
  import.meta.env.VITE_PHOENIX_WS_URL || "ws://localhost:4000/socket";

export function createPhoenixSocket(token: string): Socket {
  const socket = new Socket(PHOENIX_WS_URL, {
    params: { token },
  });
  socket.connect();
  return socket;
}

export function extractPresenceList(presence: Presence): PresenceUser[] {
  const users: PresenceUser[] = [];
  presence.list((_id, { metas }) => {
    if (metas && metas.length > 0) {
      const latest = metas[metas.length - 1] as PresenceUser;
      users.push(latest);
    }
  });
  return users;
}
