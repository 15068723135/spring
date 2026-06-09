import axios from 'axios'

const api = axios.create({
  baseURL: '/api',
  timeout: 10000,
})

// 请求拦截：自动带上 token
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token')
  if (token) {
    config.headers['X-User-Id'] = localStorage.getItem('userId') || ''
  }
  return config
})

// 响应拦截：处理 401 未登录
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      localStorage.removeItem('token')
      localStorage.removeItem('userId')
      window.location.href = '/login'
      return Promise.reject('请先登录')
    }
    const msg = error.response?.data?.message || error.message || '请求失败'
    return Promise.reject(msg)
  }
)

// ============ 认证相关 ============
export function login(data) {
  return api.post('/auth/login', data)
}

export function getCaptcha() {
  return api.get('/auth/captcha')
}

// ============ 用户管理 ============
export function getUserList() {
  return api.get('/users')
}

export function getUserById(id) {
  return api.get(`/users/${id}`)
}

export function createUser(data) {
  return api.post('/users', data)
}

export function updateUser(id, data) {
  return api.put(`/users/${id}`, data)
}

export function deleteUser(id) {
  return api.delete(`/users/${id}`)
}
