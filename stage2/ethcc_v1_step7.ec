// ethcc_v1_step7.ec - 第七步：添加 while 循环支持
// 在多语句代码块、if-else、比较运算符的基础上，增加 while 循环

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
int NODE_COMPARISON;
int NODE_ASSIGNMENT;
int NODE_RETURN;
int NODE_BLOCK;
int NODE_FUNCTION_DEF;
int NODE_IF_STATEMENT;
int NODE_WHILE_STATEMENT;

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

// 代码块子节点存储（使用一维数组模拟二维）
// 每个代码块最多 50 个子节点，最多 100 个代码块
int block_children[5000]; // 扁平化的一维数组
int block_children_count[100];
int block_count = 0;

// 字符串池（存储标识符名称）
int string_pool[10000];
int string_pool_pos = 0;

// ============== 工具函数 ==============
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

int set_compare_target_5(int v0, int v1, int v2, int v3, int v4) {
    compare_target[0] = v0;
    compare_target[1] = v1;
    compare_target[2] = v2;
    compare_target[3] = v3;
    compare_target[4] = v4;
    compare_target[5] = 0;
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

    set_compare_target_2(105, 102);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_IF;
        return 0;
    }

    set_compare_target_4(101, 108, 115, 101);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_ELSE;
        return 0;
    }

    set_compare_target_5(119, 104, 105, 108, 101);
    if (do_string_equals()) {
        current_token_type = TOKEN_KEYWORD_WHILE;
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

// 创建代码块节点
int create_block_node() {
    int idx = block_count;
    block_children_count[idx] = 0;
    block_count = block_count + 1;
    return idx;
}

// 向代码块添加子节点
int add_block_child(int block_idx, int child_idx) {
    int child_pos = block_children_count[block_idx];
    // 使用一维数组模拟二维：block_idx * 50 + child_pos
    int flat_index = block_idx * 50 + child_pos;
    block_children[flat_index] = child_idx;
    block_children_count[block_idx] = child_pos + 1;
    return 0;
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

int parse_comparison() {
    int left_node = parse_additive();

    while (current_token_type == TOKEN_LT || current_token_type == TOKEN_GT ||
           current_token_type == TOKEN_LE || current_token_type == TOKEN_GE ||
           current_token_type == TOKEN_EQ || current_token_type == TOKEN_NE) {
        int op = current_token_type;
        next_token();

        int comp_node = create_ast_node(NODE_COMPARISON);
        ast_node_left[comp_node] = left_node;
        ast_node_right[comp_node] = parse_additive();
        ast_node_value[comp_node] = op;

        left_node = comp_node;
    }

    return left_node;
}

int parse_expression() {
    return parse_comparison();
}

int parse_block() {
    next_token();

    int block_idx = create_block_node();
    int block_node = create_ast_node(NODE_BLOCK);
    ast_node_value[block_node] = block_idx;

    while (current_token_type != TOKEN_RBRACE && current_token_type != TOKEN_EOF) {
        // 内联语句解析逻辑，避免调用 parse_statement()
        if (current_token_type == TOKEN_KEYWORD_RETURN) {
            next_token();

            int ret_node = create_ast_node(NODE_RETURN);
            ast_node_left[ret_node] = parse_expression();

            next_token(); // eat SEMICOLON
            add_block_child(block_idx, ret_node);
        } else if (current_token_type == TOKEN_KEYWORD_IF) {
            // 简化的 if-else：只支持代码块形式
            next_token(); // eat IF

            next_token(); // eat LPAREN
            int if_cond = parse_expression();
            next_token(); // eat RPAREN

            int if_node = create_ast_node(NODE_IF_STATEMENT);
            ast_node_left[if_node] = if_cond;

            // then 分支：必须是代码块
            if (current_token_type == TOKEN_LBRACE) {
                ast_node_right[if_node] = parse_block();
            } else {
                // 如果不是代码块，跳过（简化处理）
                ast_node_right[if_node] = create_ast_node(NODE_BLOCK);
            }

            // else 分支（可选）
            if (current_token_type == TOKEN_KEYWORD_ELSE) {
                next_token(); // eat ELSE

                if (current_token_type == TOKEN_LBRACE) {
                    ast_node_name_idx[if_node] = parse_block();
                } else {
                    ast_node_name_idx[if_node] = -1;
                }
            } else {
                ast_node_name_idx[if_node] = -1;
            }

            add_block_child(block_idx, if_node);
        } else if (current_token_type == TOKEN_KEYWORD_WHILE) {
            // while 循环：while (condition) { body }
            next_token(); // eat WHILE

            next_token(); // eat LPAREN
            int while_cond = parse_expression();
            next_token(); // eat RPAREN

            int while_node = create_ast_node(NODE_WHILE_STATEMENT);
            ast_node_left[while_node] = while_cond;

            // 循环体：必须是代码块
            if (current_token_type == TOKEN_LBRACE) {
                ast_node_right[while_node] = parse_block();
            } else {
                // 如果不是代码块，创建空块（简化处理）
                ast_node_right[while_node] = create_ast_node(NODE_BLOCK);
            }

            add_block_child(block_idx, while_node);
        } else if (current_token_type == TOKEN_KEYWORD_INT) {
            next_token(); // eat INT

            int var_name_idx = add_to_string_pool();
            next_token(); // eat IDENTIFIER

            if (current_token_type == TOKEN_ASSIGN) {
                next_token(); // eat ASSIGN

                int assign_node = create_ast_node(NODE_ASSIGNMENT);
                ast_node_name_idx[assign_node] = var_name_idx;
                ast_node_left[assign_node] = parse_expression();

                next_token(); // eat SEMICOLON
                add_block_child(block_idx, assign_node);
            } else if (current_token_type == TOKEN_SEMICOLON) {
                next_token(); // eat SEMICOLON

                int var_node = create_ast_node(NODE_VARIABLE);
                ast_node_name_idx[var_node] = var_name_idx;
                add_block_child(block_idx, var_node);
            }
        } else {
            // 默认：表达式语句
            int expr_node = parse_expression();
            next_token(); // eat SEMICOLON
            add_block_child(block_idx, expr_node);
        }
    }

    next_token(); // eat RBRACE
    return block_node;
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
    NODE_COMPARISON = 103;
    NODE_ASSIGNMENT = 104;
    NODE_RETURN = 105;
    NODE_BLOCK = 106;
    NODE_FUNCTION_DEF = 107;
    NODE_IF_STATEMENT = 108;
    NODE_WHILE_STATEMENT = 109;

    return 0;
}

int main() {
    init_constants();

    // 测试代码: "int main() { int i = 0; while (i < 10) { i = i + 1; } return i; }"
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
    source[17] = 105; // i
    source[18] = 32;  // 空格
    source[19] = 61;  // =
    source[20] = 32;  // 空格
    source[21] = 48;  // 0
    source[22] = 59;  // ;
    source[23] = 32;  // 空格
    source[24] = 119; // w
    source[25] = 104; // h
    source[26] = 105; // i
    source[27] = 108; // l
    source[28] = 101; // e
    source[29] = 32;  // 空格
    source[30] = 40;  // (
    source[31] = 105; // i
    source[32] = 32;  // 空格
    source[33] = 60;  // <
    source[34] = 32;  // 空格
    source[35] = 49;  // 1
    source[36] = 48;  // 0
    source[37] = 41;  // )
    source[38] = 32;  // 空格
    source[39] = 123; // {
    source[40] = 32;  // 空格
    source[41] = 105; // i
    source[42] = 32;  // 空格
    source[43] = 61;  // =
    source[44] = 32;  // 空格
    source[45] = 105; // i
    source[46] = 32;  // 空格
    source[47] = 43;  // +
    source[48] = 32;  // 空格
    source[49] = 49;  // 1
    source[50] = 59;  // ;
    source[51] = 32;  // 空格
    source[52] = 125; // }
    source[53] = 32;  // 空格
    source[54] = 114; // r
    source[55] = 101; // e
    source[56] = 116; // t
    source[57] = 117; // u
    source[58] = 114; // r
    source[59] = 110; // n
    source[60] = 32;  // 空格
    source[61] = 105; // i
    source[62] = 59;  // ;
    source[63] = 32;  // 空格
    source[64] = 125; // }
    source[65] = 0;   // EOF

    next_token();

    int func = parse_function_def();

    // 返回 AST 根节点的类型，验证解析成功
    return ast_node_type[func];
}
