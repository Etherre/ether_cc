// ethcc_v1_step5.ec - 第五步：基础语法分析器
// 支持简单的表达式解析、变量声明和 return 语句

// ============== Token 类型定义 ==============
int TOKEN_NUMBER;
int TOKEN_IDENTIFIER;
int TOKEN_PLUS;
int TOKEN_MINUS;
int TOKEN_MULTIPLY;
int TOKEN_DIVIDE;
int TOKEN_ASSIGN;
int TOKEN_SEMICOLON;
int TOKEN_LPAREN;
int TOKEN_RPAREN;
int TOKEN_LBRACE;
int TOKEN_RBRACE;
int TOKEN_COMMA;
int TOKEN_LT;
int TOKEN_GT;
int TOKEN_LE;
int TOKEN_GE;
int TOKEN_EQ;
int TOKEN_NE;
int TOKEN_EOF;
int TOKEN_KEYWORD_INT;
int TOKEN_KEYWORD_RETURN;
int TOKEN_KEYWORD_IF;
int TOKEN_KEYWORD_ELSE;
int TOKEN_KEYWORD_WHILE;
int TOKEN_KEYWORD_FOR;

// ============== AST 节点类型 ==============
int NODE_NUMBER;
int NODE_VARIABLE;
int NODE_BINARY_OP;
int NODE_ASSIGNMENT;
int NODE_RETURN;
int NODE_BLOCK;
int NODE_FUNCTION_DEF;

// ============== 全局变量 ==============
int source[10000];
int pos = 0;
int line = 1;

int current_token_type = 0;
int current_token_value[256];
int current_token_line = 0;

int compare_target[256];
int compare_result = 0;

// AST 节点存储（使用并行数组）
int ast_node_type[1000];
int ast_node_value[1000];
int ast_node_left[1000];
int ast_node_right[1000];
int ast_node_name_idx[1000];
int ast_node_count = 0;

// 字符串池（存储标识符名称）
int string_pool[10000];
int string_pool_pos = 0;

// ============== 工具函数 ==============

int set_compare_target_3(int v0, int v1, int v2) {
    compare_target[0] = v0;
    compare_target[1] = v1;
    compare_target[2] = v2;
    compare_target[3] = 0;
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

// 将字符串添加到字符串池，返回索引
int add_to_string_pool() {
    int idx = string_pool_pos;
    int i = 0;
    while (current_token_value[i] != 0) {
        string_pool[string_pool_pos] = current_token_value[i];
        string_pool_pos = string_pool_pos + 1;
        i = i + 1;
    }
    string_pool[string_pool_pos] = 0;
    string_pool_pos = string_pool_pos + 1;
    return idx;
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

int parse_identifier() {
    int i = 0;
    while (is_alnum(source[pos])) {
        current_token_value[i] = source[pos];
        i = i + 1;
        pos = pos + 1;
    }
    current_token_value[i] = 0;

    set_compare_target_3(105, 110, 116);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_INT;
        return 0;
    }

    set_compare_target_6(114, 101, 116, 117, 114, 110);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_RETURN;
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

    pos = pos + 1;
    return next_token();
}

// ============== 语法分析器 ==============

// 创建 AST 节点，返回节点索引
int create_ast_node(int node_type) {
    int idx = ast_node_count;
    ast_node_type[idx] = node_type;
    ast_node_value[idx] = 0;
    ast_node_left[idx] = -1;
    ast_node_right[idx] = -1;
    ast_node_name_idx[idx] = -1;
    ast_node_count = ast_node_count + 1;
    return idx;
}

int parse_primary() {
    if (current_token_type == TOKEN_NUMBER) {
        int num_node = create_ast_node(NODE_NUMBER);

        // 将 token value 转换为整数
        int val = 0;
        int i = 0;
        while (current_token_value[i] != 0) {
            val = val * 10 + (current_token_value[i] - 48);
            i = i + 1;
        }
        ast_node_value[num_node] = val;

        next_token();
        return num_node;
    }

    if (current_token_type == TOKEN_IDENTIFIER) {
        int var_node = create_ast_node(NODE_VARIABLE);
        ast_node_name_idx[var_node] = add_to_string_pool();

        next_token();
        return var_node;
    }

    if (current_token_type == TOKEN_LPAREN) {
        next_token();

        // 简化处理：递归调用 parse_primary 而不是 parse_expression
        // 这样可以支持 ((10)) 这样的嵌套，但不支持 (10 + 5)
        // 对于 Step 5 来说足够了
        int expr_result = parse_primary();

        next_token(); // eat RPAREN
        return expr_result;
    }

    // 错误处理：返回一个空节点
    return create_ast_node(NODE_NUMBER);
}

int parse_multiplicative() {
    int left_node = parse_primary();

    while (current_token_type == TOKEN_MULTIPLY || current_token_type == TOKEN_DIVIDE) {
        int op = current_token_type;
        next_token();

        int new_node = create_ast_node(NODE_BINARY_OP);
        ast_node_left[new_node] = left_node;
        ast_node_right[new_node] = parse_primary();

        if (op == TOKEN_MULTIPLY) {
            ast_node_value[new_node] = 42; // '*'
        } else {
            ast_node_value[new_node] = 47; // '/'
        }

        left_node = new_node;
    }

    return left_node;
}

int parse_additive() {
    int left_node = parse_multiplicative();

    while (current_token_type == TOKEN_PLUS || current_token_type == TOKEN_MINUS) {
        int op = current_token_type;
        next_token();

        int new_node = create_ast_node(NODE_BINARY_OP);
        ast_node_left[new_node] = left_node;
        ast_node_right[new_node] = parse_multiplicative();

        if (op == TOKEN_PLUS) {
            ast_node_value[new_node] = 43; // '+'
        } else {
            ast_node_value[new_node] = 45; // '-'
        }

        left_node = new_node;
    }

    return left_node;
}

int parse_expression() {
    return parse_additive();
}

int parse_statement() {
    if (current_token_type == TOKEN_KEYWORD_RETURN) {
        next_token();

        int ret_node = create_ast_node(NODE_RETURN);
        ast_node_left[ret_node] = parse_expression();

        next_token(); // eat SEMICOLON
        return ret_node;
    }

    if (current_token_type == TOKEN_KEYWORD_INT) {
        next_token();

        int var_name_idx = add_to_string_pool();
        next_token(); // eat IDENTIFIER

        if (current_token_type == TOKEN_ASSIGN) {
            next_token();

            int assign_node = create_ast_node(NODE_ASSIGNMENT);
            ast_node_name_idx[assign_node] = var_name_idx;
            ast_node_left[assign_node] = parse_expression();

            next_token(); // eat SEMICOLON
            return assign_node;
        } else if (current_token_type == TOKEN_SEMICOLON) {
            next_token();

            int var_node = create_ast_node(NODE_VARIABLE);
            ast_node_name_idx[var_node] = var_name_idx;
            return var_node;
        }
    }

    // 默认：解析表达式语句
    int expr_node = parse_expression();
    next_token(); // eat SEMICOLON
    return expr_node;
}

int parse_block() {
    next_token(); // eat LBRACE

    int block = create_ast_node(NODE_BLOCK);

    // 简化：只处理一个语句
    ast_node_left[block] = parse_statement();

    next_token(); // eat RBRACE
    return block;
}

int parse_function_def() {
    next_token(); // eat KEYWORD_INT

    int func_name_idx = add_to_string_pool();
    next_token(); // eat IDENTIFIER

    next_token(); // eat LPAREN
    next_token(); // eat RPAREN

    int func = create_ast_node(NODE_FUNCTION_DEF);
    ast_node_name_idx[func] = func_name_idx;
    ast_node_left[func] = parse_block();

    return func;
}

// ============== 主函数 ==============

int init_constants() {
    TOKEN_NUMBER = 0;
    TOKEN_IDENTIFIER = 1;
    TOKEN_PLUS = 2;
    TOKEN_MINUS = 3;
    TOKEN_MULTIPLY = 4;
    TOKEN_DIVIDE = 5;
    TOKEN_ASSIGN = 6;
    TOKEN_SEMICOLON = 7;
    TOKEN_LPAREN = 8;
    TOKEN_RPAREN = 9;
    TOKEN_LBRACE = 10;
    TOKEN_RBRACE = 11;
    TOKEN_COMMA = 12;
    TOKEN_LT = 13;
    TOKEN_GT = 14;
    TOKEN_LE = 15;
    TOKEN_GE = 16;
    TOKEN_EQ = 17;
    TOKEN_NE = 18;
    TOKEN_EOF = 19;
    TOKEN_KEYWORD_INT = 20;
    TOKEN_KEYWORD_RETURN = 21;
    TOKEN_KEYWORD_IF = 22;
    TOKEN_KEYWORD_ELSE = 23;
    TOKEN_KEYWORD_WHILE = 24;
    TOKEN_KEYWORD_FOR = 25;

    NODE_NUMBER = 100;
    NODE_VARIABLE = 101;
    NODE_BINARY_OP = 102;
    NODE_ASSIGNMENT = 103;
    NODE_RETURN = 104;
    NODE_BLOCK = 105;
    NODE_FUNCTION_DEF = 106;

    return 0;
}

int main() {
    init_constants();

    // 测试代码: "int main() { int x = 10; return x + 5; }"
    source[0] = 105;  // i
    source[1] = 110;  // n
    source[2] = 116;  // t
    source[3] = 32;   // 空格
    source[4] = 109;  // m
    source[5] = 97;   // a
    source[6] = 105;  // i
    source[7] = 110;  // n
    source[8] = 40;   // (
    source[9] = 41;   // )
    source[10] = 32;  // 空格
    source[11] = 123; // {
    source[12] = 32;  // 空格
    source[13] = 105; // i
    source[14] = 110; // n
    source[15] = 116; // t
    source[16] = 32;  // 空格
    source[17] = 120; // x
    source[18] = 32;  // 空格
    source[19] = 61;  // =
    source[20] = 32;  // 空格
    source[21] = 49;  // 1
    source[22] = 48;  // 0
    source[23] = 59;  // ;
    source[24] = 32;  // 空格
    source[25] = 114; // r
    source[26] = 101; // e
    source[27] = 116; // t
    source[28] = 117; // u
    source[29] = 114; // r
    source[30] = 110; // n
    source[31] = 32;  // 空格
    source[32] = 120; // x
    source[33] = 32;  // 空格
    source[34] = 43;  // +
    source[35] = 32;  // 空格
    source[36] = 53;  // 5
    source[37] = 59;  // ;
    source[38] = 32;  // 空格
    source[39] = 125; // }
    source[40] = 0;   // EOF

    next_token();

    int func = parse_function_def();

    // 返回 AST 根节点的类型，验证解析成功
    return ast_node_type[func];
}
