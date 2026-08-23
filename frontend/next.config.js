/** @type {import('next').NextConfig} */
const nextConfig = {
  // Static export: the Next.js app is fully client-side (JWT in localStorage,
  // runtime API calls), so it can be served from S3 + CloudFront.
  output: 'export',
  distDir: '.next',
  env: {
    NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000',
  },
};

module.exports = nextConfig;
