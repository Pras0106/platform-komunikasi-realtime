import { useEffect, useState } from "react";
import { Presence, Socket } from "phoenix";
import { BillingView } from "./components/BillingView";
import { ChatView } from "./components/ChatView";
import { CollaborativeEditorView } from "./components/CollaborativeEditorView";
import { KanbanView } from "./components/KanbanView";
import { LoginView } from "./components/LoginView";
import { Sidebar } from "./components/Sidebar";
import { phoenixApi, railsApi } from "./services/api";
import {
  createPhoenixSocket,
  extractPresenceList,
} from "./services/phoenixSocket";
import type {
  AuthSession,
  ChatRoom,
  NavTab,
  PlanTier,
  PresenceUser,
} from "./types";

const SESSION_STORAGE_KEY = "acme_collab_session_v1";

export function App() {
  const [session, setSession] = useState<AuthSession | null>(() => {
    try {
      const raw = localStorage.getItem(SESSION_STORAGE_KEY);
      return raw ? (JSON.parse(raw) as AuthSession) : null;
    } catch {
      return null;
    }
  });

  const [socket, setSocket] = useState<Socket | null>(null);
  const [activeTab, setActiveTab] = useState<NavTab>("chat");
  const [rooms, setRooms] = useState<ChatRoom[]>([]);
  const [activeRoomId, setActiveRoomId] = useState<string | null>(null);
  const [onlineUsers, setOnlineUsers] = useState<PresenceUser[]>([]);

  const handleLoginSuccess = (newSession: AuthSession) => {
    localStorage.setItem(SESSION_STORAGE_KEY, JSON.stringify(newSession));
    setSession(newSession);
  };

  const handleLogout = () => {
    localStorage.removeItem(SESSION_STORAGE_KEY);
    socket?.disconnect();
    setSocket(null);
    setSession(null);
    setRooms([]);
    setOnlineUsers([]);
  };

  const handleSwitchDemoUser = async (email: string) => {
    try {
      const newSession = await railsApi.demoLogin(email);
      socket?.disconnect();
      handleLoginSuccess(newSession);
    } catch (err) {
      console.error("Failed to switch demo user:", err);
    }
  };

  const handlePlanUpdated = (newTier: PlanTier) => {
    setSession((prev) => {
      if (!prev) return prev;
      const updated: AuthSession = {
        ...prev,
        workspace: { ...prev.workspace, plan_tier: newTier },
      };
      localStorage.setItem(SESSION_STORAGE_KEY, JSON.stringify(updated));
      return updated;
    });
  };

  useEffect(() => {
    if (!session) return;

    const phxSocket = createPhoenixSocket(session.token);
    setSocket(phxSocket);

    const wsChannel = phxSocket.channel(`workspace:${session.workspace.id}`, {});
    const wsPresence = new Presence(wsChannel);
    wsPresence.onSync(() => {
      setOnlineUsers(extractPresenceList(wsPresence));
    });
    wsChannel.join();

    phoenixApi
      .getRooms(session.token)
      .then(({ rooms: fetchedRooms }) => {
        setRooms(fetchedRooms);
        if (fetchedRooms.length > 0) {
          setActiveRoomId((prev) => prev || fetchedRooms[0].id);
        }
      })
      .catch((err) => {
        console.error("Failed to load rooms from Phoenix:", err);
      });

    return () => {
      wsChannel.leave();
      phxSocket.disconnect();
    };
  }, [session?.token, session?.workspace.id]);

  const handleCreateRoom = async (name: string) => {
    if (!session) return;
    const { room } = await phoenixApi.createRoom(session.token, name);
    setRooms((prev) => [...prev, room]);
    setActiveRoomId(room.id);
    setActiveTab("chat");
  };

  if (!session) {
    return <LoginView onSuccess={handleLoginSuccess} />;
  }

  const activeRoom = rooms.find((r) => r.id === activeRoomId) || null;

  return (
    <div className="flex h-screen w-screen overflow-hidden bg-slate-950 text-slate-100">
      <Sidebar
        workspace={session.workspace}
        currentUser={session.user}
        activeTab={activeTab}
        onSelectTab={setActiveTab}
        rooms={rooms}
        activeRoomId={activeRoomId}
        onSelectRoom={setActiveRoomId}
        onCreateRoom={handleCreateRoom}
        onlineUsers={onlineUsers}
        onSwitchDemoUser={handleSwitchDemoUser}
        onLogout={handleLogout}
      />

      {activeTab === "chat" && (
        <ChatView
          socket={socket}
          room={activeRoom}
          currentUser={session.user}
        />
      )}

      {activeTab === "kanban" && (
        <KanbanView
          token={session.token}
          onGoToBilling={() => setActiveTab("billing")}
        />
      )}

      {activeTab === "docs" && (
        <CollaborativeEditorView
          token={session.token}
          socket={socket}
          currentUser={session.user}
        />
      )}

      {activeTab === "billing" && (
        <BillingView
          token={session.token}
          onPlanUpdated={handlePlanUpdated}
        />
      )}
    </div>
  );
}

export default App;
