export interface User {
  id: number
  email: string
  firstName: string
  lastName: string
  phone?: string
  location?: string
  bio?: string
  skills?: string[]
  experienceLevel?: 'junior' | 'mid' | 'senior' | 'lead' | 'principal'
  createdAt: string
  updatedAt: string
}

export interface AuthResponse {
  success: boolean
  data: {
    user: User
    token: string
  }
  message: string
}

export interface LoginRequest {
  email: string
  password: string
}

export interface RegisterRequest {
  email: string
  password: string
  firstName: string
  lastName: string
  phone?: string
  location?: string
}

export interface UpdateProfileRequest {
  firstName?: string
  lastName?: string
  phone?: string
  location?: string
  bio?: string
  skills?: string[]
  experienceLevel?: 'junior' | 'mid' | 'senior' | 'lead' | 'principal'
}

