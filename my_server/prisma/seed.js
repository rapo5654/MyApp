const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

async function main() {
  // Создаем модератора
  const moderatorPassword = await bcrypt.hash('moderator123', 10);
  const moderator = await prisma.user.upsert({
    where: { email: 'moderator@example.com' },
    update: {},
    create: {
      email: 'moderator@example.com',
      password: moderatorPassword,
      name: 'Модератор',
      role: 'MODERATOR'
    }
  });

  // Создаем обычного пользователя
  const userPassword = await bcrypt.hash('user123', 10);
  const user = await prisma.user.upsert({
    where: { email: 'user@example.com' },
    update: {},
    create: {
      email: 'user@example.com',
      password: userPassword,
      name: 'Обычный Пользователь',
      role: 'USER'
    }
  });

  // Создаем тестовые франшизы
  const franchise1 = await prisma.franchise.create({
    data: {
      name: 'Кофейня "Coffee Time"',
      description: 'Сеть кофеен с авторскими рецептами',
      investment: 1500000,
      format: 'Кафе',
      conditions: 'Помещение от 50м², опыт в ресторанном бизнесе',
      images: ['https://example.com/coffee1.jpg', 'https://example.com/coffee2.jpg'],
      creatorId: moderator.id
    }
  });

  const franchise2 = await prisma.franchise.create({
    data: {
      name: 'Фитнес-центр "SportLife"',
      description: 'Сеть современных фитнес-центров',
      investment: 3000000,
      format: 'Фитнес-центр',
      conditions: 'Помещение от 200м², лицензия на образовательную деятельность',
      images: ['https://example.com/fitness1.jpg'],
      creatorId: moderator.id
    }
  });

  // Создаем форму расчета для первой франшизы
  const form1 = await prisma.franchiseForm.create({
    data: {
      name: 'Основная форма расчета',
      franchiseId: franchise1.id,
      creatorId: moderator.id,
      fields: {
        create: [
          { name: 'Сумма инвестиций', cell: 'B2' },
          { name: 'Ежемесячная аренда', cell: 'B3' },
          { name: 'Заработная плата сотрудников', cell: 'B4' },
          { name: 'Стоимость сырья', cell: 'B5' }
        ]
      }
    }
  });

  // Создаем тестовые заявки
  await prisma.franchiseApplication.create({
    data: {
      userId: user.id,
      franchiseId: franchise1.id,
      status: 'PENDING'
    }
  });

  await prisma.franchiseApplication.create({
    data: {
      userId: user.id,
      franchiseId: franchise2.id,
      status: 'APPROVED',
      message: 'Заявка одобрена. Свяжитесь с менеджером для дальнейших действий.'
    }
  });

  console.log('База данных заполнена тестовыми данными');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });