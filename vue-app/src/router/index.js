import { createRouter, createWebHistory } from 'vue-router'
import UserList from '../views/UserList.vue'
import UserForm from '../views/UserForm.vue'
import Login from '../views/Login.vue'

const routes = [
  { path: '/login', component: Login },
  { path: '/', redirect: '/users' },
  { path: '/users', component: UserList },
  { path: '/users/add', component: UserForm },
  { path: '/users/edit/:id', component: UserForm, props: true },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

// 路由守卫：未登录跳转登录页
router.beforeEach((to, from, next) => {
  const token = localStorage.getItem('token')
  if (to.path !== '/login' && !token) {
    next('/login')
  } else if (to.path === '/login' && token) {
    next('/users')
  } else {
    next()
  }
})

export default router
