topics = [
  {
    name: "Введение в Ruby",
    description: "Знакомство с языком и его особенностями",
    cards: [
      {
        question: "Что такое Ruby?",
        options: [
          "Язык разметки",
          "Объектно-ориентированный язык",
          "Система управления базами данных"
        ],
        correct_options: [1],
        explanation: "Ruby — динамический объектно-ориентированный язык программирования."
      },
      {
        question: "Какие методы используются для вывода данных?",
        options: ["puts", "gets", "print", "input"],
        correct_options: [0, 2],
        explanation: "Методы puts и print выводят данные на экран."
      },
      {
        question: "Как начинается однострочный комментарий?",
        options: ["//", "<!--", "#"],
        correct_options: [2],
        explanation: "Символ # начинает однострочный комментарий."
      }
    ]
  },
  {
    name: "Основы Ruby",
    description: "Переменные, методы, классы и объекты",
    cards: [
      {
        question: "Какое слово используется для объявления метода?",
        options: ["func", "def", "method"],
        correct_options: [1],
        explanation: "Методы в Ruby объявляются с помощью def."
      },
      {
        question: "Какие значения считаются ложными в Ruby?",
        options: ["nil", "false", "0", "Пустая строка"],
        correct_options: [0, 1],
        explanation: "Только nil и false считаются ложными."
      },
      {
        question: "Какой оператор проверяет равенство?",
        options: ["=", "==", "!="],
        correct_options: [1],
        explanation: "Оператор == сравнивает два значения."
      }
    ]
  },
  {
    name: "Работа с данными",
    description: "Массивы, хэши, файлы и базы данных",
    cards: [
      {
        question: "Как можно создать пустой массив?",
        options: ["[]", "Array.new", "{}", "nil"],
        correct_options: [0, 1],
        explanation: "Массив создаётся через [] или Array.new."
      },
      {
        question: "Какие методы добавляют элементы в массив?",
        options: ["push", "<<", "pop", "clear"],
        correct_options: [0, 1],
        explanation: "Методы push и << добавляют элементы в конец массива."
      },
      {
        question: "С какого индекса начинается массив?",
        options: ["0", "1", "-1"],
        correct_options: [0],
        explanation: "Индексация массивов начинается с нуля."
      }
    ]
  },
  {
    name: "Веб-разработка",
    description: "Rails, Sinatra и веб-приложения",
    cards: [
      {
        question: "Какие веб-фреймворки написаны на Ruby?",
        options: ["Ruby on Rails", "Django", "Sinatra", "Express"],
        correct_options: [0, 2],
        explanation: "Rails и Sinatra — веб-фреймворки для Ruby."
      },
      {
        question: "Какой компонент MVC отвечает за данные?",
        options: ["Model", "View", "Controller"],
        correct_options: [0],
        explanation: "Model отвечает за данные и бизнес-логику."
      },
      {
        question: "Какие HTTP-методы используются для обновления ресурса?",
        options: ["GET", "PUT", "PATCH", "DELETE"],
        correct_options: [1, 2],
        explanation: "PUT и PATCH используются для обновления ресурсов."
      }
    ]
  }
]

ApplicationRecord.transaction do
  topics.each do |topic_data|

    topic = Topic.find_or_create_by!(
      name: topic_data[:name]
    ) do |record|
      record.description = topic_data[:description]
    end

    topic_data[:cards].each do |card_data|

      topic.cards.find_or_create_by!(
        question: card_data[:question]
      ) do |card|
        card.options = card_data[:options]
        card.correct_options = card_data[:correct_options]
        card.explanation = card_data[:explanation]
      end

    end
  end
end

puts "Topics: #{Topic.count}"
puts "Cards: #{Card.count}"
puts "Database seeded successfully!"