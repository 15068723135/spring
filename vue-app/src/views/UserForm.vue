<template>
  <div>
    <div class="page-header">
      <span class="page-title">{{ isEdit ? '编辑用户' : '新增用户' }}</span>
    </div>

    <el-card style="max-width: 600px;">
      <el-form
        ref="formRef"
        :model="form"
        :rules="rules"
        label-width="80px"
      >
        <el-form-item label="用户名" prop="username">
          <el-input v-model="form.username" placeholder="请输入用户名" />
        </el-form-item>

        <el-form-item label="邮箱" prop="email">
          <el-input v-model="form.email" placeholder="请输入邮箱" />
        </el-form-item>

        <el-form-item label="角色" prop="role">
          <el-input v-model="form.role" placeholder="请输入角色" />
        </el-form-item>

        <el-form-item>
          <el-button type="primary" @click="handleSubmit" :loading="submitting">
            提交
          </el-button>
          <el-button @click="$router.push('/users')">取消</el-button>
        </el-form-item>
      </el-form>
    </el-card>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { getUserById, createUser, updateUser } from '../api/user'
import { ElMessage } from 'element-plus'

const router = useRouter()
const route = useRoute()
const formRef = ref(null)
const submitting = ref(false)

const isEdit = computed(() => !!route.params.id)

const form = reactive({
  id: null,
  username: '',
  email: '',
  role: '',
})

const rules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 2, max: 50, message: '长度在 2 到 50 个字符', trigger: 'blur' },
  ],
  email: [
    { required: true, message: '请输入邮箱', trigger: 'blur' },
    { type: 'email', message: '请输入有效的邮箱地址', trigger: 'blur' },
  ],
  role: [
    { required: true, message: '请输入角色', trigger: 'blur' },
    { min: 1, max: 50, message: '长度在 1 到 50 个字符', trigger: 'blur' },
  ],
}

async function handleGetUser() {
  try {
    const res = await getUserById(route.params.id)
    const user = res.data
    form.id = user.id
    form.username = user.username
    form.email = user.email
    form.role = user.role
  } catch (err) {
    ElMessage.error(err)
  }
}

async function handleSubmit() {
  try {
    await formRef.value.validate()
  } catch {
    return
  }

  submitting.value = true
  try {
    const data = {
      username: form.username,
      email: form.email,
      role: form.role,
    }
    if (isEdit.value) {
      await updateUser(form.id, data)
      ElMessage.success('更新成功')
    } else {
      await createUser(data)
      ElMessage.success('创建成功')
    }
    router.push('/users')
  } catch (err) {
    ElMessage.error(err)
  } finally {
    submitting.value = false
  }
}

onMounted(() => {
  if (isEdit.value) {
    handleGetUser()
  }
})
</script>
