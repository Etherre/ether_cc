// ethcc_v1_step3.ec - 第三步：添加词法分析器核心
// 使用整数常量替代字符字面量

// ============== Token 类型定义 ==============
int TOKEN_NUMBER = 0;
int TOKEN_IDENTIFIER = 1;
int TOKEN_PLUS = 2;
int TOKEN_MINUS = 3;
int TOKEN_MULTIPLY = 4;
int TOKEN_DIVIDE = 5;
int TOKEN_ASSIGN = 6;
int TOKEN_SEMICOLON = 7;
int TOKEN_LPAREN = 8;
int TOKEN_RPAREN = 9;
int TOKEN_EOF = 10;
int TOKEN_KEYWORD_INT = 11;
int TOKEN_KEYWORD_RETURN = 12;

// ============== 全局变量 ==============
int source[10000];  // 用整数数组存储源代码
int pos = 0;
int line = 1;

// 当前 token
int current_token_type = 0;
int current_token_value = 0;  // 简化：只存储单个整数值
int current_token_line = 0;

// ============== 工具函数 ==============

// 检查是否是数字字符 (0-9)
int is_digit(int c) {
    if (c >= 48 && c <= 57) {
        return 1;
    }
    return 0;
}

// 检查是否是字母字符 (a-z, A-Z, _)
int is_alpha(int c) {
    if (c >= 97 && c <= 122) {
        return 1;
    }
    if (c >= 65 && c <= 90) {
        return 1;
    }
    if (c == 95) {
        return 1;
    }
    return 0;
}

// ============== 词法分析器 ==============

int skip_whitespace() {
    int done = 0;
    while (done == 0) {
        int c = source[pos];

        // 检查是否到达文件末尾 (0 表示 EOF)
        if (c == 0) {
            done = 1;
        } else if (c == 32 || c == 9 || c == 10 || c == 13) {
            // 空格(32), tab(9), 换行(10), 回车(13)
            if (c == 10) {
                line = line + 1;
            }
            pos = pos + 1;
        } else {
            done = 1;
        }
    }
    return 0;
}

int next_token() {
    skip_whitespace();

    current_token_line = line;

    int c = source[pos];

    // 检查文件末尾
    if (c == 0) {
        current_token_type = TOKEN_EOF;
        current_token_value = 0;
        return 0;
    }

    // 数字
    if (is_digit(c)) {
        int value = 0;
        while (is_digit(source[pos])) {
            value = value * 10 + (source[pos] - 48);
            pos = pos + 1;
        }
        current_token_type = TOKEN_NUMBER;
        current_token_value = value;
        return 0;
    }

    // 标识符或关键字
    if (is_alpha(c)) {
        // 简化：只读取第一个字符作为标识符
        current_token_value = c;
        pos = pos + 1;

        // 检查是否是关键字 "int" (105='i', 110='n', 116='t')
        // 这里简化处理，实际需要完整字符串比较
        if (c == 105) {
            current_token_type = TOKEN_KEYWORD_INT;
        } else if (c == 114) {
            // 'r' 可能是 return
            current_token_type = TOKEN_KEYWORD_RETURN;
        } else {
            current_token_type = TOKEN_IDENTIFIER;
        }
        return 0;
    }

    // 运算符和标点
    if (c == 43) {  // '+'
        current_token_type = TOKEN_PLUS;
        current_token_value = c;
        pos = pos + 1;
        return 0;
    }

    if (c == 45) {  // '-'
        current_token_type = TOKEN_MINUS;
        current_token_value = c;
        pos = pos + 1;
        return 0;
    }

    if (c == 42) {  // '*'
        current_token_type = TOKEN_MULTIPLY;
        current_token_value = c;
        pos = pos + 1;
        return 0;
    }

    if (c == 47) {  // '/'
        current_token_type = TOKEN_DIVIDE;
        current_token_value = c;
        pos = pos + 1;
        return 0;
    }

    if (c == 61) {  // '='
        current_token_type = TOKEN_ASSIGN;
        current_token_value = c;
        pos = pos + 1;
        return 0;
    }

    if (c == 59) {  // ';'
        current_token_type = TOKEN_SEMICOLON;
        current_token_value = c;
        pos = pos + 1;
        return 0;
    }

    if (c == 40) {  // '('
        current_token_type = TOKEN_LPAREN;
        current_token_value = c;
        pos = pos + 1;
        return 0;
    }

    if (c == 41) {  // ')'
        current_token_type = TOKEN_RPAREN;
        current_token_value = c;
        pos = pos + 1;
        return 0;
    }

    // 未知字符，跳过
    pos = pos + 1;
    return next_token();
}

// ============== 主函数 ==============

int main() {
    // 测试：初始化一些测试数据
    // "123 + 456" 的 ASCII 码
    source[0] = 49;   // '1'
    source[1] = 50;   // '2'
    source[2] = 51;   // '3'
    source[3] = 32;   // ' '
    source[4] = 43;   // '+'
    source[5] = 32;   // ' '
    source[6] = 52;   // '4'
    source[7] = 53;   // '5'
    source[8] = 54;   // '6'
    source[9] = 0;    // EOF

    // 测试词法分析器
    next_token();

    int token1_type = current_token_type;
    int token1_value = current_token_value;

    next_token();

    int token2_type = current_token_type;
    int token2_value = current_token_value;

    next_token();

    int token3_type = current_token_type;
    int token3_value = current_token_value;

    // 返回测试结果
    // 期望：token1=NUMBER(123), token2=PLUS(+), token3=NUMBER(456)
    int result = token1_value + token3_value;
    return result;
}
