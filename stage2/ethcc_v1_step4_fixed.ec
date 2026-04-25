// ethcc_v1_step4_fixed.ec - 第四步：完整的词法分析器（修复版）
// 避免使用数组参数，改用全局变量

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
int TOKEN_LBRACE = 10;
int TOKEN_RBRACE = 11;
int TOKEN_COMMA = 12;
int TOKEN_LT = 13;
int TOKEN_GT = 14;
int TOKEN_LE = 15;
int TOKEN_GE = 16;
int TOKEN_EQ = 17;
int TOKEN_NE = 18;
int TOKEN_EOF = 19;
int TOKEN_KEYWORD_INT = 20;
int TOKEN_KEYWORD_RETURN = 21;
int TOKEN_KEYWORD_IF = 22;
int TOKEN_KEYWORD_ELSE = 23;
int TOKEN_KEYWORD_WHILE = 24;
int TOKEN_KEYWORD_FOR = 25;

// ============== 全局变量 ==============
int source[10000];
int pos = 0;
int line = 1;

// 当前 token
int current_token_type = 0;
int current_token_value[256];
int current_token_line = 0;

// 临时字符串缓冲区
int temp_buffer[256];

// 用于字符串比较的全局变量
int compare_target[256];
int compare_result = 0;

// ============== 工具函数 ==============

// 设置要比较的目标字符串
int set_compare_target_0(int v0) {
    compare_target[0] = v0;
    compare_target[1] = 0;
    return 0;
}

int set_compare_target_2(int v0, int v1) {
    compare_target[0] = v0;
    compare_target[1] = v1;
    compare_target[2] = 0;
    return 0;
}

int set_compare_target_3(int v0, int v1, int v2) {
    compare_target[0] = v0;
    compare_target[1] = v1;
    compare_target[2] = v2;
    compare_target[3] = 0;
    return 0;
}

int set_compare_target_4(int v0, int v1, int v2, int v3) {
    compare_target[0] = v0;
    compare_target[1] = v1;
    compare_target[2] = v2;
    compare_target[3] = v3;
    compare_target[4] = 0;
    return 0;
}

int set_compare_target_6(int v0, int v1, int v2, int v3, int v4, int v5) {
    compare_target[0] = v0;
    compare_target[1] = v1;
    compare_target[2] = v2;
    compare_target[3] = v3;
    compare_target[4] = v4;
    compare_target[5] = v5;
    compare_target[6] = 0;
    return 0;
}

// 执行字符串比较（无参数，使用全局变量）
int do_string_equals() {
    int i = 0;
    while (compare_target[i] != 0) {
        if (current_token_value[i] != compare_target[i]) {
            return 0;
        }
        i = i + 1;
    }
    if (current_token_value[i] != 0) {
        return 0;
    }
    return 1;
}

int is_digit(int c) {
    if (c >= 48 && c <= 57) {
        return 1;
    }
    return 0;
}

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

int is_alnum(int c) {
    if (is_alpha(c)) {
        return 1;
    }
    if (is_digit(c)) {
        return 1;
    }
    return 0;
}

// ============== 词法分析器 ==============

// 辅助函数：解析数字
int parse_number() {
    int i = 0;
    while (is_digit(source[pos])) {
        current_token_value[i] = source[pos];
        i = i + 1;
        pos = pos + 1;
    }
    current_token_value[i] = 0;
    current_token_type = TOKEN_NUMBER;
    return 0;
}

// 辅助函数：解析标识符和关键字
int parse_identifier() {
    int i = 0;
    while (is_alnum(source[pos])) {
        current_token_value[i] = source[pos];
        i = i + 1;
        pos = pos + 1;
    }
    current_token_value[i] = 0;

    // 检查关键字 "int"
    set_compare_target_3(105, 110, 116);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_INT;
        return 0;
    }

    // 检查关键字 "return"
    set_compare_target_6(114, 101, 116, 117, 114, 110);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_RETURN;
        return 0;
    }

    // 检查关键字 "if"
    set_compare_target_2(105, 102);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_IF;
        return 0;
    }

    // 检查关键字 "else"
    set_compare_target_4(101, 108, 115, 101);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_ELSE;
        return 0;
    }

    // 检查关键字 "while"
    set_compare_target_6(119, 104, 105, 108, 101, 0);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_WHILE;
        return 0;
    }

    // 检查关键字 "for"
    set_compare_target_3(102, 111, 114);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_FOR;
        return 0;
    }

    current_token_type = TOKEN_IDENTIFIER;
    return 0;
}

int skip_whitespace() {
    int done = 0;
    while (done == 0) {
        int c = source[pos];

        if (c == 0) {
            done = 1;
        } else if (c == 32 || c == 9 || c == 10 || c == 13) {
            if (c == 10) {
                line = line + 1;
            }
            pos = pos + 1;
        } else if (c == 47) {
            if (source[pos + 1] == 47) {
                pos = pos + 2;
                while (source[pos] != 0 && source[pos] != 10) {
                    pos = pos + 1;
                }
            } else if (source[pos + 1] == 42) {
                pos = pos + 2;
                int comment_done = 0;
                while (source[pos] != 0 && comment_done == 0) {
                    if (source[pos] == 42 && source[pos + 1] == 47) {
                        pos = pos + 2;
                        comment_done = 1;
                    } else {
                        if (source[pos] == 10) {
                            line = line + 1;
                        }
                        pos = pos + 1;
                    }
                }
            } else {
                done = 1;
            }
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

    if (c == 0) {
        current_token_type = TOKEN_EOF;
        current_token_value[0] = 0;
        return 0;
    }

    if (is_digit(c)) {
        return parse_number();
    }

    if (is_alpha(c)) {
        return parse_identifier();
    }

    if (c == 61) {
        if (source[pos + 1] == 61) {
            current_token_type = TOKEN_EQ;
            current_token_value[0] = 61;
            current_token_value[1] = 61;
            current_token_value[2] = 0;
            pos = pos + 2;
            return 0;
        } else {
            current_token_type = TOKEN_ASSIGN;
            current_token_value[0] = 61;
            current_token_value[1] = 0;
            pos = pos + 1;
            return 0;
        }
    }

    if (c == 60) {
        if (source[pos + 1] == 61) {
            current_token_type = TOKEN_LE;
            current_token_value[0] = 60;
            current_token_value[1] = 61;
            current_token_value[2] = 0;
            pos = pos + 2;
            return 0;
        } else {
            current_token_type = TOKEN_LT;
            current_token_value[0] = 60;
            current_token_value[1] = 0;
            pos = pos + 1;
            return 0;
        }
    }

    if (c == 62) {
        if (source[pos + 1] == 61) {
            current_token_type = TOKEN_GE;
            current_token_value[0] = 62;
            current_token_value[1] = 61;
            current_token_value[2] = 0;
            pos = pos + 2;
            return 0;
        } else {
            current_token_type = TOKEN_GT;
            current_token_value[0] = 62;
            current_token_value[1] = 0;
            pos = pos + 1;
            return 0;
        }
    }

    if (c == 33) {
        if (source[pos + 1] == 61) {
            current_token_type = TOKEN_NE;
            current_token_value[0] = 33;
            current_token_value[1] = 61;
            current_token_value[2] = 0;
            pos = pos + 2;
            return 0;
        }
    }

    if (c == 43) {
        current_token_type = TOKEN_PLUS;
        current_token_value[0] = 43;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 45) {
        current_token_type = TOKEN_MINUS;
        current_token_value[0] = 45;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 42) {
        current_token_type = TOKEN_MULTIPLY;
        current_token_value[0] = 42;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 47) {
        current_token_type = TOKEN_DIVIDE;
        current_token_value[0] = 47;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 59) {
        current_token_type = TOKEN_SEMICOLON;
        current_token_value[0] = 59;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 40) {
        current_token_type = TOKEN_LPAREN;
        current_token_value[0] = 40;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 41) {
        current_token_type = TOKEN_RPAREN;
        current_token_value[0] = 41;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 123) {
        current_token_type = TOKEN_LBRACE;
        current_token_value[0] = 123;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 125) {
        current_token_type = TOKEN_RBRACE;
        current_token_value[0] = 125;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 44) {
        current_token_type = TOKEN_COMMA;
        current_token_value[0] = 44;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    pos = pos + 1;
    return next_token();
}

// ============== 主函数 ==============

int main() {
    source[0] = 105;
    source[1] = 110;
    source[2] = 116;
    source[3] = 32;
    source[4] = 120;
    source[5] = 32;
    source[6] = 61;
    source[7] = 32;
    source[8] = 49;
    source[9] = 48;
    source[10] = 59;
    source[11] = 32;
    source[12] = 114;
    source[13] = 101;
    source[14] = 116;
    source[15] = 117;
    source[16] = 114;
    source[17] = 110;
    source[18] = 32;
    source[19] = 120;
    source[20] = 59;
    source[21] = 0;
    
    next_token();
    int token1 = current_token_type;
    
    next_token();
    int token2 = current_token_type;
    
    next_token();
    int token3 = current_token_type;
    
    next_token();
    int token4 = current_token_type;
    
    next_token();
    int token5 = current_token_type;
    
    next_token();
    int token6 = current_token_type;
    
    return token1 + token6;
}
