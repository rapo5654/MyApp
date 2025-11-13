const express = require('express');
const cors = require('cors');
const path = require('path');
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const prisma = new PrismaClient();
const app = express();

app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

const JWT_SECRET = 'your-secret-key';

// Middleware для проверки аутентификации
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'Токен доступа отсутствует' });
  }

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({ error: 'Неверный токен' });
    }
    req.user = user;
    next();
  });
};

// Middleware для проверки роли модератора
const requireModerator = (req, res, next) => {
  if (req.user.role !== 'MODERATOR') {
    return res.status(403).json({ error: 'Требуются права модератора' });
  }
  next();
};

// Авторизация
app.post('/api/auth/login', async (req, res) => {
  const { email, password } = req.body;

  try {
    const user = await prisma.user.findUnique({
      where: { email }
    });

    if (!user) {
      return res.status(400).json({ error: 'Пользователь не найден' });
    }

    const validPassword = await bcrypt.compare(password, user.password);
    if (!validPassword) {
      return res.status(400).json({ error: 'Неверный пароль' });
    }

    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: '24h' }
    );

    res.json({
      token,
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role
      }
    });
  } catch (error) {
    res.status(500).json({ error: 'Ошибка сервера' });
  }
});

// Получить каталог франшиз
app.get('/api/moderator/franchises', authenticateToken, requireModerator, async (req, res) => {
  try {
    const franchises = await prisma.franchise.findMany({
      include: {
        creator: {
          select: {
            id: true,
            name: true,
            email: true
          }
        },
        forms: true,
        _count: {
          select: {
            applications: true
          }
        }
      },
      orderBy: {
        createdAt: 'desc'
      }
    });

    res.json(franchises);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при получении франшиз' });
  }
});

// Создать франшизу
app.post('/api/moderator/franchises', authenticateToken, requireModerator, async (req, res) => {
  const { name, description, investment, format, conditions, images } = req.body;

  try {
    const franchise = await prisma.franchise.create({
      data: {
        name,
        description,
        investment: parseFloat(investment),
        format,
        conditions,
        images: images || [],
        creatorId: req.user.id
      },
      include: {
        creator: {
          select: {
            id: true,
            name: true,
            email: true
          }
        }
      }
    });

    res.status(201).json(franchise);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при создании франшизы' });
  }
});

// Обновить франшизу
app.put('/api/moderator/franchises/:id', authenticateToken, requireModerator, async (req, res) => {
  const { id } = req.params;
  const { name, description, investment, format, conditions, images } = req.body;

  try {
    const franchise = await prisma.franchise.update({
      where: { id: parseInt(id) },
      data: {
        name,
        description,
        investment: parseFloat(investment),
        format,
        conditions,
        images: images || []
      },
      include: {
        creator: {
          select: {
            id: true,
            name: true,
            email: true
          }
        }
      }
    });

    res.json(franchise);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при обновлении франшизы' });
  }
});

// Создать форму расчета
app.post('/api/moderator/franchises/:id/forms', authenticateToken, requireModerator, async (req, res) => {
  const { id } = req.params;
  const { name, fields } = req.body;

  try {
    const form = await prisma.franchiseForm.create({
      data: {
        name,
        franchiseId: parseInt(id),
        creatorId: req.user.id,
        fields: {
          create: fields.map(field => ({
            name: field.name,
            cell: field.cell
          }))
        }
      },
      include: {
        fields: true
      }
    });

    res.status(201).json(form);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при создании формы' });
  }
});

// Получить заявки на покупку
app.get('/api/moderator/applications', authenticateToken, requireModerator, async (req, res) => {
  try {
    const applications = await prisma.franchiseApplication.findMany({
      include: {
        user: {
          select: {
            id: true,
            name: true,
            email: true
          }
        },
        franchise: {
          select: {
            id: true,
            name: true
          }
        }
      },
      orderBy: {
        createdAt: 'desc'
      }
    });

    res.json(applications);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при получении заявок' });
  }
});

// Обновить статус заявки
app.put('/api/moderator/applications/:id', authenticateToken, requireModerator, async (req, res) => {
  const { id } = req.params;
  const { status, message } = req.body;

  try {
    const application = await prisma.franchiseApplication.update({
      where: { id: parseInt(id) },
      data: {
        status,
        message
      },
      include: {
        user: {
          select: {
            id: true,
            name: true,
            email: true
          }
        },
        franchise: {
          select: {
            id: true,
            name: true
          }
        }
      }
    });

    res.json(application);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при обновлении заявки' });
  }
});


// Корневой маршрут
app.get('/', (req, res) => {
  res.json({ 
    message: 'Сервер франшиз работает!',
    endpoints: {
      health: '/api/health',
      franchises: '/api/franchises',
      applications: '/api/applications'
    },
    timestamp: new Date().toISOString()
  });
});

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({ 
    status: 'OK', 
    server: 'running',
    database: 'connected', // или 'disconnected' если нужно
    timestamp: new Date().toISOString()
  });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Сервер запущен на порту ${PORT}`);
});

// Регистрация пользователя
app.post('/api/auth/register', async (req, res) => {
  const { email, password, name, username } = req.body;

  try {
    // Проверяем, существует ли пользователь
    const existingUser = await prisma.user.findFirst({
      where: {
        OR: [
          { email },
          { username }
        ]
      }
    });

    if (existingUser) {
      return res.status(400).json({ 
        error: 'Пользователь с таким email или логином уже существует' 
      });
    }

    // Хешируем пароль
    const hashedPassword = await bcrypt.hash(password, 10);

    // Создаем пользователя
    const user = await prisma.user.create({
      data: {
        email,
        password: hashedPassword,
        name,
        username,
        role: 'USER'
      }
    });

    // Генерируем токен
    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: '24h' }
    );

    res.status(201).json({
      token,
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        username: user.username,
        role: user.role
      }
    });
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при регистрации' });
  }
});

// Получение рекомендуемых франшиз
app.get('/api/user/franchises/recommended', async (req, res) => {
  try {
    const franchises = await prisma.franchise.findMany({
      where: { isActive: true },
      take: 3,
      include: {
        forms: {
          include: {
            fields: true
          }
        },
        _count: {
          select: {
            favorites: true
          }
        }
      },
      orderBy: {
        createdAt: 'desc'
      }
    });

    res.json(franchises);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при получении франшиз' });
  }
});

// Получение каталога франшиз с фильтрацией
app.get('/api/user/franchises', async (req, res) => {
  const { minInvestment, maxInvestment, format, search } = req.query;

  try {
    const where = { isActive: true };

    if (minInvestment || maxInvestment) {
      where.investment = {};
      if (minInvestment) where.investment.gte = parseFloat(minInvestment);
      if (maxInvestment) where.investment.lte = parseFloat(maxInvestment);
    }

    if (format) {
      where.format = { contains: format, mode: 'insensitive' };
    }

    if (search) {
      where.OR = [
        { name: { contains: search, mode: 'insensitive' } },
        { description: { contains: search, mode: 'insensitive' } }
      ];
    }

    const franchises = await prisma.franchise.findMany({
      where,
      include: {
        forms: {
          include: {
            fields: true
          }
        },
        _count: {
          select: {
            favorites: true
          }
        }
      },
      orderBy: {
        createdAt: 'desc'
      }
    });

    res.json(franchises);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при получении франшиз' });
  }
});

// Добавление в избранное
app.post('/api/user/favorites', authenticateToken, async (req, res) => {
  const { franchiseId } = req.body;

  try {
    const favorite = await prisma.userFranchiseFavorite.create({
      data: {
        userId: req.user.id,
        franchiseId: parseInt(franchiseId)
      },
      include: {
        franchise: {
          include: {
            forms: {
              include: {
                fields: true
              }
            },
            _count: {
              select: {
                favorites: true
              }
            }
          }
        }
      }
    });

    res.status(201).json(favorite);
  } catch (error) {
    if (error.code === 'P2002') {
      return res.status(400).json({ error: 'Франшиза уже в избранном' });
    }
    res.status(500).json({ error: 'Ошибка при добавлении в избранное' });
  }
});

// Удаление из избранного
app.delete('/api/user/favorites/:franchiseId', authenticateToken, async (req, res) => {
  const { franchiseId } = req.params;

  try {
    await prisma.userFranchiseFavorite.deleteMany({
      where: {
        userId: req.user.id,
        franchiseId: parseInt(franchiseId)
      }
    });

    res.status(204).send();
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при удалении из избранного' });
  }
});

// Получение избранного пользователя
app.get('/api/user/favorites', authenticateToken, async (req, res) => {
  try {
    const favorites = await prisma.userFranchiseFavorite.findMany({
      where: { userId: req.user.id },
      include: {
        franchise: {
          include: {
            forms: {
              include: {
                fields: true
              }
            },
            _count: {
              select: {
                favorites: true
              }
            }
          }
        }
      }
    });

    res.json(favorites);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при получении избранного' });
  }
});

// Сохранение расчета
app.post('/api/user/calculations', authenticateToken, async (req, res) => {
  const { formId, data, result } = req.body;

  try {
    const calculation = await prisma.calculationHistory.create({
      data: {
        userId: req.user.id,
        formId: parseInt(formId),
        data,
        result
      },
      include: {
        form: {
          include: {
            franchise: true
          }
        }
      }
    });

    res.status(201).json(calculation);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при сохранении расчета' });
  }
});

// Получение истории расчетов пользователя
app.get('/api/user/calculations', authenticateToken, async (req, res) => {
  try {
    const calculations = await prisma.calculationHistory.findMany({
      where: { userId: req.user.id },
      include: {
        form: {
          include: {
            franchise: true
          }
        }
      },
      orderBy: {
        createdAt: 'desc'
      }
    });

    res.json(calculations);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при получении истории расчетов' });
  }
});

// Удаление расчета
app.delete('/api/user/calculations/:id', authenticateToken, async (req, res) => {
  const { id } = req.params;

  try {
    await prisma.calculationHistory.delete({
      where: {
        id: parseInt(id),
        userId: req.user.id // Пользователь может удалять только свои расчеты
      }
    });

    res.status(204).send();
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при удалении расчета' });
  }
});

// Подача заявки на франшизу
app.post('/api/user/applications', authenticateToken, async (req, res) => {
  const { franchiseId } = req.body;

  try {
    // Проверяем, не подана ли уже заявка
    const existingApplication = await prisma.franchiseApplication.findFirst({
      where: {
        userId: req.user.id,
        franchiseId: parseInt(franchiseId)
      }
    });

    if (existingApplication) {
      return res.status(400).json({ error: 'Заявка на эту франшизу уже подана' });
    }

    const application = await prisma.franchiseApplication.create({
      data: {
        userId: req.user.id,
        franchiseId: parseInt(franchiseId)
      },
      include: {
        franchise: true
      }
    });

    res.status(201).json(application);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при подаче заявки' });
  }
});

// Получение заявок пользователя
app.get('/api/user/applications', authenticateToken, async (req, res) => {
  try {
    const applications = await prisma.franchiseApplication.findMany({
      where: { userId: req.user.id },
      include: {
        franchise: true
      },
      orderBy: {
        createdAt: 'desc'
      }
    });

    res.json(applications);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при получении заявок' });
  }

// Сохранение расчета
app.post('/api/user/calculations', authenticateToken, async (req, res) => {
  const { formId, data, result } = req.body;

  try {
    const calculation = await prisma.calculationHistory.create({
      data: {
        userId: req.user.id,
        formId: parseInt(formId),
        data,
        result
      },
      include: {
        form: {
          include: {
            franchise: true,
            fields: true
          }
        }
      }
    });

    res.status(201).json(calculation);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при сохранении расчета' });
  }
});

// Получение истории расчетов пользователя
app.get('/api/user/calculations', authenticateToken, async (req, res) => {
  try {
    const calculations = await prisma.calculationHistory.findMany({
      where: { userId: req.user.id },
      include: {
        form: {
          include: {
            franchise: true,
            fields: true
          }
        }
      },
      orderBy: {
        createdAt: 'desc'
      }
    });

    res.json(calculations);
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при получении истории расчетов' });
  }
});

// Удаление расчета
app.delete('/api/user/calculations/:id', authenticateToken, async (req, res) => {
  const { id } = req.params;

  try {
    await prisma.calculationHistory.delete({
      where: {
        id: parseInt(id),
        userId: req.user.id
      }
    });

    res.status(204).send();
  } catch (error) {
    res.status(500).json({ error: 'Ошибка при удалении расчета' });
  }
});

});