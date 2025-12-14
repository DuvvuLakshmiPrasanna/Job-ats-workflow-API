const app = require('./src/app');
const initializeDatabase = require('./src/config/initializeDatabase');

const PORT = process.env.PORT || 3000;

async function startServer() {
  try {
    console.log('========================================');
    console.log('ATS API - Starting...');
    console.log('========================================\n');

    // Initialize database
    console.log('Initializing database...');
    const dbOk = await initializeDatabase();
    if (dbOk) {
      console.log('✓ Database initialized\n');
    } else {
      console.warn('⚠️ Database not initialized. Starting server in degraded mode.');
      console.warn('⚠️ Some endpoints will return errors until the database is available.');
    }

    // Start server
    app.listen(PORT, () => {
      console.log('========================================');
      console.log(`✓ ATS API running on http://localhost:${PORT}`);
      console.log('========================================');
      console.log('\nEndpoints:');
      console.log('  GET    /health                          - Health check');
      console.log('  POST   /auth/register                   - Register user');
      console.log('  POST   /auth/login                      - Login user');
      console.log('  GET    /jobs                            - Get all jobs');
      console.log('  POST   /jobs                            - Create job (recruiter)');
      console.log('  GET    /jobs/:jobId                     - Get job details');
      console.log('  PUT    /jobs/:jobId                     - Update job (recruiter)');
      console.log('  DELETE /jobs/:jobId                     - Delete job (recruiter)');
      console.log('  POST   /applications/submit             - Submit application (candidate)');
      console.log('  PUT    /applications/:id/stage          - Change stage (recruiter/manager)');
      console.log('  GET    /applications/:id                - Get application');
      console.log('  GET    /applications/job/:jobId/apps    - Get job applications (recruiter)');
      console.log('  GET    /applications/my-applications    - Get my applications (candidate)');
      console.log('========================================\n');
    });
  } catch (error) {
    console.error('Failed to start server:', error);
    process.exit(1);
  }
}

startServer();
