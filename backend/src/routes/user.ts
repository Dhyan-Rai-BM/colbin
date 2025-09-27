import express from 'express';
import { query } from '../config/database';
import { authenticateToken, AuthRequest } from '../middleware/auth';
import { updateProfileSchema, validate } from '../utils/validation';

const router = express.Router();

// Get user profile
router.get('/profile', authenticateToken, async (req: AuthRequest, res, next): Promise<void> => {
  try {
    const result = await query(
      `SELECT id, email, first_name, last_name, phone, location, bio, skills, experience_level, created_at, updated_at
       FROM users WHERE id = $1`,
      [req.user!.id]
    );

    if (result.rows.length === 0) {
      res.status(404).json({
        success: false,
        error: { message: 'User not found' },
      });
      return;
    }

    const user = result.rows[0];

    res.json({
      success: true,
      data: {
        id: user.id,
        email: user.email,
        firstName: user.first_name,
        lastName: user.last_name,
        phone: user.phone,
        location: user.location,
        bio: user.bio,
        skills: user.skills || [],
        experienceLevel: user.experience_level,
        createdAt: user.created_at,
        updatedAt: user.updated_at,
      },
    });
  } catch (error) {
    next(error);
  }
});

// Update user profile
router.put('/profile', authenticateToken, validate(updateProfileSchema), async (req: AuthRequest, res, next): Promise<void> => {
  try {
    const { firstName, lastName, phone, location, bio, skills, experienceLevel } = req.body;

    // Build dynamic update query
    const updateFields = [];
    const values = [];
    let paramCount = 1;

    if (firstName !== undefined) {
      updateFields.push(`first_name = $${paramCount++}`);
      values.push(firstName);
    }
    if (lastName !== undefined) {
      updateFields.push(`last_name = $${paramCount++}`);
      values.push(lastName);
    }
    if (phone !== undefined) {
      updateFields.push(`phone = $${paramCount++}`);
      values.push(phone || null);
    }
    if (location !== undefined) {
      updateFields.push(`location = $${paramCount++}`);
      values.push(location || null);
    }
    if (bio !== undefined) {
      updateFields.push(`bio = $${paramCount++}`);
      values.push(bio || null);
    }
    if (skills !== undefined) {
      updateFields.push(`skills = $${paramCount++}`);
      values.push(skills || null);
    }
    if (experienceLevel !== undefined) {
      updateFields.push(`experience_level = $${paramCount++}`);
      values.push(experienceLevel);
    }

    if (updateFields.length === 0) {
      res.status(400).json({
        success: false,
        error: { message: 'No fields to update' },
      });
      return;
    }

    // Add user ID as the last parameter
    values.push(req.user!.id);

    const queryText = `
      UPDATE users 
      SET ${updateFields.join(', ')}, updated_at = CURRENT_TIMESTAMP
      WHERE id = $${paramCount}
      RETURNING id, email, first_name, last_name, phone, location, bio, skills, experience_level, created_at, updated_at
    `;

    const result = await query(queryText, values);
    const user = result.rows[0];

    res.json({
      success: true,
      data: {
        id: user.id,
        email: user.email,
        firstName: user.first_name,
        lastName: user.last_name,
        phone: user.phone,
        location: user.location,
        bio: user.bio,
        skills: user.skills || [],
        experienceLevel: user.experience_level,
        createdAt: user.created_at,
        updatedAt: user.updated_at,
      },
      message: 'Profile updated successfully',
    });
  } catch (error) {
    next(error);
  }
});

export default router;

