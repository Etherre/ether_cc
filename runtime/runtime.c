//
// Created by 94128 on 2026/4/25.
//
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void eth_print_int(int value) {
	printf("%d", value);
}

void eth_print_string(const char* str) {
	printf("%s", str);
}

void eth_println() {
	printf("\n");
}

int eth_read_int() {
	int value;
	scanf("%d", &value);
	return value;
}

void* eth_alloc(int size) {
	return malloc(size);
}

void eth_free(void* ptr) {
	free(ptr);
}

// 新增：字符串比较函数
int eth_string_equals(const char* s1, const char* s2) {
	return strcmp(s1, s2) == 0;
}

int eth_string_length(const char* s) {
	return strlen(s);
}

char eth_string_char_at(const char* s, int index) {
	return s[index];
}

// 新增：文件读取函数
int eth_file_read(const char* filename, char* buffer, int max_size) {
	FILE* file = fopen(filename, "r");
	if(!file) {
		return -1;
	}

	int i = 0;
	int c;
	while((c = fgetc(file)) != EOF && i < max_size - 1) {
		buffer[i++] = c;
	}
	buffer[i] = '\0';

	fclose(file);
	return i;
}

// 新增：字符转数字
int eth_char_to_int(char c) {
	return (int)c;
}

// 新增：判断字符类型
int eth_is_digit(char c) {
	return c >= '0' && c <= '9';
}

int eth_is_alpha(char c) {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
}

int eth_is_whitespace(char c) {
	return c == ' ' || c == '\t' || c == '\n' || c == '\r';
}

