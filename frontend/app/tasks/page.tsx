'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import {
  fetchTasks, createTask, updateTask, deleteTask,
  getToken, Task, TOKEN_KEY, REFRESH_KEY,
} from '../../lib/api';

export default function Tasks() {
  const router = useRouter();
  const [tasks, setTasks] = useState<Task[]>([]);
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [status, setStatus] = useState('todo');
  const [error, setError] = useState('');

  useEffect(() => {
    if (!getToken()) { router.push('/login'); return; }
    load();
  }, [router]);

  async function load() {
    try { setTasks(await fetchTasks()); }
    catch (e) { setError('Failed to load tasks'); }
  }

  async function handleCreate(e: React.FormEvent) {
    e.preventDefault();
    setError('');
    const res = await createTask(title, description, status);
    if (res.ok) {
      setTitle(''); setDescription(''); setStatus('todo');
      load();
    } else { setError('Could not create task'); }
  }

  async function handleDelete(id: number) {
    await deleteTask(id);
    load();
  }

  async function handleStatus(id: number, s: string) {
    await updateTask(id, { status: s as Task['status'] });
    load();
  }

  function logout() {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(REFRESH_KEY);
    router.push('/login');
  }

  return (
    <div className="container">
      <div className="nav">
        <h1>My Tasks</h1>
        <button className="danger" onClick={logout}>Logout</button>
      </div>
      {error && <p className="error">{error}</p>}

      <div className="card">
        <form onSubmit={handleCreate}>
          <input placeholder="Task title" value={title} onChange={(e) => setTitle(e.target.value)} required />
          <input placeholder="Description" value={description} onChange={(e) => setDescription(e.target.value)} />
          <select value={status} onChange={(e) => setStatus(e.target.value)}>
            <option value="todo">To Do</option>
            <option value="in_progress">In Progress</option>
            <option value="done">Done</option>
          </select>
          <button type="submit">Add Task</button>
        </form>
      </div>

      {tasks.map((t) => (
        <div className="card" key={t.id}>
          <div className="nav">
            <strong>{t.title}</strong>
            <span className="tag">{t.status}</span>
          </div>
          <p>{t.description}</p>
          <div className="nav">
            <select value={t.status} onChange={(e) => handleStatus(t.id, e.target.value)}>
              <option value="todo">To Do</option>
              <option value="in_progress">In Progress</option>
              <option value="done">Done</option>
            </select>
            <button className="danger" onClick={() => handleDelete(t.id)}>Delete</button>
          </div>
        </div>
      ))}

      {tasks.length === 0 && <p>No tasks yet.</p>}
    </div>
  );
}
