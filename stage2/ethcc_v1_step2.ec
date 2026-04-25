// ethcc_v1_step2.ec - 第二步：添加函数定义
int add(int a, int b) {
    int result = a + b;
    return result;
}

int main() {
    int x = 10;
    int y = 20;
    int z = add(x, y);
    return z;
}