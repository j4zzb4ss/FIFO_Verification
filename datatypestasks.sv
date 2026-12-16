module testbench;

    timeunit 1ns;
    timeprecision 1ps;

    // ==================================================
    // ЗАДАНИЕ 1
    // ==================================================
    // Определить:
    // a) диапазон значений my_byte;
    // b) my_int в шестнадцатеричном виде;
    // c) my_bit в десятичном виде;
    // d) my_short_int1 в десятичном виде;
    // e) my_short_int2 в десятичном виде.

    task automatic exercise_1();

        byte my_byte;
        integer my_integer;
        int my_int;
        bit [15:0] my_bit;
        shortint my_short_int1;
        shortint my_short_int2;

        my_integer = 32'b000_1111_xxxx_zzzz;
        my_int = my_integer;
        my_bit = 16'h8000;
        my_short_int1 = my_bit;
        my_short_int2 = my_short_int1 - 1;

        $display("a) my_byte range: [-128; 127]");
        $display("b) my_int = %h", my_int);
        $display("c) my_bit = %0d", my_bit);
        $display("d) my_short_int1 = %0d", my_short_int1);
        $display("e) my_short_int2 = %0d", my_short_int2);

        // Ответы:
        // a) [-128; 127]
        // b) 32'h00000F00
        // c) 32768
        // d) -32768
        // e) 32767

        // byte - знаковый 8-битный тип.
        // При преобразовании integer в int X и Z
        // заменяются нулями.
        // При преобразовании bit[15:0] в shortint
        // изменяется интерпретация знакового бита.
        // При вычитании из -32768 единицы
        // происходит переполнение.

    endtask


    // ==================================================
    // ЗАДАНИЕ 2
    // ==================================================
    // Даны два массива и переменная.
    // Последовательно выполнить присваивания a-g
    // и определить результаты каждого из них.

    task automatic exercise_2();
        bit [7:0]  my_mem[3];
        logic [3:0] my_logicmem[4];
        logic [3:0] my_logic;
        int idx3 = 3;
        int idx4 = 4;

        my_mem = '{default:8'hA5};
        my_logicmem = '{0, 1, 2, 3};
        my_logic = 4'hF;

        // a)
        my_mem[2] = my_logicmem[idx4];
        $display("a) %h", my_mem[2]);
        // Ответ: 8'h00.
        // Чтение за границами logic-массива дает X.
        // При преобразовании в bit получаем 0.

        // b)
        my_logic = my_logicmem[idx4];
        $display("b) %b", my_logic);
        // Ответ: 4'bxxxx.

        // c)
        my_logicmem[3] = my_mem[idx3];
        $display("c) %h", my_logicmem[3]);
        // Ответ: 4'h0.
        // Чтение за границами bit-массива дает 0.

        // d)
        my_mem[idx3] = my_logic;
        $display("d) my_mem = %p", my_mem);
        // Запись игнорируется.
        // Допустимые индексы: 0, 1, 2.

        // e)
        my_logic = my_logicmem[1];
        $display("e) %h", my_logic);
        // Ответ: 4'h1.

        // f)
        my_logic = my_mem[1];
        $display("f) %h", my_logic);
        // Ответ: 4'h5.
        // Старшие четыре бита отбрасываются.

        // g)
        my_logic = my_logicmem[my_logicmem[idx4]];
        $display("g) %b", my_logic);
        // Ответ: 4'bxxxx.
        // Внутреннее обращение возвращает X.
        // Внешний индекс также неопределен.

    endtask


    // ==================================================
    // ЗАДАНИЕ 3
    // ==================================================
    // a) Объявить 2-state массив из четырех
    //    12-битных элементов.
    // b) Инициализировать его значениями:
    //    012, 345, 678, 9AB (hex).
    // c) Вывести биты [5:4] каждого элемента
    //    с помощью for и foreach.

    task automatic exercise_3();

        bit [11:0] my_array[4];
        my_array = '{
            12'h012,
            12'h345,
            12'h678,
            12'h9AB
        };
        for (int i = 0; i < 4; i++)
            $display("for: %b", my_array[i][5:4]);

        // Ответ для обоих циклов:
        // 01
        // 00
        // 11
        // 10

    endtask

    // ==================================================
    // ЗАДАНИЕ 4
    // ==================================================
    // Объявить двумерный unpacked array
    // размерностью 5 x 31.
    // Каждый элемент является 4-state.
    //
    // Определить допустимость присваиваний:
    // a) my_array1[4][30] = 1'b1;
    // b) my_array1[29][4] = 1'b1;
    // c) my_array1[4] = 32'b1;
    //
    // Изобразить итоговое состояние массива.

    task automatic exercise_4();

        logic my_array1[5][31];

        // a) Допустимо.
        my_array1[4][30] = 1'b1;

        // b) Недопустимый индекс.
        // my_array1[29][4] = 1'b1;

        // c) Несовместимые типы.
        // my_array1[4] = 32'b1;

        // my_array1[4] - неупакованный массив,
        // а 32'b1 - упакованное число.

        for (int i = 0; i < 5; i++) begin
            $write("[%0d]: ", i);

            for (int j = 0; j < 31; j++)
                $write("%b", my_array1[i][j]);

            $display("");
        end

        // Итог:
        // Столбцы: 0 ... 30
        //
        // 0: X X X ... X
        // 1: X X X ... X
        // 2: X X X ... X
        // 3: X X X ... X
        // 4: X X X ... 1
        //
        // Все элементы, кроме [4][30],
        // имеют неопределенное значение X.

    endtask


    // ==================================================
    // ЗАДАНИЕ 5
    // ==================================================
    // Объявить двумерный packed array
    // размерностью 5 x 31.
    // Каждый элемент является 2-state.
    //
    // Определить допустимость присваиваний:
    // a) my_array2[4][30] = 1'b1;
    // b) my_array2[29][4] = 1'b1;
    // c) my_array2[3] = 32'b1;
    //
    // Изобразить итоговое состояние массива.

    task automatic exercise_5();

        bit [4:0][30:0] my_array2;

        // a) Допустимо.
        my_array2[4][30] = 1'b1;

        // b) Недопустимый индекс.
        // my_array2[29][4] = 1'b1;

        // c) Допустимо.
        my_array2[3] = 32'b1;

        // my_array2[3] представляет собой
        // 31-битный packed vector.
        // Старший бит присваиваемого числа
        // отбрасывается.

        for (int i = 4; i >= 0; i--)
            $display("[%0d]: %b", i, my_array2[i]);

        // Итог:
        // Столбцы: 30 ... 0
        //
        // 4: 1 0 0 ... 0
        // 3: 0 0 0 ... 1
        // 2: 0 0 0 ... 0
        // 1: 0 0 0 ... 0
        // 0: 0 0 0 ... 0
        //
        // Все неинициализированные биты равны 0.
        // Общая разрядность массива: 155 бит.

    endtask


    // ==================================================
    // ЗАДАНИЕ 6
    // ==================================================
    // Определить результат выполнения
    // приведенного кода с очередью строк.

    task automatic exercise_6();

        string street[$];

        street = {"Tejon", "Bijou", "Boulder"};

        $display("Street[0] = %s", street[0]);

        street.insert(2, "Platte");
        $display("Street[2] = %s", street[2]);

        street.push_front("St. Vrain");
        $display("Street[2] = %s", street[2]);

        $display("pop_back = %s", street.pop_back());
        $display("street.size = %0d", street.size());

        // Ответ:
        // Street[0] = Tejon
        // Street[2] = Platte
        // Street[2] = Bijou
        // pop_back = Boulder
        // street.size = 4

        // insert - вставка по индексу.
        // push_front - добавление в начало.
        // pop_back - удаление последнего элемента с возвратом его значения.
        // size - количество элементов очереди.

    endtask


    // ==================================================
    // ЗАДАНИЕ 7
    // ==================================================
    // a) Создать ассоциативный массив для памяти
    //    процессора с размером слова 24 бита
    //    и адресным пространством 2^20 слов.
    //
    // PC после сброса равен 0.
    // Основная программа начинается с 0x400.
    // ISR находится по максимальному адресу.
    //
    // b) Записать инструкции:
    //    A50400 - переход к основной программе;
    //    123456 - инструкция по адресу 0x400;
    //    789ABC - инструкция по адресу 0x401;
    //    0F1E2D - возврат из прерывания.
    //
    // c) Вывести элементы и их количество.

    task automatic exercise_7();

        typedef bit [19:0] addr_t;

        bit [23:0] mem[addr_t];

        mem[20'h00000] = 24'hA50400;
        mem[20'h00400] = 24'h123456;
        mem[20'h00401] = 24'h789ABC;
        mem[20'hFFFFF] = 24'h0F1E2D;

        foreach (mem[i])
            $display("%05h: %06h", i, mem[i]);

        $display("Elements = %0d", mem.num());

        // Ответ:
        // 00000: a50400
        // 00400: 123456
        // 00401: 789abc
        // fffff: 0f1e2d
        // Elements = 4

        // Максимальный адрес:
        // 2^20 - 1 = 1048575 = 0xFFFFF.
        //
        // Ассоциативный массив хранит только
        // элементы, которые были созданы.

    endtask


    // ==================================================
    // ЗАДАНИЕ 8
    // ==================================================
    // a) Создать очередь из трех байтов:
    //    2, -1, 127.
    // b) Вывести сумму элементов.
    // c) Вывести минимум и максимум.
    // d) Отсортировать очередь и вывести ее.
    // e) Вывести индексы отрицательных элементов.
    // f) Вывести положительные элементы.
    // g) Отсортировать в обратном порядке.

    task automatic exercise_8();

        byte q[$] = {2, -1, 127};
        byte result[$];
        int indices[$];

        // b) Сумма элементов
        $display("Sum = %0d",
                 q.sum() with (int'(item)));

        // c) Минимум и максимум
        result = q.min();
        $display("Min = %0d", result[0]);

        result = q.max();
        $display("Max = %0d", result[0]);

        // d) Сортировка
        q.sort();
        $display("Sorted = %p", q);

        // e) Индексы отрицательных элементов
        indices = q.find_index() with (item < 0);
        $display("Negative indices = %p", indices);

        // f) Положительные элементы
        result = q.find() with (item > 0);
        $display("Positive elements = %p", result);

        // g) Обратная сортировка
        q.rsort();
        $display("Reverse sorted = %p", q);

        // Ответ:
        // Sum = 128
        // Min = -1
        // Max = 127
        // Sorted = {-1, 2, 127}
        // Negative indices = {0}
        // Positive elements = {2, 127}
        // Reverse sorted = {127, 2, -1}

        // Стоит отметить:
        // q.sum() без приведения к int
        // возвращает результат типа byte.
        //
        // 2 - 1 + 127 = 128
        //
        // Однако 128 выходит за пределы byte.
        // В результате переполнения получим -128.
        //
        // Поэтому используется:
        // q.sum() with (int'(item))

    endtask


    // ==================================================
    // ЗАДАНИЕ 9
    // ==================================================
    // Определить 7-битный тип.
    // Создать структуру пакета:
    //
    // [27:21] header
    // [20:14] cmd
    // [13:7]  data
    // [6:0]   crc
    //
    // Присвоить header значение 7'h5A.

    task automatic exercise_9();

        typedef bit [6:0] field_t;

        typedef struct packed {
            field_t header;
            field_t cmd;
            field_t data;
            field_t crc;
        } packet_t;

        packet_t packet;

        packet.header = 7'h5A;

        $display("Header = %h", packet.header);
        $display("Packet = %h", packet);
        $display("Width = %0d", $bits(packet));

        // Ответ:
        // Header = 5a
        // Packet = b400000
        // Width = 28
        //-----------------------------------------
        // packed struct позволяет рассматривать
        // структуру как единый 28-битный вектор.

    endtask


    // ==================================================
    // ЗАДАНИЕ 10
    // ==================================================
    // a) Создать пользовательский 4-битный тип nibble.
    // b) Создать real r = 4.33.
    // c) Создать shortint i_pack.
    // d) Создать unpacked массив k из четырех nibble:
    //    0, F, E, D.
    // e) Вывести массив k.
    // f) Упаковать k справа налево побитно.
    // g) Упаковать k справа налево по 4 бита.
    // h) Преобразовать r к nibble и записать в k[0].

    task automatic exercise_10();

        typedef bit [3:0] nibble;

        real r = 4.33;
        shortint i_pack;

        nibble k[4] = '{
            4'h0,
            4'hF,
            4'hE,
            4'hD
        };

        // e) Вывод исходного массива
        $display("k = %p", k);

        // f) Побитная упаковка справа налево
        i_pack = {<<{k}};
        $display("Bit streaming = %h", i_pack);

        // Исходный порядок битов:
        // 0000 1111 1110 1101
        //
        // После обращения порядка:
        // 1011 0111 1111 0000
        //
        // Ответ: 16'hB7F0.

        // g) Упаковка группами по четыре бита
        i_pack = {<<4{k}};
        $display("Nibble streaming = %h", i_pack);

        // Исходный порядок:
        // 0 F E D
        //
        // Обратный порядок:
        // D E F 0
        //
        // Ответ: 16'hDEF0.

        // h) Статическое преобразование типа
        k[0] = nibble'(r);
        $display("Converted k = %p", k);

        // Ответ: {4, F, E, D}.
        // При преобразовании real в целочисленный
        // тип выполняется округление.

    endtask


    // ==================================================
    // ЗАДАНИЕ 11
    // ==================================================
    // АЛУ имеет следующие коды операций:
    //
    // 00 - Add: A + B
    // 01 - Sub: A - B
    // 10 - Bitwise invert: ~A
    // 11 - Reduction OR: |B
    //
    // a) Создать перечисляемый тип opcode_e.
    // b) Создать переменную opcode.
    // c) Перебрать все значения с интервалом 10 нс.
    // d) Инстанцировать АЛУ с 2-битным входом opcode.

    typedef enum bit [1:0] {
        ADD = 2'b00,
        SUB = 2'b01,
        INV = 2'b10,
        OR  = 2'b11
    } opcode_e;

    opcode_e opcode;

    alu dut (
        .opcode(opcode)
    );

    task automatic exercise_11();

        time start_time;

        start_time = $time;
        opcode = opcode.first();

        repeat (opcode.num()) begin

            $display("Time = %0d ns, opcode = %s (%b)",
                     $time - start_time,
                     opcode.name(),
                     opcode);

            #10ns;

            opcode = opcode.next();

        end

        // Ответ:
        // Time = 0 ns,  opcode = ADD (00)
        // Time = 10 ns, opcode = SUB (01)
        // Time = 20 ns, opcode = INV (10)
        // Time = 30 ns, opcode = OR  (11)
        //
        // first() - первый элемент enum.
        // next()  - следующий элемент enum.
        // num()   - число элементов enum.
        // name()  - имя текущего элемента enum.

    endtask


    // ==================================================
    // ЗАПУСК ЗАДАНИЙ
    // ==================================================

    initial begin

        $display("\n===== Exercise 1 =====");
        exercise_1();

        $display("\n===== Exercise 2 =====");
        exercise_2();

        $display("\n===== Exercise 3 =====");
        exercise_3();

        $display("\n===== Exercise 4 =====");
        exercise_4();

        $display("\n===== Exercise 5 =====");
        exercise_5();

        $display("\n===== Exercise 6 =====");
        exercise_6();

        $display("\n===== Exercise 7 =====");
        exercise_7();

        $display("\n===== Exercise 8 =====");
        exercise_8();

        $display("\n===== Exercise 9 =====");
        exercise_9();

        $display("\n===== Exercise 10 =====");
        exercise_10();

        $display("\n===== Exercise 11 =====");
        exercise_11();

        $finish;

    end

endmodule


// Заглушка АЛУ для задания 11.
// Необходима для самостоятельной компиляции файла.

module alu (
    input logic [1:0] opcode
);

endmodule
