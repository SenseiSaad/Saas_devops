'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { register, TOKEN_KEY, REFRESH_KEY } from '../../lib/api';

export default function Register() {
  const router = useRouter();
  const [username, setUsername] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError('');
    const res = await register(username, email, password);
    if (res.ok) {
      const loginRes = await fetch(`${process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000'}/api/auth/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ username, password }),
      });
      if (loginRes.ok) {
        const data = await loginRes.json();
        localStorage.setItem(TOKEN_KEY, data.access);
        localStorage.setItem(REFRESH_KEY, data.refresh);
        router.push('/tasks');
      } else {
        router.push('/login');
      }
    } else {
      const data = await res.json();
      setError(JSON.stringify(data));
    }
  }

  return (
    <div className="container">
      <div className="card">
        <h1>Register</h1>
        <form onSubmit={handleSubmit}>
          <input placeholder="Username" value={username} onChange={(e) => setUsername(e.target.value)} required />
          <input type="email" placeholder="Email" value={email} onChange={(e) => setEmail(e.target.value)} required />
          <input type="password" placeholder="Password (min 8)" value={password} onChange={(e) => setPassword(e.target.value)} required />
          {error && <p className="error">{error}</p>}
          <button type="submit">Register</button>
        </form>
        <p style={{ marginTop: '1rem' }}>Have an account? <a href="/login">Login</a></p>
      </div>
    </div>
  );
}
