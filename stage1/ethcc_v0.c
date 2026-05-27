//
// Created by 94128 on 2026/4/25.
//
#include <ctype.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// ============== 词法分析器 ==============

typedef enum {
	TOKEN_NUMBER,
	TOKEN_CHAR,
	TOKEN_STRING,
	TOKEN_IDENTIFIER,
	TOKEN_PLUS,
	TOKEN_MINUS,
	TOKEN_MULTIPLY,
	TOKEN_DIVIDE,
	TOKEN_ASSIGN,
	TOKEN_SEMICOLON,
	TOKEN_LPAREN,
	TOKEN_RPAREN,
	TOKEN_LBRACE,
	TOKEN_RBRACE,
	TOKEN_COMMA,
	TOKEN_LT,
	TOKEN_GT,
	TOKEN_LE,
	TOKEN_GE,
	TOKEN_EQ,
	TOKEN_NE,
	TOKEN_LBRACKET,
	TOKEN_RBRACKET,
	TOKEN_LOGICAL_AND,
	TOKEN_LOGICAL_OR,
	TOKEN_LOGICAL_NOT,
	TOKEN_KEYWORD_INT,
	TOKEN_KEYWORD_CHAR,
	TOKEN_KEYWORD_VOID,
	TOKEN_KEYWORD_RETURN,
	TOKEN_KEYWORD_IF,
	TOKEN_KEYWORD_ELSE,
	TOKEN_KEYWORD_WHILE,
	TOKEN_KEYWORD_FOR,
	TOKEN_EOF
} TokenType;

typedef struct {
	TokenType type;
	char value[256];
	int line;
} Token;

typedef struct {
	const char *source;
	int pos;
	int line;
} Lexer;

void lexer_init(Lexer *lexer, const char *source) {
	lexer->source = source;
	lexer->pos = 0;
	lexer->line = 1;
}

void skip_whitespace(Lexer *lexer) {
	while(lexer->source[lexer->pos] != '\0') {
		const char c = lexer->source[lexer->pos];

		if(c == ' ' || c == '\t' || c == '\n' || c == '\r') {
			if(c == '\n')
				lexer->line++;
			lexer->pos++;
		} else if(c == '/' && lexer->source[lexer->pos + 1] == '/') {
			// 单行注释 //
			lexer->pos += 2;
			while(lexer->source[lexer->pos] != '\0' && lexer->source[lexer->pos] != '\n') { lexer->pos++; }
		} else if(c == '/' && lexer->source[lexer->pos + 1] == '*') {
			// 多行注释 /* */
			lexer->pos += 2;
			while(lexer->source[lexer->pos] != '\0') {
				if(lexer->source[lexer->pos] == '*' && lexer->source[lexer->pos + 1] == '/') {
					lexer->pos += 2;
					break;
				}
				if(lexer->source[lexer->pos] == '\n')
					lexer->line++;
				lexer->pos++;
			}
		} else { break; }
	}
}

Token lexer_next(Lexer *lexer) {
	Token token = {0};
	token.line = lexer->line;

	skip_whitespace(lexer);

	const char c = lexer->source[lexer->pos];

	if(c == '\0') {
		token.type = TOKEN_EOF;
		strcpy(token.value, "EOF");
		return token;
	}

	if(isdigit(c)) {
		int i = 0;
		while(isdigit(lexer->source[lexer->pos])) { token.value[i++] = lexer->source[lexer->pos++]; }
		token.value[i] = '\0';
		token.type = TOKEN_NUMBER;
		return token;
	}

	// 处理字符字面量 'a'
	if(c == '\'') {
		lexer->pos++;
		if(lexer->source[lexer->pos] == '\0') {
			fprintf(stderr, "error [line %d]: unterminated char literal\n", lexer->line);
			exit(1);
		}

		// 处理转义字符
		if(lexer->source[lexer->pos] == '\\') {
			lexer->pos++;
			if(lexer->source[lexer->pos] == '\0') {
				fprintf(stderr, "error [line %d]: unterminated escape sequence in char literal\n", lexer->line);
				exit(1);
			}

			const char escape_char = lexer->source[lexer->pos];
			switch(escape_char) {
				case 'n':
					token.value[0] = '\n';
					break;
				case 't':
					token.value[0] = '\t';
					break;
				case 'r':
					token.value[0] = '\r';
					break;
				case '\\':
					token.value[0] = '\\';
					break;
				case '\'':
					token.value[0] = '\'';
					break;
				case '"':
					token.value[0] = '"';
					break;
				case '0':
					token.value[0] = '\0';
					break;
				default:
					fprintf(stderr, "error [line %d]: unknown escape sequence '\\%c'\n", lexer->line, escape_char);
					exit(1);
			}
		} else { token.value[0] = lexer->source[lexer->pos]; }
		token.value[1] = '\0';
		lexer->pos++;

		if(lexer->source[lexer->pos] != '\'') {
			fprintf(stderr, "error [line %d]: expected closing '\''\n", lexer->line);
			exit(1);
		}
		lexer->pos++;

		token.type = TOKEN_CHAR;
		return token;
	}

	// 处理字符串字面量 "hello"
	if(c == '"') {
		lexer->pos++;
		int i = 0;
		while(lexer->source[lexer->pos] != '"' && lexer->source[lexer->pos] != '\0') {
			// 处理转义字符
			if(lexer->source[lexer->pos] == '\\' && i < 253) {
				lexer->pos++;
				if(lexer->source[lexer->pos] == '\0') {
					fprintf(stderr, "error [line %d]: unterminated escape sequence in string literal\n", lexer->line);
					exit(1);
				}

				const char escape_char = lexer->source[lexer->pos];
				switch(escape_char) {
					case 'n':
						token.value[i++] = '\n';
						break;
					case 't':
						token.value[i++] = '\t';
						break;
					case 'r':
						token.value[i++] = '\r';
						break;
					case '\\':
						token.value[i++] = '\\';
						break;
					case '"':
						token.value[i++] = '"';
						break;
					case '\'':
						token.value[i++] = '\'';
						break;
					case '0':
						token.value[i++] = '\0';
						break;
					default:
						// 未知转义序列，保留原样
						token.value[i++] = '\\';
						token.value[i++] = escape_char;
						break;
				}
			} else
				if(i < 254) { token.value[i++] = lexer->source[lexer->pos]; }
			lexer->pos++;
		}
		token.value[i] = '\0';

		if(lexer->source[lexer->pos] == '"') { lexer->pos++; } else {
			fprintf(stderr, "error [line %d]: unterminated string literal\n", lexer->line);
			exit(1);
		}

		token.type = TOKEN_STRING;
		return token;
	}

	if(isalpha(c) || c == '_') {
		int i = 0;
		while(isalnum(lexer->source[lexer->pos]) || lexer->source[lexer->pos] == '_') {
			token.value[i++] = lexer->source[lexer->pos++];
		}
		token.value[i] = '\0';

		if(strcmp(token.value, "int") == 0) { token.type = TOKEN_KEYWORD_INT; } else if(
			strcmp(token.value, "char") == 0) { token.type = TOKEN_KEYWORD_CHAR; } else if(
			strcmp(token.value, "void") == 0) { token.type = TOKEN_KEYWORD_VOID; } else if(
			strcmp(token.value, "return") == 0) { token.type = TOKEN_KEYWORD_RETURN; } else if(
			strcmp(token.value, "if") == 0) { token.type = TOKEN_KEYWORD_IF; } else if(
			strcmp(token.value, "else") == 0) { token.type = TOKEN_KEYWORD_ELSE; } else if(
			strcmp(token.value, "while") == 0) { token.type = TOKEN_KEYWORD_WHILE; } else if(
			strcmp(token.value, "for") == 0) { token.type = TOKEN_KEYWORD_FOR; } else { token.type = TOKEN_IDENTIFIER; }
		return token;
	}

	lexer->pos++;
	switch(c) {
		case '+':
			token.type = TOKEN_PLUS;
			strcpy(token.value, "+");
			break;
		case '-':
			token.type = TOKEN_MINUS;
			strcpy(token.value, "-");
			break;
		case '*':
			token.type = TOKEN_MULTIPLY;
			strcpy(token.value, "*");
			break;
		case '/':
			token.type = TOKEN_DIVIDE;
			strcpy(token.value, "/");
			break;
		case '=':
			if(lexer->source[lexer->pos] == '=') {
				lexer->pos++;
				token.type = TOKEN_EQ;
				strcpy(token.value, "==");
			} else {
				token.type = TOKEN_ASSIGN;
				strcpy(token.value, "=");
			}
			break;
		case '<':
			if(lexer->source[lexer->pos] == '=') {
				lexer->pos++;
				token.type = TOKEN_LE;
				strcpy(token.value, "<=");
			} else {
				token.type = TOKEN_LT;
				strcpy(token.value, "<");
			}
			break;
		case '>':
			if(lexer->source[lexer->pos] == '=') {
				lexer->pos++;
				token.type = TOKEN_GE;
				strcpy(token.value, ">=");
			} else {
				token.type = TOKEN_GT;
				strcpy(token.value, ">");
			}
			break;
		case '!':
			if(lexer->source[lexer->pos] == '=') {
				lexer->pos++;
				token.type = TOKEN_NE;
				strcpy(token.value, "!=");
			} else if(lexer->source[lexer->pos] == '&') {
				// 这不是有效的，单独处理
				fprintf(stderr, "error [line %d]: unexpected '!'\n", lexer->line);
				exit(1);
			} else {
				token.type = TOKEN_LOGICAL_NOT;
				strcpy(token.value, "!");
			}
			break;
		case '&':
			if(lexer->source[lexer->pos] == '&') {
				lexer->pos++;
				token.type = TOKEN_LOGICAL_AND;
				strcpy(token.value, "&&");
			} else {
				fprintf(stderr, "error [line %d]: unexpected '&'\n", lexer->line);
				exit(1);
			}
			break;
		case '|':
			if(lexer->source[lexer->pos] == '|') {
				lexer->pos++;
				token.type = TOKEN_LOGICAL_OR;
				strcpy(token.value, "||");
			} else {
				fprintf(stderr, "error [line %d]: unexpected '|'\n", lexer->line);
				exit(1);
			}
			break;
		case ';':
			token.type = TOKEN_SEMICOLON;
			strcpy(token.value, ";");
			break;
		case ',':
			token.type = TOKEN_COMMA;
			strcpy(token.value, ",");
			break;
		case '(':
			token.type = TOKEN_LPAREN;
			strcpy(token.value, "(");
			break;
		case ')':
			token.type = TOKEN_RPAREN;
			strcpy(token.value, ")");
			break;
		case '{':
			token.type = TOKEN_LBRACE;
			strcpy(token.value, "{");
			break;
		case '}':
			token.type = TOKEN_RBRACE;
			strcpy(token.value, "}");
			break;
		case '[':
			token.type = TOKEN_LBRACKET;
			strcpy(token.value, "[");
			break;
		case ']':
			token.type = TOKEN_RBRACKET;
			strcpy(token.value, "]");
			break;
		default:
			fprintf(stderr, "error [line %d]: unknown character '%c'\n", lexer->line, c);
			exit(1);
	}

	return token;
}

// ============== 语法分析器 ==============

typedef enum {
	NODE_NUMBER,
	NODE_CHAR,
	NODE_STRING,
	NODE_VARIABLE,
	NODE_ARRAY_ACCESS,
	NODE_ARRAY_INIT,
	NODE_BINARY_OP,
	NODE_UNARY_OP,
	NODE_LOGICAL_OP,
	NODE_ASSIGNMENT,
	NODE_FUNCTION_CALL,
	NODE_RETURN,
	NODE_FUNCTION_DEF,
	NODE_BLOCK,
	NODE_IF_STATEMENT,
	NODE_WHILE_STATEMENT,
	NODE_FOR_STATEMENT,
	NODE_COMPARISON
} NodeType;

typedef struct ASTNode {
	NodeType type;
	char name[256];
	int value;
	char char_value;
	char string_value[256];
	struct ASTNode *left;
	struct ASTNode *right;
	struct ASTNode *index;
	struct ASTNode **children;
	int children_count;
	struct ASTNode **params;
	int params_count;
	int is_array;
	int array_size;
	int is_2d_array;
	int array_size_2;
	int is_declared;
	TokenType var_type;
} ASTNode;

ASTNode *create_node(const NodeType type) {
	ASTNode *node = (ASTNode *)malloc(sizeof(ASTNode));
	memset(node, 0, sizeof(ASTNode));
	node->type = type;
	node->children = NULL;
	node->children_count = 0;
	node->params = NULL;
	node->params_count = 0;
	node->is_array = 0;
	node->array_size = 0;
	node->is_declared = 0;
	node->var_type = TOKEN_KEYWORD_INT;
	return node;
}

typedef struct {
	Lexer lexer;
	Token current_token;
} Parser;

void parser_init(Parser *parser, const char *source) {
	lexer_init(&parser->lexer, source);
	parser->current_token = lexer_next(&parser->lexer);
}

void eat(Parser *parser, const TokenType type) {
	if(parser->current_token.type == type) { parser->current_token = lexer_next(&parser->lexer); } else {
		fprintf(
			stderr,
			"error [line %d]: syntax error, expected type %d, but got type %d\n",
			parser->current_token.line,
			type,
			parser->current_token.type);
		exit(1);
	}
}

ASTNode *parse_expression(Parser *parser);
ASTNode *parse_additive(Parser *parser);

ASTNode *parse_comparison(Parser *parser) {
	ASTNode *node = parse_additive(parser);

	while(parser->current_token.type == TOKEN_LT || parser->current_token.type == TOKEN_GT || parser->current_token.type
	      == TOKEN_LE || parser->current_token.type == TOKEN_GE || parser->current_token.type == TOKEN_EQ || parser->
	      current_token.type == TOKEN_NE) {
		const TokenType op = parser->current_token.type;
		eat(parser, op);

		ASTNode *comp_node = create_node(NODE_COMPARISON);
		comp_node->left = node;
		comp_node->right = parse_additive(parser);

		switch(op) {
			case TOKEN_LT:
				comp_node->name[0] = '<';
				break;
			case TOKEN_GT:
				comp_node->name[0] = '>';
				break;
			case TOKEN_LE:
				strcpy(comp_node->name, "<=");
				break;
			case TOKEN_GE:
				strcpy(comp_node->name, ">=");
				break;
			case TOKEN_EQ:
				strcpy(comp_node->name, "==");
				break;
			case TOKEN_NE:
				strcpy(comp_node->name, "!=");
				break;
			default:
				break;
		}

		node = comp_node;
	}

	return node;
}

ASTNode *parse_logical_and(Parser *parser) {
	ASTNode *node = parse_comparison(parser);

	while(parser->current_token.type == TOKEN_LOGICAL_AND) {
		eat(parser, TOKEN_LOGICAL_AND);

		ASTNode *log_node = create_node(NODE_LOGICAL_OP);
		log_node->left = node;
		log_node->right = parse_comparison(parser);
		log_node->name[0] = '&';

		node = log_node;
	}

	return node;
}

ASTNode *parse_logical_or(Parser *parser) {
	ASTNode *node = parse_logical_and(parser);

	while(parser->current_token.type == TOKEN_LOGICAL_OR) {
		eat(parser, TOKEN_LOGICAL_OR);

		ASTNode *log_node = create_node(NODE_LOGICAL_OP);
		log_node->left = node;
		log_node->right = parse_logical_and(parser);
		log_node->name[0] = '|';

		node = log_node;
	}

	return node;
}

ASTNode *parse_primary(Parser *parser) {
	const Token token = parser->current_token;

	if(token.type == TOKEN_NUMBER) {
		ASTNode *node = create_node(NODE_NUMBER);
		node->value = atoi(token.value);
		eat(parser, TOKEN_NUMBER);
		return node;
	}

	if(token.type == TOKEN_CHAR) {
		ASTNode *node = create_node(NODE_CHAR);
		node->char_value = token.value[0];
		node->value = token.value[0];
		eat(parser, TOKEN_CHAR);
		return node;
	}

	if(token.type == TOKEN_STRING) {
		ASTNode *node = create_node(NODE_STRING);
		strcpy(node->string_value, token.value);
		eat(parser, TOKEN_STRING);
		return node;
	}

	if(token.type == TOKEN_IDENTIFIER) {
		ASTNode *node = create_node(NODE_VARIABLE);
		strcpy(node->name, token.value);
		eat(parser, TOKEN_IDENTIFIER);

		// 检查是否是数组访问
		if(parser->current_token.type == TOKEN_LBRACKET) {
			eat(parser, TOKEN_LBRACKET);

			ASTNode *array_node = create_node(NODE_ARRAY_ACCESS);
			strcpy(array_node->name, node->name);
			array_node->index = parse_expression(parser);
			free(node);

			eat(parser, TOKEN_RBRACKET);
			return array_node;
		}

		if(parser->current_token.type == TOKEN_LPAREN) {
			eat(parser, TOKEN_LPAREN);
			ASTNode *call_node = create_node(NODE_FUNCTION_CALL);
			strcpy(call_node->name, node->name);
			free(node);

			call_node->children = (ASTNode **)malloc(sizeof(ASTNode *) * 10);
			call_node->children_count = 0;

			if(parser->current_token.type != TOKEN_RPAREN) {
				call_node->children[call_node->children_count++] = parse_expression(parser);
				while(parser->current_token.type == TOKEN_COMMA) {
					eat(parser, TOKEN_COMMA);
					call_node->children[call_node->children_count++] = parse_expression(parser);
				}
			}

			eat(parser, TOKEN_RPAREN);
			return call_node;
		}

		return node;
	}

	// 处理一元运算符 !
	if(token.type == TOKEN_LOGICAL_NOT) {
		eat(parser, TOKEN_LOGICAL_NOT);

		ASTNode *unary_node = create_node(NODE_UNARY_OP);
		unary_node->name[0] = '!';
		unary_node->left = parse_primary(parser);
		return unary_node;
	}

	// 处理一元运算符 - (负号)
	if(token.type == TOKEN_MINUS) {
		eat(parser, TOKEN_MINUS);

		ASTNode *unary_node = create_node(NODE_UNARY_OP);
		unary_node->name[0] = '-';
		unary_node->left = parse_primary(parser);
		return unary_node;
	}

	// 处理一元运算符 + (正号)
	if(token.type == TOKEN_PLUS) {
		eat(parser, TOKEN_PLUS);

		ASTNode *unary_node = create_node(NODE_UNARY_OP);
		unary_node->name[0] = '+';
		unary_node->left = parse_primary(parser);
		return unary_node;
	}

	// 处理一元运算符 & (取地址)
	if(token.type == TOKEN_LOGICAL_AND) {
		eat(parser, TOKEN_LOGICAL_AND);

		ASTNode *unary_node = create_node(NODE_UNARY_OP);
		unary_node->name[0] = '&';
		unary_node->left = parse_primary(parser);
		return unary_node;
	}

	if(token.type == TOKEN_LPAREN) {
		eat(parser, TOKEN_LPAREN);
		ASTNode *node = parse_expression(parser);
		eat(parser, TOKEN_RPAREN);
		return node;
	}

	fprintf(stderr, "error [line %d]: unexpected token type %d", token.line, token.type);
	if(token.type == TOKEN_IDENTIFIER) { fprintf(stderr, " (identifier: '%s')", token.value); } else if(
		token.value[0] != '\0') { fprintf(stderr, " (value: '%s')", token.value); }
	fprintf(stderr, "\n");
	exit(1);
}

ASTNode *parse_multiplicative(Parser *parser) {
	ASTNode *node = parse_primary(parser);

	while(parser->current_token.type == TOKEN_MULTIPLY || parser->current_token.type == TOKEN_DIVIDE) {
		const TokenType op = parser->current_token.type;
		eat(parser, op);

		ASTNode *bin_node = create_node(NODE_BINARY_OP);
		bin_node->left = node;
		bin_node->right = parse_primary(parser);
		bin_node->name[0] = (op == TOKEN_MULTIPLY) ? '*' : '/';

		node = bin_node;
	}

	return node;
}

ASTNode *parse_expression(Parser *parser) { return parse_logical_or(parser); }

ASTNode *parse_additive(Parser *parser) {
	ASTNode *node = parse_multiplicative(parser);

	while(parser->current_token.type == TOKEN_PLUS || parser->current_token.type == TOKEN_MINUS) {
		const TokenType op = parser->current_token.type;
		eat(parser, op);

		ASTNode *bin_node = create_node(NODE_BINARY_OP);
		bin_node->left = node;
		bin_node->right = parse_multiplicative(parser);
		bin_node->name[0] = (op == TOKEN_PLUS) ? '+' : '-';

		node = bin_node;
	}

	return node;
}

ASTNode *parse_block(Parser *parser);

ASTNode *parse_statement(Parser *parser) {
	if(parser->current_token.type == TOKEN_KEYWORD_RETURN) {
		eat(parser, TOKEN_KEYWORD_RETURN);
		ASTNode *node = create_node(NODE_RETURN);
		node->left = parse_comparison(parser);
		eat(parser, TOKEN_SEMICOLON);
		return node;
	}

	if(parser->current_token.type == TOKEN_KEYWORD_IF) {
		eat(parser, TOKEN_KEYWORD_IF);

		ASTNode *if_node = create_node(NODE_IF_STATEMENT);

		eat(parser, TOKEN_LPAREN);
		if_node->left = parse_expression(parser);
		eat(parser, TOKEN_RPAREN);

		// 如果下一个 token 是 '{'，则解析为块
		if(parser->current_token.type == TOKEN_LBRACE) { if_node->right = parse_block(parser); } else {
			if_node->right = parse_statement(parser);
		}

		if(parser->current_token.type == TOKEN_KEYWORD_ELSE) {
			eat(parser, TOKEN_KEYWORD_ELSE);
			if(parser->current_token.type == TOKEN_LBRACE) {
				if_node->children = (ASTNode **)malloc(sizeof(ASTNode *) * 1);
				if_node->children[0] = parse_block(parser);
				if_node->children_count = 1;
			} else {
				if_node->children = (ASTNode **)malloc(sizeof(ASTNode *) * 1);
				if_node->children[0] = parse_statement(parser);
				if_node->children_count = 1;
			}
		} else {
			if_node->children = NULL;
			if_node->children_count = 0;
		}

		return if_node;
	}

	if(parser->current_token.type == TOKEN_KEYWORD_WHILE) {
		eat(parser, TOKEN_KEYWORD_WHILE);

		ASTNode *while_node = create_node(NODE_WHILE_STATEMENT);

		eat(parser, TOKEN_LPAREN);
		while_node->left = parse_expression(parser);
		eat(parser, TOKEN_RPAREN);

		// 如果下一个 token 是 '{'，则解析为块
		if(parser->current_token.type == TOKEN_LBRACE) { while_node->right = parse_block(parser); } else {
			while_node->right = parse_statement(parser);
		}

		return while_node;
	}

	if(parser->current_token.type == TOKEN_KEYWORD_FOR) {
		eat(parser, TOKEN_KEYWORD_FOR);

		eat(parser, TOKEN_LPAREN);

		// 初始化部分
		ASTNode *init = NULL;
		if(parser->current_token.type != TOKEN_SEMICOLON) { init = parse_statement(parser); } else {
			eat(parser, TOKEN_SEMICOLON);
		}

		// 条件部分
		ASTNode *cond = NULL;
		if(parser->current_token.type != TOKEN_SEMICOLON) { cond = parse_expression(parser); }
		eat(parser, TOKEN_SEMICOLON);

		// 递增部分
		ASTNode *incr = NULL;
		if(parser->current_token.type != TOKEN_RPAREN) { incr = parse_expression(parser); }
		eat(parser, TOKEN_RPAREN);

		// 循环体
		ASTNode *body = NULL;
		if(parser->current_token.type == TOKEN_LBRACE) { body = parse_block(parser); } else {
			body = parse_statement(parser);
		}

		// 将 for 转换为 while
		// for(init; cond; incr) body  =>  { init; while(cond) { body; incr; } }
		ASTNode *for_block = create_node(NODE_BLOCK);
		for_block->children = (ASTNode **)malloc(sizeof(ASTNode *) * 2);
		for_block->children_count = 0;

		if(init) { for_block->children[for_block->children_count++] = init; }

		ASTNode *while_node = create_node(NODE_WHILE_STATEMENT);
		while_node->left = cond ? cond : create_node(NODE_NUMBER); // 默认 true
		if(while_node->left && while_node->left->type == NODE_NUMBER) { while_node->left->value = 1; }

		ASTNode *while_body = create_node(NODE_BLOCK);
		while_body->children = (ASTNode **)malloc(sizeof(ASTNode *) * 2);
		while_body->children_count = 0;
		while_body->children[while_body->children_count++] = body;
		if(incr) { while_body->children[while_body->children_count++] = incr; }

		while_node->right = while_body;
		for_block->children[for_block->children_count++] = while_node;

		return for_block;
	}

	if(parser->current_token.type == TOKEN_KEYWORD_INT || parser->current_token.type == TOKEN_KEYWORD_CHAR) {
		const TokenType var_type = parser->current_token.type;
		eat(parser, var_type);

		const Token var_name = parser->current_token;
		eat(parser, TOKEN_IDENTIFIER);

		ASTNode *node = NULL;

		// 检查是否是数组声明
		if(parser->current_token.type == TOKEN_LBRACKET) {
			eat(parser, TOKEN_LBRACKET);

			// 简单处理：只支持固定大小数组
			if(parser->current_token.type == TOKEN_NUMBER) {
				node = create_node(NODE_VARIABLE);
				strcpy(node->name, var_name.value);
				node->is_array = 1;
				node->array_size = atoi(parser->current_token.value);
				eat(parser, TOKEN_NUMBER);
			}

			eat(parser, TOKEN_RBRACKET);

			// 检查是否是二维数组
			if(parser->current_token.type == TOKEN_LBRACKET) {
				eat(parser, TOKEN_LBRACKET);

				if(parser->current_token.type == TOKEN_NUMBER) {
					node->is_2d_array = 1;
					node->array_size_2 = atoi(parser->current_token.value);
					eat(parser, TOKEN_NUMBER);
				}

				eat(parser, TOKEN_RBRACKET);
			}

			// 数组声明后应该有分号
			if(parser->current_token.type == TOKEN_SEMICOLON) { eat(parser, TOKEN_SEMICOLON); }

			return node;
		}

		if(parser->current_token.type == TOKEN_ASSIGN) {
			eat(parser, TOKEN_ASSIGN);
			node = create_node(NODE_ASSIGNMENT);
			strcpy(node->name, var_name.value);
			node->left = parse_expression(parser);
			eat(parser, TOKEN_SEMICOLON);
			return node;
		} else if(parser->current_token.type == TOKEN_SEMICOLON) {
			eat(parser, TOKEN_SEMICOLON);
			node = create_node(NODE_VARIABLE);
			strcpy(node->name, var_name.value);
			return node;
		}
	}

	if(parser->current_token.type == TOKEN_IDENTIFIER) {
		const Token token = parser->current_token;
		eat(parser, TOKEN_IDENTIFIER);

		// 检查是否是函数调用
		if(parser->current_token.type == TOKEN_LPAREN) {
			eat(parser, TOKEN_LPAREN);

			ASTNode *call_node = create_node(NODE_FUNCTION_CALL);
			strcpy(call_node->name, token.value);

			call_node->children = (ASTNode **)malloc(sizeof(ASTNode *) * 10);
			call_node->children_count = 0;

			if(parser->current_token.type != TOKEN_RPAREN) {
				call_node->children[call_node->children_count++] = parse_expression(parser);
				while(parser->current_token.type == TOKEN_COMMA) {
					eat(parser, TOKEN_COMMA);
					call_node->children[call_node->children_count++] = parse_expression(parser);
				}
			}

			eat(parser, TOKEN_RPAREN);
			eat(parser, TOKEN_SEMICOLON);
			return call_node;
		}

		// 检查是否是数组访问
		if(parser->current_token.type == TOKEN_LBRACKET) {
			eat(parser, TOKEN_LBRACKET);

			ASTNode *array_access = create_node(NODE_ARRAY_ACCESS);
			strcpy(array_access->name, token.value);
			array_access->index = parse_expression(parser);

			eat(parser, TOKEN_RBRACKET);

			// 检查是否是赋值
			if(parser->current_token.type == TOKEN_ASSIGN) {
				eat(parser, TOKEN_ASSIGN);

				ASTNode *node = create_node(NODE_ASSIGNMENT);
				strcpy(node->name, array_access->name);
				node->index = array_access->index;
				node->left = parse_expression(parser);
				node->is_array = 1;
				free(array_access);

				eat(parser, TOKEN_SEMICOLON);
				return node;
			}
		}

		if(parser->current_token.type == TOKEN_ASSIGN) {
			eat(parser, TOKEN_ASSIGN);
			ASTNode *node = create_node(NODE_ASSIGNMENT);
			strcpy(node->name, token.value);
			node->left = parse_expression(parser);
			eat(parser, TOKEN_SEMICOLON);
			return node;
		}
	}
	return parse_comparison(parser);
}

ASTNode *parse_block(Parser *parser) {
	eat(parser, TOKEN_LBRACE);

	ASTNode *block = create_node(NODE_BLOCK);
	block->children = (ASTNode **)malloc(sizeof(ASTNode *) * 100);
	block->children_count = 0;

	while(parser->current_token.type != TOKEN_RBRACE && parser->current_token.type != TOKEN_EOF) {
		skip_whitespace(&parser->lexer);

		if(parser->current_token.type == TOKEN_RBRACE)
			break;

		block->children[block->children_count++] = parse_statement(parser);
	}

	eat(parser, TOKEN_RBRACE);
	return block;
}

ASTNode *parse_function_def(Parser *parser) {
	const TokenType return_type = parser->current_token.type;

	if(return_type == TOKEN_KEYWORD_INT || return_type == TOKEN_KEYWORD_CHAR || return_type == TOKEN_KEYWORD_VOID) {
		eat(parser, return_type);

		// 检查是否是指针返回类型
		int is_pointer_return = 0;
		if(parser->current_token.type == TOKEN_MULTIPLY) {
			is_pointer_return = 1;
			eat(parser, TOKEN_MULTIPLY);
		}

		const Token name = parser->current_token;
		eat(parser, TOKEN_IDENTIFIER);

		eat(parser, TOKEN_LPAREN);

		ASTNode *func = create_node(NODE_FUNCTION_DEF);
		strcpy(func->name, name.value);

		// 保存返回类型（用于代码生成）
		func->var_type = return_type;

		// 如果返回指针，标记一下（用 is_array=2 表示指针）
		if(is_pointer_return) { func->is_array = 2; }

		func->params = (ASTNode **)malloc(sizeof(ASTNode *) * 10);
		func->params_count = 0;

		// 解析参数列表（目前只支持 int 和 char 类型，以及指针）
		if(parser->current_token.type != TOKEN_RPAREN) {
			while(parser->current_token.type == TOKEN_KEYWORD_INT || parser->current_token.type == TOKEN_KEYWORD_CHAR) {
				const TokenType param_type = parser->current_token.type;
				eat(parser, param_type);

				// 检查是否是指针类型
				int is_pointer = 0;
				if(parser->current_token.type == TOKEN_MULTIPLY) {
					is_pointer = 1;
					eat(parser, TOKEN_MULTIPLY);
				}

				const Token param_name = parser->current_token;
				eat(parser, TOKEN_IDENTIFIER);

				ASTNode *param = create_node(NODE_VARIABLE);
				strcpy(param->name, param_name.value);
				param->var_type = param_type;

				// 如果是指针，标记一下（这里用 is_array 字段临时表示指针）
				if(is_pointer) {
					param->is_array = 2; // 用 2 表示指针类型
				}

				func->params[func->params_count++] = param;

				if(parser->current_token.type == TOKEN_COMMA) { eat(parser, TOKEN_COMMA); } else { break; }
			}
		}

		eat(parser, TOKEN_RPAREN);

		// 检查是否是函数前向声明（以分号结尾）
		if(parser->current_token.type == TOKEN_SEMICOLON) {
			eat(parser, TOKEN_SEMICOLON);
			return NULL; // 返回 NULL 表示这是前向声明，不是真正的函数定义
		}

		func->left = parse_block(parser);

		return func;
	}

	return NULL;
}

ASTNode *parse_program(Parser *parser) {
	ASTNode *program = create_node(NODE_BLOCK);
	program->children = (ASTNode **)malloc(sizeof(ASTNode *) * 100);
	program->children_count = 0;

	while(parser->current_token.type != TOKEN_EOF) {
		// 检查是否是类型关键字
		if(parser->current_token.type == TOKEN_KEYWORD_INT || parser->current_token.type == TOKEN_KEYWORD_CHAR || parser
		   ->current_token.type == TOKEN_KEYWORD_VOID) {
			const TokenType var_type = parser->current_token.type;

			// 保存当前位置，以便回溯
			const int saved_pos = parser->lexer.pos;
			const int saved_line = parser->lexer.line;
			const Token saved_token = parser->current_token;

			// 先吃掉类型关键字
			eat(parser, var_type);

			// 检查是否是指针返回类型（如 char*）
			int is_pointer_return = 0;
			if(parser->current_token.type == TOKEN_MULTIPLY) {
				is_pointer_return = 1;
				eat(parser, TOKEN_MULTIPLY);
			}

			// 读取标识符
			if(parser->current_token.type != TOKEN_IDENTIFIER) {
				fprintf(stderr, "error [line %d]: expected identifier after type\n", parser->current_token.line);
				exit(1);
			}

			const Token name = parser->current_token;
			eat(parser, TOKEN_IDENTIFIER);

			// 根据下一个 token 判断是函数还是变量
			if(parser->current_token.type == TOKEN_LPAREN) {
				// 这是函数定义
				// 重新构建 parser 状态，从类型关键字开始
				parser->lexer.pos = saved_pos;
				parser->lexer.line = saved_line;
				parser->current_token = saved_token;

				ASTNode *func = parse_function_def(parser);
				if(func != NULL) { program->children[program->children_count++] = func; }
				continue;
			} else {
				// void 类型不能有变量声明
				if(var_type == TOKEN_KEYWORD_VOID) {
					fprintf(
						stderr,
						"error [line %d]: void type cannot be used for variable declaration\n",
						parser->current_token.line);
					exit(1);
				}

				// 这是变量声明（可能带初始化）
				ASTNode *global_var = create_node(NODE_VARIABLE);
				strcpy(global_var->name, name.value);
				global_var->var_type = var_type; // 保存变量类型

				// 检查是否是数组
				if(parser->current_token.type == TOKEN_LBRACKET) {
					eat(parser, TOKEN_LBRACKET);
					if(parser->current_token.type == TOKEN_NUMBER) {
						global_var->is_array = 1;
						global_var->array_size = atoi(parser->current_token.value);
						eat(parser, TOKEN_NUMBER);
					}
					eat(parser, TOKEN_RBRACKET);

					// 检查是否是二维数组
					if(parser->current_token.type == TOKEN_LBRACKET) {
						eat(parser, TOKEN_LBRACKET);

						if(parser->current_token.type == TOKEN_NUMBER) {
							global_var->is_2d_array = 1;
							global_var->array_size_2 = atoi(parser->current_token.value);
							eat(parser, TOKEN_NUMBER);
						}

						eat(parser, TOKEN_RBRACKET);
					}
				}

				// 检查是否有初始化
				if(parser->current_token.type == TOKEN_ASSIGN) {
					eat(parser, TOKEN_ASSIGN);

					// 创建赋值节点作为初始化
					ASTNode *init_node = create_node(NODE_ASSIGNMENT);
					strcpy(init_node->name, name.value);
					init_node->left = parse_expression(parser);

					eat(parser, TOKEN_SEMICOLON);

					// 添加声明和初始化
					program->children[program->children_count++] = global_var;
					program->children[program->children_count++] = init_node;
					continue;
				}

				eat(parser, TOKEN_SEMICOLON);
				program->children[program->children_count++] = global_var;
				continue;
			}
		}

		// 如果都不匹配，报错
		fprintf(
			stderr,
			"error: expected function definition or global variable, but got token type %d at line %d\n",
			parser->current_token.type,
			parser->current_token.line);
		exit(1);
	}

	return program;
}

// ============== 代码生成器 ==============

typedef struct {
	char code[10000];
	int offset;
	int temp_var_count;
	int has_main;
	char variables[100][256];
	int variable_count;
	int current_scope_start;
	char *output;
	int in_global_scope;
} CodeGenerator;

void codegen_init(CodeGenerator *gen) {
	memset(gen->code, 0, sizeof(gen->code));
	gen->offset = 0;
	gen->temp_var_count = 0;
	gen->has_main = 0;
	gen->variable_count = 0;
	gen->current_scope_start = 0;
}

void codegen_add_variable(CodeGenerator *gen, const char *name) {
	if(gen->variable_count < 100) {
		strcpy(gen->variables[gen->variable_count], name);
		gen->variable_count++;
	}
}

int codegen_variable_exists(const CodeGenerator *gen, const char *name) {
	for(int i = 0; i < gen->variable_count; i++) { if(strcmp(gen->variables[i], name) == 0) { return 1; } }
	return 0;
}

void codegen_write(CodeGenerator *gen, const char *format, ...) {
	va_list args;
	va_start(args, format);
	vsprintf(gen->output + gen->offset, format, args);
	va_end(args);

	strcat(gen->output + gen->offset, "\n");
	gen->offset = strlen(gen->output);
}

int codegen_temp(CodeGenerator *gen) { return gen->temp_var_count++; }

const char *codegen_node(CodeGenerator *gen, ASTNode *node) {
	static char result[256];

	switch(node->type) {
		case NODE_NUMBER: {
			sprintf(result, "%d", node->value);
			return result;
		}

		case NODE_CHAR: {
			// 特殊字符需要生成转义序列
			char escaped[10];
			switch(node->char_value) {
				case '\0':
					strcpy(escaped, "'\\0'");
					break;
				case '\n':
					strcpy(escaped, "'\\n'");
					break;
				case '\t':
					strcpy(escaped, "'\\t'");
					break;
				case '\r':
					strcpy(escaped, "'\\r'");
					break;
				case '\\':
					strcpy(escaped, "'\\\\'");
					break;
				case '\'':
					strcpy(escaped, "'\\''");
					break;
				case '"':
					strcpy(escaped, "'\\\"'");
					break;
				default:
					sprintf(escaped, "'%c'", node->char_value);
					break;
			}
			strcpy(result, escaped);
			return result;
		}

		case NODE_STRING: {
			sprintf(result, "\"%s\"", node->string_value);
			return result;
		}

		case NODE_VARIABLE: {
			if(node->is_array) {
				// 这是一个数组声明语句
				if(!codegen_variable_exists(gen, node->name)) {
					const char *type_str = "int";
					if(node->var_type == TOKEN_KEYWORD_CHAR) { type_str = "char"; }

					if(node->is_2d_array) {
						codegen_write(
							gen,
							"    %s %s[%d][%d];",
							type_str,
							node->name,
							node->array_size,
							node->array_size_2);
					} else { codegen_write(gen, "    %s %s[%d];", type_str, node->name, node->array_size); }
					codegen_add_variable(gen, node->name);
				}
				return "";
			}
			// 普通变量声明
			if(!codegen_variable_exists(gen, node->name)) { codegen_add_variable(gen, node->name); }
			return node->name;
		}

		case NODE_ARRAY_ACCESS: {
			const char *idx = codegen_node(gen, node->index);
			char saved_idx[256];
			strcpy(saved_idx, idx);
			sprintf(result, "%s[%s]", node->name, saved_idx);
			return result;
		}

		case NODE_UNARY_OP: {
			const char *val = codegen_node(gen, node->left);
			char saved_val[256];
			strcpy(saved_val, val);

			const int temp = codegen_temp(gen);
			char temp_name[32];
			sprintf(temp_name, "t%d", temp);

			if(node->name[0] == '&') {
				// 取地址运算符
				codegen_write(gen, "    int %s = (int)&%s;", temp_name, saved_val);
			} else { codegen_write(gen, "    int %s = %c%s;", temp_name, node->name[0], saved_val); }
			strcpy(result, temp_name);
			return result;
		}

		case NODE_LOGICAL_OP: {
			const char *left_val = codegen_node(gen, node->left);
			char saved_left[256];
			strcpy(saved_left, left_val);

			const char *right_val = codegen_node(gen, node->right);
			char saved_right[256];
			strcpy(saved_right, right_val);

			const int temp = codegen_temp(gen);
			char temp_name[32];
			sprintf(temp_name, "t%d", temp);

			if(node->name[0] == '&') {
				codegen_write(gen, "    int %s = %s && %s;", temp_name, saved_left, saved_right);
			} else { codegen_write(gen, "    int %s = %s || %s;", temp_name, saved_left, saved_right); }

			strcpy(result, temp_name);
			return result;
		}

		case NODE_BINARY_OP: {
			const int temp = codegen_temp(gen);
			char temp_name[32];
			sprintf(temp_name, "t%d", temp);

			const char *left_val = codegen_node(gen, node->left);
			char saved_left[256];
			strcpy(saved_left, left_val);

			const char *right_val = codegen_node(gen, node->right);
			char saved_right[256];
			strcpy(saved_right, right_val);

			codegen_write(gen, "    int %s = %s %c %s;", temp_name, saved_left, node->name[0], saved_right);

			strcpy(result, temp_name);
			return result;
		}

		case NODE_COMPARISON: {
			const int temp = codegen_temp(gen);
			char temp_name[32];
			sprintf(temp_name, "t%d", temp);

			const char *left_val = codegen_node(gen, node->left);
			char saved_left[256];
			strcpy(saved_left, left_val);

			const char *right_val = codegen_node(gen, node->right);
			char saved_right[256];
			strcpy(saved_right, right_val);

			if(strlen(node->name) == 1) {
				codegen_write(gen, "    int %s = %s %c %s;", temp_name, saved_left, node->name[0], saved_right);
			} else { codegen_write(gen, "    int %s = %s %s %s;", temp_name, saved_left, node->name, saved_right); }

			strcpy(result, temp_name);
			return result;
		}

		case NODE_ASSIGNMENT: {
			const char *val = codegen_node(gen, node->left);
			char saved_val[256];
			strcpy(saved_val, val);

			if(node->is_array) {
				// 数组赋值：arr[index] = value
				const char *idx = codegen_node(gen, node->index);
				char saved_idx[256];
				strcpy(saved_idx, idx);
				if(gen->
					in_global_scope) { codegen_write(gen, "%s[%s] = %s;", node->name, saved_idx, saved_val); } else {
					codegen_write(gen, "    %s[%s] = %s;", node->name, saved_idx, saved_val);
				}
			} else if(!codegen_variable_exists(gen, node->name)) {
				if(gen->in_global_scope) { codegen_write(gen, "%s = %s;", node->name, saved_val); } else {
					codegen_write(gen, "    int %s = %s;", node->name, saved_val);
				}
				codegen_add_variable(gen, node->name);
			} else {
				if(gen->in_global_scope) { codegen_write(gen, "%s = %s;", node->name, saved_val); } else {
					codegen_write(gen, "    %s = %s;", node->name, saved_val);
				}
			}

			strcpy(result, node->name);
			return result;
		}

		case NODE_RETURN: {
			const char *val = codegen_node(gen, node->left);
			char saved_val[256];
			strcpy(saved_val, val);
			codegen_write(gen, "    return %s;", saved_val);
			return "";
		}

		case NODE_FUNCTION_CALL: {
			const int temp = codegen_temp(gen);
			char temp_name[32];
			sprintf(temp_name, "t%d", temp);

			char args[1000] = "";
			for(int i = 0; i < node->children_count; i++) {
				const char *arg = codegen_node(gen, node->children[i]);
				char saved_arg[256];
				strcpy(saved_arg, arg);

				if(i > 0)
					strcat(args, ", ");
				strcat(args, saved_arg);
			}

			codegen_write(gen, "    int %s = %s(%s);", temp_name, node->name, args);
			strcpy(result, temp_name);
			return result;
		}

		case NODE_IF_STATEMENT: {
			const int label_id = gen->temp_var_count++;
			char else_label[32];
			char end_label[32];
			sprintf(else_label, "else_%d", label_id);
			sprintf(end_label, "endif_%d", label_id);

			const char *cond_val = codegen_node(gen, node->left);
			char saved_cond[256];
			strcpy(saved_cond, cond_val);

			codegen_write(gen, "    if (!%s) goto %s;", saved_cond, else_label);

			codegen_node(gen, node->right);
			codegen_write(gen, "    goto %s;", end_label);

			codegen_write(gen, "%s:", else_label);
			if(node->children_count > 0 && node->children[0] != NULL) { codegen_node(gen, node->children[0]); }

			codegen_write(gen, "%s:", end_label);
			return "";
		}

		case NODE_WHILE_STATEMENT: {
			const int label_id = gen->temp_var_count++;
			char start_label[32];
			char end_label[32];
			sprintf(start_label, "while_start_%d", label_id);
			sprintf(end_label, "while_end_%d", label_id);

			codegen_write(gen, "%s:", start_label);

			const char *cond_val = codegen_node(gen, node->left);
			char saved_cond[256];
			strcpy(saved_cond, cond_val);

			codegen_write(gen, "    if (!%s) goto %s;", saved_cond, end_label);

			codegen_node(gen, node->right);
			codegen_write(gen, "    goto %s;", start_label);

			codegen_write(gen, "%s:", end_label);
			return "";
		}

		case NODE_BLOCK: {
			const int scope_start = gen->variable_count;

			for(int i = 0; i < node->children_count; i++) { codegen_node(gen, node->children[i]); }

			gen->variable_count = scope_start;
			return "";
		}

		case NODE_FUNCTION_DEF: {
			codegen_write(gen, "");

			char signature[500];

			if(strcmp(node->name, "main") == 0) {
				strcpy(signature, "int ethcc_program_main()");
				gen->has_main = 1;
			} else {
				// 根据返回类型生成函数签名
				const char *return_type_str = "int";
				if(node->var_type == TOKEN_KEYWORD_CHAR) { return_type_str = "char"; } else if(
					node->var_type == TOKEN_KEYWORD_VOID) { return_type_str = "void"; }

				strcpy(signature, return_type_str);

				// 如果返回指针，添加 *
				if(node->is_array == 2) { strcat(signature, "*"); }

				strcat(signature, " ");
				strcat(signature, node->name);
				strcat(signature, "(");

				for(int i = 0; i < node->params_count; i++) {
					if(i > 0)
						strcat(signature, ", ");

					// 参数类型
					const char *param_type_str = "int";
					if(node->params[i]->var_type == TOKEN_KEYWORD_CHAR) { param_type_str = "char"; }
					strcat(signature, param_type_str);

					// 如果是指针，添加 *
					if(node->params[i]->is_array == 2) { strcat(signature, "*"); }

					strcat(signature, " ");
					strcat(signature, node->params[i]->name);
				}

				strcat(signature, ")");
			}

			strcat(signature, " {");
			codegen_write(gen, signature);

			codegen_node(gen, node->left);
			codegen_write(gen, "}");
			codegen_write(gen, "");
			return "";
		}
		default:
			return "";
	}
}

const char *codegen_generate(const ASTNode *ast) {
	CodeGenerator *gen = malloc(sizeof(CodeGenerator));
	memset(gen, 0, sizeof(CodeGenerator));
	gen->output = (char *)malloc(100000);
	gen->output[0] = '\0';
	gen->variable_count = 0;
	gen->temp_var_count = 0;
	gen->has_main = 0;
	gen->offset = 0;
	gen->in_global_scope = 1;

	codegen_write(gen, "#include <stdio.h>");
	codegen_write(gen, "#include <stdlib.h>");
	codegen_write(gen, "");

	// 先生成全局变量声明（包括初始化）
	for(int i = 0; i < ast->children_count; i++) {
		ASTNode *child = ast->children[i];
		if(child->type == NODE_VARIABLE) {
			// 检查下一个节点是否是同名的赋值（初始化）
			char init_value[256] = "";
			int has_init = 0;

			if(i + 1 < ast->children_count && ast->children[i + 1]->type == NODE_ASSIGNMENT) {
				const ASTNode *next = ast->children[i + 1];
				if(strcmp(next->name, child->name) == 0) {
					// 找到初始化值
					const char *val = codegen_node(gen, next->left);
					strcpy(init_value, val);
					has_init = 1;
				}
			}

			// 确定类型字符串
			const char *type_str = "int";
			if(child->var_type == TOKEN_KEYWORD_CHAR) { type_str = "char"; }

			if(child->is_array) {
				if(has_init) {
					if(child->is_2d_array) {
						codegen_write(
							gen,
							"%s %s[%d][%d] = {%s};",
							type_str,
							child->name,
							child->array_size,
							child->array_size_2,
							init_value);
					} else {
						codegen_write(gen, "%s %s[%d] = {%s};", type_str, child->name, child->array_size, init_value);
					}
				} else {
					if(child->is_2d_array) {
						codegen_write(
							gen,
							"%s %s[%d][%d];",
							type_str,
							child->name,
							child->array_size,
							child->array_size_2);
					} else { codegen_write(gen, "%s %s[%d];", type_str, child->name, child->array_size); }
				}
			} else {
				if(has_init) { codegen_write(gen, "%s %s = %s;", type_str, child->name, init_value); } else {
					codegen_write(gen, "%s %s;", type_str, child->name);
				}
			}

			codegen_add_variable(gen, child->name);

			// 如果使用了初始化，跳过下一个赋值节点
			if(has_init) { i++; }
		}
	}

	if(ast->children_count > 0) { codegen_write(gen, ""); }

	// 再生成函数定义和其他语句
	for(int i = 0; i < ast->children_count; i++) {
		ASTNode *child = ast->children[i];
		if(child->type == NODE_FUNCTION_DEF) {
			gen->in_global_scope = 0;
			codegen_node(gen, child);
			gen->in_global_scope = 1;
		} else if(child->type == NODE_ASSIGNMENT) {
			// 检查这个赋值是否已经作为初始化处理过了
			int already_handled = 0;
			for(int j = 0; j < i; j++) {
				if(ast->children[j]->type == NODE_VARIABLE && strcmp(ast->children[j]->name, child->name) == 0) {
					already_handled = 1;
					break;
				}
			}

			if(!already_handled) {
				// 这是一个独立的全局赋值（不应该出现，但为了安全）
				codegen_node(gen, child);
			}
		}
	}

	if(gen->has_main) {
		codegen_write(gen, "");
		codegen_write(gen, "int _ethcc_argc;");
		codegen_write(gen, "int main(int argc, char *argv[]) {");
		codegen_write(gen, "    _ethcc_argc = argc;");
		codegen_write(gen, "    int result = ethcc_program_main();");
		codegen_write(gen, "    printf(\"result: %%d\\n\", result);");
		codegen_write(gen, "    return 0;");
		codegen_write(gen, "}");
	}

	return gen->output;
}

// ============== 主程序 ==============

void print_help() {
	printf("usage: ethcc_v0 [option] <input_file>\n");
	printf("options:\n");
	printf("  -o <output_file>  output file (default: a.out)\n");
	printf("  -h             display this help message and exit\n");
	printf("  -t             only show generated code,don't compile and run\n");
	// printf("  -v             display version information and exit\n");
}

int main(const int argc, char *argv[]) {
	if(argc < 2) {
		print_help();
		return 1;
	}

	const char *input_file = NULL;
	const char *output_file = "a.out";
	int show_code_only = 0;

	for(int i = 1; i < argc; i++) {
		if(strcmp(argv[i], "-h") == 0) {
			print_help();
			return 0;
		} else if(strcmp(argv[i], "-o") == 0 && i + 1 < argc) { output_file = argv[++i]; } else if(
			strcmp(argv[i], "-t") == 0) { show_code_only = 1; } else { input_file = argv[i]; }
	}

	if(!input_file) {
		fprintf(stderr, "error: unspecified input file\n");
		return 1;
	}

	FILE *file = fopen(input_file, "r");
	if(!file) {
		fprintf(stderr, "error: open file failed: '%s'\n", input_file);
		return 1;
	}

	fseek(file, 0, SEEK_END);
	const long file_size = ftell(file);
	fseek(file, 0, SEEK_SET);

	char *source = malloc(file_size + 2);
	memset(source, 0, file_size + 2);
	const size_t bytes_read = fread(source, 1, file_size, file);
	source[bytes_read] = '\0';
	fclose(file);

	Parser parser;
	parser_init(&parser, source);

	const ASTNode *ast = parse_program(&parser);

	const char *generated_code = codegen_generate(ast);

	if(show_code_only) { printf("%s\n", generated_code); } else {
		const char *temp_c_file = "temp_output.c";
		FILE *temp_file = fopen(temp_c_file, "w");
		if(!temp_file) {
			fprintf(stderr, "error: can't create temp file!\n");
			return 1;
		}

		fprintf(temp_file, "%s\n", generated_code);
		fprintf(temp_file, "\n");
		fprintf(temp_file, "int main_wrapper(int argc, char *argv[]) {\n");
		fprintf(temp_file, "    int result = main(argc, argv);\n");
		fprintf(temp_file, "    printf(\"result: %%d\\\\n\", result);\n");
		fprintf(temp_file, "    return 0;\n");
		fprintf(temp_file, "}\n");
		fclose(temp_file);

		char command[1000];
#ifdef _WIN32
		sprintf(command, "gcc %s -o %s.exe", temp_c_file, output_file);
#else
		sprintf(command, "gcc %s -o %s", temp_c_file, output_file);
#endif
		const int ret = system(command);

		remove(temp_c_file);

		if(ret == 0) { printf("compile success! output file: %s\n", output_file); } else {
			fprintf(stderr, "error: link failed!\n");
			return 1;
		}
	}

	free(source);
	return 0;
}
