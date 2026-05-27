// ethcc_v1_step10.ec - 第十步：添加代码生成器
// 将 AST 转换为 C 代码，实现完整的编译流程（解析 + 代码生成）

// ============== Token 类型定义 ==============
int _dummy;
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
int TOKEN_LBRACKET;
int TOKEN_RBRACKET;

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
int NODE_FOR_STATEMENT;
int NODE_ARRAY_ACCESS;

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
int ast_node_index[1000];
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

    if (c == 91) {
        current_token_type = TOKEN_LBRACKET;
        current_token_value[0] = 91;
        current_token_value[1] = 0;
        pos = pos + 1;
        return 0;
    }

    if (c == 93) {
        current_token_type = TOKEN_RBRACKET;
        current_token_value[0] = 93;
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
    ast_node_index[idx] = -1;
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
        int name_idx = add_to_string_pool();
        next_token(); // eat IDENTIFIER

        // 检查是否是数组访问 arr[index]
        // 注意：只能用 parse_primary 解析索引，因为 parse_expression 在后面定义
        if (current_token_type == TOKEN_LBRACKET) {
            next_token(); // eat LBRACKET

            int array_node = create_ast_node(NODE_ARRAY_ACCESS);
            ast_node_name_idx[array_node] = name_idx;
            ast_node_index[array_node] = parse_primary();

            next_token(); // eat RBRACKET
            return array_node;
        }

        int var_node = create_ast_node(NODE_VARIABLE);
        ast_node_name_idx[var_node] = name_idx;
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
        } else if (current_token_type == TOKEN_KEYWORD_FOR) {
            // for 循环脱糖：for(init; cond; incr) body
            // 转换为 { init; while(cond) { body; incr; } }
            next_token(); // eat FOR
            next_token(); // eat LPAREN

            // 初始化部分
            int for_init = -1;
            if (current_token_type != TOKEN_SEMICOLON) {
                // 处理 for 循环的 init（可能是 int i = 0 或 i = 0）
                if (current_token_type == TOKEN_KEYWORD_INT) {
                    next_token(); // eat INT
                    int for_var_name_idx = add_to_string_pool();
                    next_token(); // eat IDENTIFIER
                    if (current_token_type == TOKEN_ASSIGN) {
                        next_token(); // eat ASSIGN
                        int for_assign_node = create_ast_node(NODE_ASSIGNMENT);
                        ast_node_name_idx[for_assign_node] = for_var_name_idx;
                        ast_node_left[for_assign_node] = parse_expression();
                        for_init = for_assign_node;
                    }
                } else {
                    for_init = parse_expression();
                }
            }
            next_token(); // eat SEMICOLON

            // 条件部分
            int for_cond = -1;
            if (current_token_type != TOKEN_SEMICOLON) {
                for_cond = parse_expression();
            }
            next_token(); // eat SEMICOLON

            // 递增部分
            int for_incr = -1;
            if (current_token_type != TOKEN_RPAREN) {
                for_incr = parse_expression();
            }
            next_token(); // eat RPAREN

            // 循环体
            int for_body = -1;
            if (current_token_type == TOKEN_LBRACE) {
                for_body = parse_block();
            } else {
                for_body = create_ast_node(NODE_BLOCK);
            }

            // 构建脱糖后的 AST：{ init; while(cond) { body; incr; } }
            int new_block_idx = create_block_node();
            int new_block_node = create_ast_node(NODE_BLOCK);
            ast_node_value[new_block_node] = new_block_idx;

            // 添加 init（如果有）
            if (for_init != -1) {
                add_block_child(new_block_idx, for_init);
            }

            // 创建 while 节点
            int for_while_node = create_ast_node(NODE_WHILE_STATEMENT);
            if (for_cond != -1) {
                ast_node_left[for_while_node] = for_cond;
            } else {
                // 无条件循环：用 1 表示 true
                int for_true_node = create_ast_node(NODE_NUMBER);
                ast_node_value[for_true_node] = 1;
                ast_node_left[for_while_node] = for_true_node;
            }

            // while 循环体包含 body + incr
            int for_while_body_idx = create_block_node();
            int for_while_body_node = create_ast_node(NODE_BLOCK);
            ast_node_value[for_while_body_node] = for_while_body_idx;
            add_block_child(for_while_body_idx, for_body);
            if (for_incr != -1) {
                add_block_child(for_while_body_idx, for_incr);
            }
            ast_node_right[for_while_node] = for_while_body_node;

            add_block_child(new_block_idx, for_while_node);
            add_block_child(block_idx, new_block_node);
        } else if (current_token_type == TOKEN_KEYWORD_INT) {
            next_token(); // eat INT

            int var_name_idx = add_to_string_pool();
            next_token(); // eat IDENTIFIER

            // 检查是否是数组声明 int arr[10];
            if (current_token_type == TOKEN_LBRACKET) {
                next_token(); // eat LBRACKET

                // 解析数组大小
                int arr_size = 0;
                int i = 0;
                while (current_token_value[i] != 0) {
                    arr_size = arr_size * 10 + (current_token_value[i] - 48);
                    i = i + 1;
                }
                next_token(); // eat NUMBER (array size)
                next_token(); // eat RBRACKET

                // 创建数组声明节点（用 NODE_VARIABLE + is_array 标记）
                int arr_var_node = create_ast_node(NODE_VARIABLE);
                ast_node_name_idx[arr_var_node] = var_name_idx;
                ast_node_value[arr_var_node] = arr_size; // 用 value 存储数组大小
                ast_node_index[arr_var_node] = 1;   // is_array 标记

                next_token(); // eat SEMICOLON
                add_block_child(block_idx, arr_var_node);
            } else if (current_token_type == TOKEN_ASSIGN) {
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
            // 处理标识符开头的语句（赋值、数组赋值、纯表达式）
            int expr_node = parse_expression();

            // 检查是否是赋值语句（包括数组赋值 arr[i] = expr 或普通赋值 x = expr）
            if (current_token_type == TOKEN_ASSIGN) {
                next_token(); // eat ASSIGN

                int assign_node9 = create_ast_node(NODE_ASSIGNMENT);
                ast_node_name_idx[assign_node9] = ast_node_name_idx[expr_node];
                ast_node_index[assign_node9] = ast_node_index[expr_node];
                ast_node_left[assign_node9] = parse_expression();

                next_token(); // eat SEMICOLON
                add_block_child(block_idx, assign_node9);
            } else {
                next_token(); // eat SEMICOLON
                add_block_child(block_idx, expr_node);
            }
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

// ============== 代码生成器 ==============

int cg_output[50000];
int cg_pos = 0;
int cg_temp_count = 0;
int cg_label_count = 0;
int cg_indent = 0;
int cg_result[256];
int cg_stack[2560];

int SLOT_LEFT;
int SLOT_RIGHT;
int SLOT_TEMP;
int SLOT_VAL;
int SLOT_L1;
int SLOT_L2;
int SLOT_IDX;

// 保存 cg_result 到指定槽位
int cg_save(int slot) {
    int base = slot * 256;
    int i = 0;
    while (cg_result[i] != 0) {
        cg_stack[base + i] = cg_result[i];
        i = i + 1;
    }
    cg_stack[base + i] = 0;
    return 0;
}

// 从指定槽位加载到 cg_result
int cg_load(int slot) {
    int base = slot * 256;
    int i = 0;
    while (cg_stack[base + i] != 0) {
        cg_result[i] = cg_stack[base + i];
        i = i + 1;
    }
    cg_result[i] = 0;
    return 0;
}

// 将字面数字转为 cg_result
int cg_set_result_n(int n) {
    int digits[16];
    int nd = 0;
    int val = n;
    if (n < 0) {
        cg_result[0] = 45;
        val = 0 - n;
        nd = 1;
    }
    if (val == 0) {
        cg_result[nd] = 48;
        cg_result[nd + 1] = 0;
        return 0;
    }
    int dpos = 0;
    while (val > 0) {
        digits[dpos] = 48 + val - (val / 10) * 10;
        val = val / 10;
        dpos = dpos + 1;
    }
    while (dpos > 0) {
        dpos = dpos - 1;
        cg_result[nd] = digits[dpos];
        nd = nd + 1;
    }
    cg_result[nd] = 0;
    return 0;
}

// 将字符串池索引指向的字符串设为 cg_result
int cg_set_result_s(int str_idx) {
    int i = 0;
    while (string_pool[str_idx + i] != 0) {
        cg_result[i] = string_pool[str_idx + i];
        i = i + 1;
    }
    cg_result[i] = 0;
    return 0;
}

// 将单个字符设为 cg_result
int cg_set_result_c(int c) {
    cg_result[0] = c;
    cg_result[1] = 0;
    return 0;
}

// 写单个字符
int cg_putc(int c) {
    cg_output[cg_pos] = c;
    cg_pos = cg_pos + 1;
    return 0;
}

// 写字符串池中的字符串
int cg_puts(int str_idx) {
    int i = 0;
    while (string_pool[str_idx + i] != 0) {
        cg_output[cg_pos] = string_pool[str_idx + i];
        cg_pos = cg_pos + 1;
        i = i + 1;
    }
    return 0;
}

// 写 cg_result 到输出
int cg_put_result() {
    int i = 0;
    while (cg_result[i] != 0) {
        cg_output[cg_pos] = cg_result[i];
        cg_pos = cg_pos + 1;
        i = i + 1;
    }
    return 0;
}

// 写整数
int cg_putn(int val) {
    cg_set_result_n(val);
    cg_put_result();
    return 0;
}

// 写缩进
int cg_emit_indent() {
    int i = 0;
    while (i < cg_indent) {
        cg_putc(32);
        cg_putc(32);
        cg_putc(32);
        cg_putc(32);
        i = i + 1;
    }
    return 0;
}

// 换行并缩进
int cg_newline() {
    cg_putc(10);
    cg_emit_indent();
    return 0;
}

// 创建新临时变量名
int cg_new_temp() {
    cg_result[0] = 116;
    cg_set_result_n(cg_temp_count);
    // 将数字拼接到 't' 后面
    int i = 1;
    while (cg_result[i] != 0) {
        i = i + 1;
    }
    // 临时存储数字
    int digits[16];
    int nd = 0;
    int n = cg_temp_count;
    cg_temp_count = cg_temp_count + 1;
    if (n == 0) {
        cg_result[1] = 48;
        cg_result[2] = 0;
        return 0;
    }
    while (n > 0) {
        digits[nd] = 48 + n - (n / 10) * 10;
        n = n / 10;
        nd = nd + 1;
    }
    i = 1;
    while (nd > 0) {
        nd = nd - 1;
        cg_result[i] = digits[nd];
        i = i + 1;
    }
    cg_result[i] = 0;
    return 0;
}

// 创建新标签名
int cg_new_label() {
    cg_result[0] = 108; // 'l'
    cg_set_result_n(cg_label_count);
    int i = 1;
    while (cg_result[i] != 0) {
        i = i + 1;
    }
    int digits[16];
    int nd = 0;
    int n = cg_label_count;
    cg_label_count = cg_label_count + 1;
    if (n == 0) {
        cg_result[1] = 48;
        cg_result[2] = 0;
        return 0;
    }
    while (n > 0) {
        digits[nd] = 48 + n - (n / 10) * 10;
        n = n / 10;
        nd = nd + 1;
    }
    int pos = 1;
    while (nd > 0) {
        nd = nd - 1;
        cg_result[pos] = digits[nd];
        pos = pos + 1;
    }
    cg_result[pos] = 0;
    return 0;
}

// 获取变量名（从字符串池中，基于 name_idx）
int cg_get_var_name(int name_idx) {
    cg_set_result_s(name_idx);
    return 0;
}

int cg_gen_node(int node_idx) {
    int node_type = ast_node_type[node_idx];

    if (node_type == NODE_NUMBER) {
        cg_set_result_n(ast_node_value[node_idx]);
        return 0;
    }

    if (node_type == NODE_VARIABLE) {
        if (ast_node_index[node_idx] == 1) {
            // 数组声明，不产生值
            cg_result[0] = 0;
            return 0;
        }
        cg_get_var_name(ast_node_name_idx[node_idx]);
        return 0;
    }

    if (node_type == NODE_ARRAY_ACCESS) {
        // 生成索引表达式
        int idx_node = ast_node_index[node_idx];
        cg_gen_node(idx_node);
        cg_save(SLOT_IDX);
        cg_save(SLOT_IDX);

        // 生成 "name[index]"
        cg_get_var_name(ast_node_name_idx[node_idx]);
        int name_len = 0;
        while (cg_result[name_len] != 0) {
            name_len = name_len + 1;
        }
        cg_result[name_len] = 91; // '['
        int j = 0;
        while (cg_stack[SLOT_IDX * 256 + j] != 0) {
            cg_result[name_len + 1 + j] = cg_stack[SLOT_IDX * 256 + j];
            j = j + 1;
        }
        cg_result[name_len + 1 + j] = 93; // ']'
        cg_result[name_len + 1 + j + 1] = 0;
        return 0;
    }

    if (node_type == NODE_BINARY_OP) {
        cg_gen_node(ast_node_left[node_idx]);
        cg_save(SLOT_LEFT);
        cg_save(SLOT_LEFT);

        cg_gen_node(ast_node_right[node_idx]);
        cg_save(SLOT_RIGHT);
        cg_save(SLOT_RIGHT);

        int op = ast_node_value[node_idx];

        // 生成 temp var
        cg_new_temp();
        cg_save(SLOT_TEMP);
        cg_save(SLOT_TEMP);

        // int tN = left op right;
        cg_newline();
        cg_putc(105); cg_putc(110); cg_putc(116); cg_putc(32); // "int "
        cg_load(SLOT_TEMP);
        cg_put_result();
        cg_putc(32); cg_putc(61); cg_putc(32); // " = "
        cg_load(SLOT_LEFT);
        cg_put_result();
        cg_putc(32);
        cg_putc(op);
        cg_putc(32);
        cg_load(SLOT_RIGHT);
        cg_put_result();
        cg_putc(59); // ;

        cg_load(SLOT_TEMP);
        return 0;
    }

    if (node_type == NODE_COMPARISON) {
        cg_gen_node(ast_node_left[node_idx]);
        cg_save(SLOT_LEFT);
        cg_save(SLOT_LEFT);

        cg_gen_node(ast_node_right[node_idx]);
        cg_save(SLOT_RIGHT);
        cg_save(SLOT_RIGHT);

        int op_token = ast_node_value[node_idx];

        cg_new_temp();
        cg_save(SLOT_TEMP);
        cg_save(SLOT_TEMP);

        // int tN = left OP right;
        cg_newline();
        cg_putc(105); cg_putc(110); cg_putc(116); cg_putc(32);
        cg_load(SLOT_TEMP);
        cg_put_result();
        cg_putc(32); cg_putc(61); cg_putc(32);
        cg_load(SLOT_LEFT);
        cg_put_result();
        cg_putc(32);

        // 输出比较运算符
        if (op_token == TOKEN_LT) {
            cg_putc(60);
        } else if (op_token == TOKEN_GT) {
            cg_putc(62);
        } else if (op_token == TOKEN_LE) {
            cg_putc(60); cg_putc(61);
        } else if (op_token == TOKEN_GE) {
            cg_putc(62); cg_putc(61);
        } else if (op_token == TOKEN_EQ) {
            cg_putc(61); cg_putc(61);
        } else if (op_token == TOKEN_NE) {
            cg_putc(33); cg_putc(61);
        }

        cg_putc(32);
        cg_load(SLOT_RIGHT);
        cg_put_result();
        cg_putc(59);

        cg_load(SLOT_TEMP);
        return 0;
    }

    if (node_type == NODE_ASSIGNMENT) {
        cg_gen_node(ast_node_left[node_idx]);
        cg_save(SLOT_VAL);
        cg_save(SLOT_VAL);

        cg_newline();

        if (ast_node_index[node_idx] != -1) {
            // 数组赋值: arr[index] = val
            int arr_ix_node = ast_node_index[node_idx];
            cg_gen_node(arr_ix_node);
            cg_save(SLOT_IDX);

            cg_get_var_name(ast_node_name_idx[node_idx]);
            cg_put_result();
            cg_putc(91);
            cg_load(SLOT_IDX);
            cg_put_result();
            cg_putc(93);
        } else {
            // 普通赋值: var = val
            cg_get_var_name(ast_node_name_idx[node_idx]);
            cg_put_result();
        }

        cg_putc(32); cg_putc(61); cg_putc(32);
        cg_load(SLOT_VAL);
        cg_put_result();
        cg_putc(59);

        cg_result[0] = 0;
        return 0;
    }

    if (node_type == NODE_RETURN) {
        cg_gen_node(ast_node_left[node_idx]);
        cg_save(SLOT_VAL);
        cg_save(SLOT_VAL);

        cg_newline();
        cg_putc(114); cg_putc(101); cg_putc(116); cg_putc(117); cg_putc(114); cg_putc(110); cg_putc(32);
        cg_load(SLOT_VAL);
        cg_put_result();
        cg_putc(59);

        cg_result[0] = 0;
        return 0;
    }

    if (node_type == NODE_BLOCK) {
        // 内联代码块生成（避免与 cg_gen_node 的循环依赖）
        int blk_idx = ast_node_value[node_idx];
        int blk_count = block_children_count[blk_idx];
        int blk_i = 0;
        while (blk_i < blk_count) {
            int blk_flat = blk_idx * 50 + blk_i;
            int blk_child = block_children[blk_flat];
            cg_gen_node(blk_child);
            blk_i = blk_i + 1;
        }
        cg_result[0] = 0;
        return 0;
    }

    if (node_type == NODE_FUNCTION_DEF) {
        // 生成函数签名
        cg_newline();
        if (ast_node_name_idx[node_idx] == -1) {
            // skip
        } else {
            cg_putc(105); cg_putc(110); cg_putc(116); cg_putc(32);
            cg_get_var_name(ast_node_name_idx[node_idx]);
            cg_put_result();
            cg_putc(40); cg_putc(41); cg_putc(32); cg_putc(123);
        }

        // 生成函数体
        cg_indent = 1;
        cg_gen_node(ast_node_left[node_idx]);

        // 闭合大括号
        cg_newline();
        cg_indent = 0;
        cg_putc(125);
        cg_newline();

        cg_result[0] = 0;
        return 0;
    }

    if (node_type == NODE_IF_STATEMENT) {
        int if_cond_node = ast_node_left[node_idx];
        int if_then_node = ast_node_right[node_idx];
        int if_else_node = ast_node_name_idx[node_idx];

        cg_gen_node(if_cond_node);
        cg_save(SLOT_VAL);
        cg_save(SLOT_VAL);

        cg_new_label();
        cg_save(SLOT_L1);
        cg_save(SLOT_L1);

        cg_new_label();
        cg_save(SLOT_L2);
        cg_save(SLOT_L2);

        // if (!cond) goto else_label;
        cg_newline();
        cg_putc(105); cg_putc(102); cg_putc(32); cg_putc(40); cg_putc(33);
        cg_load(SLOT_VAL);
        cg_put_result();
        cg_putc(41); cg_putc(32); cg_putc(103); cg_putc(111); cg_putc(116); cg_putc(111); cg_putc(32);
        cg_load(SLOT_L1);
        cg_put_result();
        cg_putc(59);

        // then 分支
        cg_gen_node(if_then_node);

        // goto end_label;
        cg_newline();
        cg_putc(103); cg_putc(111); cg_putc(116); cg_putc(111); cg_putc(32);
        cg_load(SLOT_L2);
        cg_put_result();
        cg_putc(59);

        // else_label:
        cg_newline();
        cg_load(SLOT_L1);
        cg_put_result();
        cg_putc(58);

        // else 分支（如果有）
        if (if_else_node != -1) {
            cg_gen_node(if_else_node);
        }

        // end_label:
        cg_newline();
        cg_load(SLOT_L2);
        cg_put_result();
        cg_putc(58);

        cg_result[0] = 0;
        return 0;
    }

    if (node_type == NODE_WHILE_STATEMENT) {
        int while_cond_node = ast_node_left[node_idx];
        int while_body_node = ast_node_right[node_idx];

        cg_new_label();
        cg_save(SLOT_L1);
        cg_save(SLOT_L1);

        cg_new_label();
        cg_save(SLOT_L2);
        cg_save(SLOT_L2);

        // start_label:
        cg_newline();
        cg_load(SLOT_L1);
        cg_put_result();
        cg_putc(58);

        // 生成条件
        cg_gen_node(while_cond_node);
        cg_save(SLOT_VAL);
        cg_save(SLOT_VAL);

        // if (!cond) goto end_label;
        cg_newline();
        cg_putc(105); cg_putc(102); cg_putc(32); cg_putc(40); cg_putc(33);
        cg_load(SLOT_VAL);
        cg_put_result();
        cg_putc(41); cg_putc(32); cg_putc(103); cg_putc(111); cg_putc(116); cg_putc(111); cg_putc(32);
        cg_load(SLOT_L2);
        cg_put_result();
        cg_putc(59);

        // body
        cg_gen_node(while_body_node);

        // goto start_label;
        cg_newline();
        cg_putc(103); cg_putc(111); cg_putc(116); cg_putc(111); cg_putc(32);
        cg_load(SLOT_L1);
        cg_put_result();
        cg_putc(59);

        // end_label:
        cg_newline();
        cg_load(SLOT_L2);
        cg_put_result();
        cg_putc(58);

        cg_result[0] = 0;
        return 0;
    }

    // 其他节点类型（NODE_FOR_STATEMENT 等）不做专门处理
    cg_result[0] = 0;
    return 0;
}

// 顶层代码生成
int cg_generate(int ast_root) {
    // 生成 #include 头
    cg_putc(35); cg_putc(105); cg_putc(110); cg_putc(99); cg_putc(108); cg_putc(117); cg_putc(100);
    cg_putc(101); cg_putc(32); cg_putc(60); cg_putc(115); cg_putc(116); cg_putc(100); cg_putc(105);
    cg_putc(111); cg_putc(46); cg_putc(104); cg_putc(62);
    cg_newline();
    cg_putc(35); cg_putc(105); cg_putc(110); cg_putc(99); cg_putc(108); cg_putc(117); cg_putc(100);
    cg_putc(101); cg_putc(32); cg_putc(60); cg_putc(115); cg_putc(116); cg_putc(100); cg_putc(108);
    cg_putc(105); cg_putc(98); cg_putc(46); cg_putc(104); cg_putc(62);
    cg_newline();
    cg_newline();

    // 生成所有函数定义（内联 block 生成）
    int blk_idx = ast_node_value[ast_root];
    int blk_count = block_children_count[blk_idx];
    int blk_i = 0;
    while (blk_i < blk_count) {
        int blk_flat = blk_idx * 50 + blk_i;
        int blk_child = block_children[blk_flat];
        cg_gen_node(blk_child);
        blk_i = blk_i + 1;
    }

    // 如果生成了 main 函数，添加 wrapper
    // 简化处理：添加标准 main wrapper
    cg_newline();
    cg_newline();
    cg_putc(105); cg_putc(110); cg_putc(116); cg_putc(32); cg_putc(109); cg_putc(97);
    cg_putc(105); cg_putc(110); cg_putc(40); cg_putc(41); cg_putc(32); cg_putc(123);
    cg_newline();
    cg_indent = 1;
    cg_newline();
    cg_putc(114); cg_putc(101); cg_putc(116); cg_putc(117); cg_putc(114); cg_putc(110);
    cg_putc(32); cg_putc(48); cg_putc(59);
    cg_newline();
    cg_indent = 0;
    cg_putc(125);
    cg_newline();

    return 0;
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
    TOKEN_LBRACKET = 26;
    TOKEN_RBRACKET = 27;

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
    NODE_FOR_STATEMENT = 110;
    NODE_ARRAY_ACCESS = 111;

    SLOT_LEFT = 0;
    SLOT_RIGHT = 1;
    SLOT_TEMP = 2;
    SLOT_VAL = 3;
    SLOT_L1 = 4;
    SLOT_L2 = 5;
    SLOT_IDX = 6;

    return 0;
}

int main() {
    init_constants();

    // 测试代码: "int main() { int a[3]; a[0] = 10; a[1] = 20; return a[0] + a[1]; }"
    // 预期: 解析成功, AST根节点类型 = NODE_FUNCTION_DEF (107)
    source[0] = 105;  // i
    source[1] = 110;  // n
    source[2] = 116;  // t
    source[3] = 32;   //
    source[4] = 109;  // m
    source[5] = 97;   // a
    source[6] = 105;  // i
    source[7] = 110;  // n
    source[8] = 40;   // (
    source[9] = 41;   // )
    source[10] = 32;  //
    source[11] = 123; // {
    source[12] = 32;  //
    source[13] = 105; // i
    source[14] = 110; // n
    source[15] = 116; // t
    source[16] = 32;  //
    source[17] = 97;  // a
    source[18] = 91;  // [
    source[19] = 51;  // 3
    source[20] = 93;  // ]
    source[21] = 59;  // ;
    source[22] = 32;  //
    source[23] = 97;  // a
    source[24] = 91;  // [
    source[25] = 48;  // 0
    source[26] = 93;  // ]
    source[27] = 32;  //
    source[28] = 61;  // =
    source[29] = 32;  //
    source[30] = 49;  // 1
    source[31] = 48;  // 0
    source[32] = 59;  // ;
    source[33] = 32;  //
    source[34] = 97;  // a
    source[35] = 91;  // [
    source[36] = 49;  // 1
    source[37] = 93;  // ]
    source[38] = 32;  //
    source[39] = 61;  // =
    source[40] = 32;  //
    source[41] = 50;  // 2
    source[42] = 48;  // 0
    source[43] = 59;  // ;
    source[44] = 32;  //
    source[45] = 114; // r
    source[46] = 101; // e
    source[47] = 116; // t
    source[48] = 117; // u
    source[49] = 114; // r
    source[50] = 110; // n
    source[51] = 32;  //
    source[52] = 97;  // a
    source[53] = 91;  // [
    source[54] = 48;  // 0
    source[55] = 93;  // ]
    source[56] = 32;  //
    source[57] = 43;  // +
    source[58] = 32;  //
    source[59] = 97;  // a
    source[60] = 91;  // [
    source[61] = 49;  // 1
    source[62] = 93;  // ]
    source[63] = 59;  // ;
    source[64] = 32;  //
    source[65] = 125; // }
    source[66] = 0;   // EOF

    next_token();

    int func = parse_function_def();

    // 调用代码生成器
    cg_generate(func);

    // 返回生成代码的长度
    return cg_pos;
}
