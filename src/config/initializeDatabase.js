const sequelize = require('./database');
const { User, Company, Job, Application, ApplicationHistory } = require('../models');

async function initializeDatabase() {
  try {
    await sequelize.authenticate();
    console.log('Database connection authenticated successfully');

    await sequelize.sync({ alter: process.env.NODE_ENV === 'development' });
    console.log('Database synchronized successfully');
    return true;
  } catch (error) {
    console.error('Database initialization failed:', error);
    console.warn('Running in degraded mode: database unavailable. Set DATABASE_URL and start Postgres for full functionality.');
    return false;
  }
}

module.exports = initializeDatabase;
