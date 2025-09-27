import { createContext, useContext, useEffect, useState } from 'react'
import { useQuery } from 'react-query'
import api from '../lib/api'
import { User } from '../types/auth'

interface AuthContextType {
  user: User | null
  token: string | null
  login: (token: string, user: User) => void
  logout: () => void
  isLoading: boolean
}

const AuthContext = createContext<AuthContextType | undefined>(undefined)

export const useAuth = () => {
  const context = useContext(AuthContext)
  if (context === undefined) {
    throw new Error('useAuth must be used within an AuthProvider')
  }
  return context
}

export const useAuthProvider = (): AuthContextType => {
  const [user, setUser] = useState<User | null>(null)
  const [token, setToken] = useState<string | null>(null)
  const [isLoading, setIsLoading] = useState(true)

  // Initialize auth state from localStorage
  useEffect(() => {
    const storedToken = localStorage.getItem('token')
    const storedUser = localStorage.getItem('user')

    if (storedToken && storedUser) {
      setToken(storedToken)
      setUser(JSON.parse(storedUser))
    }
    setIsLoading(false)
  }, [])

  // Fetch user profile when token exists
  const { isLoading: profileLoading } = useQuery(
    ['profile'],
    async () => {
      const response = await api.get('/user/profile')
      return response.data.data
    },
    {
      enabled: !!token,
      retry: false,
      onSuccess: (data) => {
        setUser(data)
        localStorage.setItem('user', JSON.stringify(data))
      },
      onError: () => {
        logout()
      },
    }
  )

  const login = (newToken: string, newUser: User) => {
    setToken(newToken)
    setUser(newUser)
    localStorage.setItem('token', newToken)
    localStorage.setItem('user', JSON.stringify(newUser))
  }

  const logout = () => {
    setToken(null)
    setUser(null)
    localStorage.removeItem('token')
    localStorage.removeItem('user')
  }

  return {
    user,
    token,
    login,
    logout,
    isLoading: isLoading || profileLoading,
  }
}

export { AuthContext }

