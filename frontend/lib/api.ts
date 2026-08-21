const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000';

export const TOKEN_KEY = 'access_token';
export const REFRESH_KEY = 'refresh_token';

export type Task = {
  id: number;
  title: string;
  description: string;
  status: 'todo' | 'in_progress' | 'done';
  owner: { id: number; username: string; email: string };
  created_at: string;
  updated_at: string;
};

export function getToken(): string | null {
  if (typeof window === 'undefined') return null;
  return localStorage.getItem(TOKEN_KEY);
}

async function refreshToken(): Promise<boolean> {
  const refresh = localStorage.getItem(REFRESH_KEY);
  if (!refresh) return false;
  const res = await fetch(`${API_URL}/api/auth/refresh`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ refresh }),
  });
  if (!res.ok) return false;
  const data = await res.json();
  localStorage.setItem(TOKEN_KEY, data.access);
  return true;
}

export async function apiFetch(path: string, options: RequestInit = {}): Promise<Response> {
  const headers = new Headers(options.headers);
  if (!(options.body instanceof FormData)) headers.set('Content-Type', 'application/json');
  const token = getToken();
  if (token) headers.set('Authorization', `Bearer ${token}`);

  let res = await fetch(`${API_URL}${path}`, { ...options, headers });

  if (res.status === 401 && path !== '/api/auth/login' && path !== '/api/auth/register') {
    const refreshed = await refreshToken();
    if (refreshed) {
      headers.set('Authorization', `Bearer ${getToken()}`);
      res = await fetch(`${API_URL}${path}`, { ...options, headers });
    }
  }
  return res;
}

export async function register(username: string, email: string, password: string) {
  return apiFetch('/api/auth/register', {
    method: 'POST',
    body: JSON.stringify({ username, email, password, password_confirm: password }),
  });
}

export async function login(username: string, password: string) {
  return apiFetch('/api/auth/login', {
    method: 'POST',
    body: JSON.stringify({ username, password }),
  });
}

export async function fetchTasks(): Promise<Task[]> {
  const res = await apiFetch('/api/tasks');
  if (!res.ok) throw new Error('Failed to load tasks');
  return res.json();
}

export async function createTask(title: string, description: string, status: string) {
  return apiFetch('/api/tasks', {
    method: 'POST',
    body: JSON.stringify({ title, description, status }),
  });
}

export async function updateTask(id: number, data: Partial<Task>) {
  return apiFetch(`/api/tasks/${id}`, {
    method: 'PUT',
    body: JSON.stringify(data),
  });
}

export async function deleteTask(id: number) {
  return apiFetch(`/api/tasks/${id}`, { method: 'DELETE' });
}
