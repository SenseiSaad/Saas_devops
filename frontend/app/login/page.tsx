'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { login, TOKEN_KEY, REFRESH_KEY } from '../../lib/api';

export default function Login() {
  const router = useRouter();
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError('');
    const res = await login(username, password);
    if (res.ok) {
      const data = await res.json();
      localStorage.setItem(TOKEN_KEY, data.access);
      localStorage.setItem(REFRESH_KEY, data.refresh);
      router.push('/tasks');
    } else {
      setError('Invalid credentials');
    }
  }

  return (
    <div className="container">
      <div className="card">
        <h1>Login</h1>
        <form onSubmit={handleSubmit}>
          <input placeholder="Username" value={username} onChange={(e) => setUsername(e.target.value)} required />
          <input type="password" placeholder="Password" value={password} onChange={(e) => setPassword(e.target.value)} required />
          {error && <p className="error">{error}</p>}
          <button type="submit">Login</button>
        </form>
        <p style={{ marginTop: '1rem' }}>No account? <a href="/register">Register</a></p>
      </div>
    </div>
  );
}
