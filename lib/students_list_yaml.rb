require 'yaml'
require 'logger'
require_relative 'student'
require_relative 'student_short'
require_relative 'data_list'
require_relative 'data_list_student_short'
require_relative 'lib/version'

# Класс для работы со списком студентов в YAML-файле
# Реализует все методы для CRUD операций со студентами
class StudentsListYAML
  # Конструктор класса
  # @param filename [String] путь к YAML-файлу для хранения данных
  def initialize(filename)
    @filename = filename
    @students = [] # массив объектов Student для хранения в памяти
    
    @logger = Logger.new('src/logs/students_yaml.log') # инициализация логгера
    
    # Настройка формата логов
    @logger.formatter = proc do |severity, datetime, progname, msg|
        "#{datetime.strftime('%Y-%m-%d %H:%M:%S')} [#{severity}] #{msg}\n"
    end
    
    @logger.info("Инициализация StudentsListYAML с файлом: #{filename}")
    
    # Автоматическая загрузка данных при создании объекта
    read_all
    end

  # a. Чтение всех значений из файла
  # Загружает данные из YAML-файла в память
  def read_all
    @logger.info("Начало чтения данных из файла #{@filename}")
    
    begin
      if File.exist?(@filename)
        # Чтение и парсинг YAML-файла
        yaml_data = YAML.load_file(@filename) || []
        @logger.debug("Прочитано #{yaml_data.size} записей из YAML")
        
        # Преобразование хешей в объекты Student
        @students = yaml_data.map do |student_data|
          # Преобразуем символьные ключи в строковые для надежности
          data = student_data.transform_keys(&:to_s)
          Student.new(
            id: data['id'],
            last_name: data['last_name'],
            first_name: data['first_name'],
            patronymic: data['patronymic'],
            phone: data['phone'],
            telegram: data['telegram'],
            email: data['email'],
            git: data['git']
          )
        end
        @logger.info("Успешно загружено #{@students.size} студентов")
      else
        @logger.warn("Файл #{@filename} не существует. Будет создан новый.")
        @students = []
        File.create(@filename)
      end
    rescue StandardError => e
      @logger.error("Ошибка при чтении файла #{@filename}: #{e.message}")
      @students = []
    end
    
    @students
  end

  # b. Запись всех значений в файл
  # Сохраняет текущее состояние данных в YAML-файл
  def write_all
    @logger.info("Начало записи #{@students.size} студентов в файл #{@filename}")
    
    begin
      # Преобразование объектов Student в хеши для YAML
      students_data = @students.map do |student|
        {
          'id' => student.id,
          'last_name' => student.last_name,
          'first_name' => student.first_name,
          'patronymic' => student.patronymic,
          'phone' => student.instance_variable_get(:@phone),
          'telegram' => student.instance_variable_get(:@telegram),
          'email' => student.instance_variable_get(:@email),
          'git' => student.git
        }
      end
      
      # Запись в YAML-файл
      File.open(@filename, 'w') do |file|
        file.write(students_data.to_yaml)
      end
      
      @logger.info("Успешно записано #{@students.size} студентов в файл")
    rescue StandardError => e
      @logger.error("Ошибка при записи в файл #{@filename}: #{e.message}")
      raise
    end
  end

  # c. Получить объект класса Student по ID
  # @param id [Integer] идентификатор студента
  # @return [Student, nil] найденный студент или nil если не найден
  def get_student_by_id(id)
    @logger.debug("Поиск студента с ID: #{id}")
    
    student = @students.find { |s| s.id == id }
    
    if student
      @logger.debug("Найден студент: #{student.last_name_initials}")
    else
      @logger.debug("Студент с ID #{id} не найден")
    end
    
    student
  end

  # d. Получить список k по счету n объектов класса Student_short
  # @param k [Integer] начальный индекс (смещение)
  # @param n [Integer] количество элементов для возврата
  # @param data_list [DataList, nil] существующий объект DataList для обновления
  # @return [DataList] список студентов в формате DataList
  def get_k_n_student_short_list(k, n, data_list = nil)
    @logger.info("Получение списка студентов: с #{k} по #{k + n - 1}")
    
    # Вычисляем диапазон элементов
    start_index = k
    end_index = [k + n - 1, @students.size - 1].min
    
    # Получаем подмассив студентов
    students_slice = @students[start_index..end_index] || []
    
    # Преобразуем в StudentShort
    student_shorts = students_slice.map { |student| StudentShort.from_student(student) }
    
    # Создаем или обновляем DataList
    result_list = data_list || DataListStudentShort.new
    result_list.elements = student_shorts
    
    @logger.debug("Возвращено #{student_shorts.size} студентов в формате StudentShort")
    
    result_list
  end

  # e. Сортировать элементы по набору ФамилияИнициалы
  def sort_by_last_name_initials
    @logger.info("Сортировка студентов по ФамилияИнициалы")
    
    sorted_students = @students.sort
    @students = sorted_students
    
    @logger.debug("Отсортировано #{@students.size} студентов")
    
    # Автоматическое сохранение после сортировки
    write_all
    
    @students
  end

  # f. Добавить объект класса Student в список (при добавлении сформировать новый ID)
  # @param student [Student] студент для добавления (без ID)
  def add_student(student)
    @logger.info("Добавление нового студента: #{student.last_name} #{student.first_name}")
    
    # Генерация нового ID
    new_id = @students.empty? ? 1 : (@students.map(&:id).max + 1)
    
    # Создаем нового студента с новым ID
    new_student = Student.new(
      id: new_id,
      last_name: student.last_name,
      first_name: student.first_name,
      patronymic: student.patronymic,
      phone: student.instance_variable_get(:@phone),
      telegram: student.instance_variable_get(:@telegram),
      email: student.instance_variable_get(:@email),
      git: student.git
    )
    
    # Добавляем в список
    @students << new_student
    
    @logger.debug("Студенту присвоен ID: #{new_id}")
    
    # Автоматическое сохранение
    write_all
    
    new_student
  end

  # g. Заменить элемент списка по ID
  # @param id [Integer] ID студента для замены
  # @param new_student [Student] новые данные студента
  def replace_student(id, new_student)
    @logger.info("Замена студента с ID: #{id}")
    
    index = @students.find_index { |s| s.id == id }
    
    if index
      @logger.debug("Найден студент для замены: #{@students[index].last_name_initials}")
      
      # Создаем обновленного студента с сохранением ID
      updated_student = Student.new(
        id: id,
        last_name: new_student.last_name,
        first_name: new_student.first_name,
        patronymic: new_student.patronymic,
        phone: new_student.instance_variable_get(:@phone),
        telegram: new_student.instance_variable_get(:@telegram),
        email: new_student.instance_variable_get(:@email),
        git: new_student.git
      )
      
      # Заменяем элемент
      @students[index] = updated_student
      
      @logger.debug("Студент успешно заменен")
      
      # Автоматическое сохранение
      write_all
      
      true
    else
      @logger.warn("Студент с ID #{id} не найден для замены")
      false
    end
  end

  # h. Удалить элемент списка по ID
  # @param id [Integer] ID студента для удаления
  def delete_student(id)
    @logger.info("Удаление студента с ID: #{id}")
    
    student = get_student_by_id(id)
    
    if student
      @logger.debug("Удаление студента: #{student.last_name_initials}")
      
      @students.delete_if { |s| s.id == id }
      
      @logger.debug("Студент успешно удален")
      
      # Автоматическое сохранение
      write_all
      
      true
    else
      @logger.warn("Студент с ID #{id} не найден для удаления")
      false
    end
  end

  # i. Получить количество элементов
  # @return [Integer] количество студентов в списке
  def get_student_short_count
    count = @students.size
    @logger.debug("Текущее количество студентов: #{count}")
    count
  end

  # Дополнительный метод для получения всех студентов (удобно для тестирования)
  # @return [Array<Student>] массив всех студентов
  def all_students
    @students
  end
end