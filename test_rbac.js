// Test script for RBAC system
const axios = require('axios');

const BASE_URL = 'http://localhost:5000';

// Test users
const testUsers = {
  admin: { email: 'admin@brightbuy.com', password: 'password123' },
  staff: { email: 'staff@brightbuy.com', password: 'password123' },
  customer: { email: 'customer@brightbuy.com', password: 'password123' }
};

async function testLogin(userType) {
  try {
    console.log(`\n🔐 Testing ${userType} login...`);
    const response = await axios.post(`${BASE_URL}/auth/login`, testUsers[userType]);
    
    if (response.data.token && response.data.user) {
      console.log(`✅ ${userType} login successful`);
      console.log(`   User: ${response.data.user.UserName}`);
      console.log(`   Role: ${response.data.user.Role}`);
      return response.data.token;
    }
  } catch (error) {
    console.log(`❌ ${userType} login failed:`, error.response?.data?.error || error.message);
    return null;
  }
}

async function testProtectedRoute(token, route, expectedStatus) {
  try {
    console.log(`\n🔒 Testing ${route} access...`);
    const response = await axios.get(`${BASE_URL}${route}`, {
      headers: { Authorization: `Bearer ${token}` }
    });
    
    if (response.status === expectedStatus) {
      console.log(`✅ ${route} access successful`);
      return true;
    }
  } catch (error) {
    if (error.response?.status === expectedStatus) {
      console.log(`✅ ${route} access properly denied (${expectedStatus})`);
      return true;
    } else {
      console.log(`❌ ${route} access failed:`, error.response?.data?.error || error.message);
      return false;
    }
  }
}

async function testRBAC() {
  console.log('🚀 Starting RBAC Tests...\n');
  
  // Test login for all user types
  const tokens = {};
  for (const userType of Object.keys(testUsers)) {
    tokens[userType] = await testLogin(userType);
  }
  
  // Test route access
  const routes = [
    { path: '/admin/users', roles: ['admin'] },
    { path: '/staff/orders', roles: ['staff'] },
    { path: '/cart', roles: ['customer'] },
    { path: '/reports', roles: ['admin', 'staff'] }
  ];
  
  for (const route of routes) {
    console.log(`\n📋 Testing route: ${route.path}`);
    
    for (const userType of Object.keys(testUsers)) {
      if (tokens[userType]) {
        const expectedStatus = route.roles.includes(userType) ? 200 : 403;
        await testProtectedRoute(tokens[userType], route.path, expectedStatus);
      }
    }
  }
  
  console.log('\n🎉 RBAC testing completed!');
}

// Run tests
testRBAC().catch(console.error);

